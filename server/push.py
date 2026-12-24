"""Notifications push (Firebase Cloud Messaging), envoyées par l'API.

FCM est gratuit, même sur le forfait Spark : pas besoin de Cloud Functions,
l'Admin SDK (déjà initialisé dans firebase.py avec le compte de service)
envoie directement les messages.

Fonctionnement :
1. L'app enregistre son jeton FCM avec PUT /me/devices/{token} ; on le range
   dans users/{uid}/devices/{token} = {platform, updatedAt}.
2. Quand l'API crée une notification (notification_repository.notify) ou un
   message (routes/conversations.py), elle appelle push_notification() ou
   push_message().
3. On construit un message « notification + data » dans la langue du
   destinataire (users/{uid}.language) et on l'envoie à tous ses appareils.
   Les jetons refusés par FCM (appli désinstallée…) sont supprimés.

Un échec d'envoi ne casse JAMAIS la requête de l'API : on écrit seulement un
log. L'envoi se fait dans un fil d'exécution à part pour ne pas ralentir la
réponse. En mode émulateur (développement, tests), rien n'est envoyé.
"""
import logging
import warnings
from concurrent.futures import ThreadPoolExecutor

from firebase_admin import firestore, messaging

import config
from firebase import db

log = logging.getLogger("spotshare.push")

# Pas de vrai FCM avec les émulateurs : on se contente d'un log.
ENABLED = not config.USE_EMULATORS

# Canaux Android (créés par l'app, core/notifications/notification_channels.dart)
CHANNEL_SOCIAL = "social"
CHANNEL_MESSAGES = "messages"

# Erreurs FCM qui veulent dire « ce jeton ne sert plus » : on l'efface.
_DEAD_TOKEN_ERRORS = (messaging.UnregisteredError, messaging.SenderIdMismatchError)

_executor = ThreadPoolExecutor(max_workers=2, thread_name_prefix="push")

# Textes des 8 types de notification. {actor} = nom de l'acteur,
# {target} = « titre » du post ou du spot, {text} = extrait, {value} = note.
TEXTS = {
    "fr": {
        "like": "{actor} a aimé votre post{target}.",
        "comment": "{actor} a commenté votre post{target} : {text}",
        "follow": "{actor} a commencé à vous suivre.",
        "rating": "{actor} a donné {value} ★ à votre spot{target}.",
        "mention": "{actor} vous a mentionné : {text}",
        "edit_approved": "Votre proposition de modification{target} a été acceptée.",
        "edit_rejected": "Votre proposition de modification{target} a été refusée.",
        "report_resolved": "Votre signalement a été traité. Merci pour votre aide !",
        "someone": "Quelqu'un",
        "shared_spot": "a partagé un spot",
        "shared_post": "a partagé un post",
    },
    "en": {
        "like": "{actor} liked your post{target}.",
        "comment": "{actor} commented on your post{target}: {text}",
        "follow": "{actor} started following you.",
        "rating": "{actor} gave your spot{target} {value} ★.",
        "mention": "{actor} mentioned you: {text}",
        "edit_approved": "Your edit suggestion{target} was approved.",
        "edit_rejected": "Your edit suggestion{target} was rejected.",
        "report_resolved": "Your report has been reviewed. Thanks for your help!",
        "someone": "Someone",
        "shared_spot": "shared a spot",
        "shared_post": "shared a post",
    },
}


# ---------- Jetons des appareils ----------

def _devices(uid: str):
    return db.collection("users").document(uid).collection("devices")


def register_device(uid: str, token: str, platform: str) -> None:
    """Ajoute ou rafraîchit un appareil (idempotent)."""
    _devices(uid).document(token).set({"platform": platform, "updatedAt": firestore.SERVER_TIMESTAMP})


def unregister_device(uid: str, token: str) -> None:
    _devices(uid).document(token).delete()


def device_tokens(uid: str) -> list[str]:
    return [snapshot.id for snapshot in _devices(uid).stream()]


# ---------- Construction des messages (fonctions pures, testées) ----------

def language_of(user: dict | None) -> str:
    language = (user or {}).get("language")
    return language if language in TEXTS else "fr"


def _quoted(title: str | None, language: str) -> str:
    """« Titre » à la française, "Title" en anglais ; vide si pas de titre."""
    if not title:
        return ""
    title = title if len(title) <= 40 else title[:39] + "…"
    return f" « {title} »" if language == "fr" else f' "{title}"'


def notification_route(type: str, actor_id: str | None, post_id: str | None, spot_id: str | None) -> str:
    """Page de l'app à ouvrir quand on touche la notification (go_router)."""
    if type == "follow" and actor_id:
        return f"/user/{actor_id}"
    if post_id:
        return f"/post/{post_id}"
    if spot_id:
        return f"/spot/{spot_id}"
    return "/notifications"


def notification_texts(type: str, language: str, actor_name: str | None, target_title: str | None,
                       text: str | None, value) -> tuple[str, str]:
    """(titre, corps) d'une notification, dans la langue du destinataire."""
    words = TEXTS[language]
    body = words[type].format(
        actor=actor_name or words["someone"],
        target=_quoted(target_title, language),
        text=(text or "").strip(),
        value=value if value is not None else "",
    )
    if type == "edit_rejected" and text:
        body += f" {text.strip()}" if language == "en" else f" Motif : {text.strip()}"
    return "SpotShare", body


def message_texts(language: str, sender_name: str, group_name: str | None, content: dict) -> tuple[str, str]:
    """(titre, corps) d'un message : l'expéditeur, ou le nom du groupe."""
    words = TEXTS[language]
    if content.get("text"):
        preview = content["text"] if len(content["text"]) <= 120 else content["text"][:119] + "…"
    else:
        preview = words["shared_spot"] if content.get("spotId") else words["shared_post"]
        if not group_name:
            # 1-à-1 : le titre est déjà l'expéditeur, on met la phrase avec une majuscule
            preview = preview[0].upper() + preview[1:]
    if group_name:
        return group_name, f"{sender_name} : {preview}" if language == "fr" else f"{sender_name}: {preview}"
    return sender_name, preview


def build_message(tokens: list[str], title: str, body: str, data: dict, channel: str,
                  collapse_key: str | None = None) -> messaging.MulticastMessage:
    """Message FCM « notification + data ».

    - notification : affichée par le système quand l'app est en arrière-plan ou fermée ;
    - data : lue par l'app (route à ouvrir au toucher, type), toujours des chaînes ;
    - Android : priorité haute, canal (social ou messages), même tag par
      conversation pour remplacer l'ancienne notification au lieu d'empiler.
    """
    data = {key: str(value) for key, value in data.items() if value is not None}
    # firebase-admin 7.8 annonce le passage aux « installation IDs » (fids), mais
    # l'app Flutter fournit encore un jeton d'enregistrement : on garde `tokens`.
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", DeprecationWarning)
        return _multicast(tokens, title, body, data, channel, collapse_key)


def _multicast(tokens, title, body, data, channel, collapse_key) -> messaging.MulticastMessage:
    return messaging.MulticastMessage(
        tokens=tokens,
        notification=messaging.Notification(title=title, body=body),
        data={**data, "title": title, "body": body},
        android=messaging.AndroidConfig(
            priority="high",
            collapse_key=collapse_key,
            notification=messaging.AndroidNotification(
                channel_id=channel,
                tag=collapse_key,
                icon="ic_stat_spotshare",
                color="#E1306C",
            ),
        ),
        apns=messaging.APNSConfig(
            headers={"apns-priority": "10"},
            payload=messaging.APNSPayload(aps=messaging.Aps(sound="default", thread_id=collapse_key)),
        ),
    )


# ---------- Envoi ----------

def _send(uid: str, message_for_tokens) -> None:
    """Envoie à tous les appareils de uid ; efface les jetons morts. Ne lève jamais."""
    try:
        tokens = device_tokens(uid)
        if not tokens:
            return
        message = message_for_tokens(tokens)
        if not ENABLED:
            log.info("push (émulateur, non envoyé) à %s : %s", uid, message.data)
            return
        response = messaging.send_each_for_multicast(message)
        for token, result in zip(tokens, response.responses):
            if not result.success and isinstance(result.exception, _DEAD_TOKEN_ERRORS):
                unregister_device(uid, token)
    except Exception:  # noqa: BLE001 : un push raté ne doit jamais casser l'API
        log.exception("échec de l'envoi push à %s", uid)


def _submit(task, *args) -> None:
    """Lance l'envoi en arrière-plan (remplacé par un appel direct dans les tests)."""
    _executor.submit(task, *args)


def _target_title(post_id: str | None, spot_id: str | None) -> str | None:
    """Titre affiché : nom du spot (d'un post, son spot), sinon début de la légende."""
    if post_id:
        post = db.collection("posts").document(post_id).get()
        if post.exists:
            spot_id = spot_id or post.get("spotId")
            if not spot_id:
                return (post.to_dict().get("caption") or "")[:40] or None
    if spot_id:
        spot = db.collection("spots").document(spot_id).get()
        if spot.exists:
            return spot.to_dict().get("title")
    return None


def _notification_task(recipient: str, type: str, actor_id: str | None, fields: dict) -> None:
    try:
        recipient_doc = db.collection("users").document(recipient).get()
        language = language_of(recipient_doc.to_dict() if recipient_doc.exists else None)
        actor = db.collection("users").document(actor_id).get() if actor_id else None
        actor_name = actor.to_dict().get("displayName") if actor is not None and actor.exists else None
        post_id, spot_id = fields.get("post_id"), fields.get("spot_id")
        title, body = notification_texts(type, language, actor_name, _target_title(post_id, spot_id),
                                         fields.get("text"), fields.get("value"))
        data = {"type": type, "route": notification_route(type, actor_id, post_id, spot_id),
                "postId": post_id, "spotId": spot_id, "actorId": actor_id}
    except Exception:  # noqa: BLE001
        log.exception("push : préparation de la notification impossible")
        return
    _send(recipient, lambda tokens: build_message(tokens, title, body, data, CHANNEL_SOCIAL))


def push_notification(recipient: str, type: str, actor_id: str | None, **fields) -> None:
    """Appelé par notification_repository.notify() après l'écriture de la notification."""
    _submit(_notification_task, recipient, type, actor_id, fields)


def _message_task(conversation: dict, sender: str, content: dict) -> None:
    try:
        sender_doc = db.collection("users").document(sender).get()
        sender_name = (sender_doc.to_dict() or {}).get("displayName") if sender_doc.exists else None
        group_name = conversation.get("name") if conversation.get("isGroup") else None
        conversation_id = conversation["id"]
        for uid in conversation["participants"]:
            if uid == sender:
                continue
            user = db.collection("users").document(uid).get()
            language = language_of(user.to_dict() if user.exists else None)
            title, body = message_texts(language, sender_name or TEXTS[language]["someone"], group_name, content)
            data = {"type": "message", "route": f"/messages/{conversation_id}",
                    "conversationId": conversation_id, "actorId": sender}
            _send(uid, lambda tokens, t=title, b=body, d=data:
                  build_message(tokens, t, b, d, CHANNEL_MESSAGES, collapse_key=conversation_id))
    except Exception:  # noqa: BLE001
        log.exception("push : envoi du message impossible")


def push_message(conversation: dict, sender: str, content: dict) -> None:
    """Appelé par POST /conversations/{id}/messages : prévient les autres participants."""
    _submit(_message_task, conversation, sender, content)
