# Demandes de la zone E · Messages

## Pour les autres zones (rien à changer dans la fondation)

- **Zone D (profil, bouton « Message », MSG-12)** : appeler
  `openDirectConversation(context, ref, uid)` exporté par
  `features/messages/presentation/messages_routes.dart`. Il crée ou retrouve le 1-à-1
  (`POST /conversations` → `dm_…`) puis bascule sur l'onglet Messages ; les erreurs
  (compte suspendu, hors ligne) sont affichées traduites.
- **Zone A (feuille de partage, SHARE-06)** : pour envoyer un spot ou un post dans une
  conversation, `ref.read(conversationRepositoryProvider).send(convId, MessageDraft.post(id))`
  (ou `MessageDraft.spot`). « Nouvelle conversation » depuis la feuille :
  `openNewConversation(context)` (même export). Les cartes partagées sont rendues par la
  zone E (`SharedSpotCard`, `SharedPostCard`).

## Pour l'orchestrateur

- Pendant la recette, l'API partagée sur `127.0.0.1:8000` (et tous les `python` lancés en
  arrière-plan) s'arrêtaient d'eux-mêmes régulièrement. La QA de la zone E a utilisé une
  instance privée de l'API sur `127.0.0.1:8105`, branchée sur les mêmes émulateurs.
- Données de démo modifiées par la QA dans l'émulateur : `m3` marquée lue par `me`, quelques
  messages de test envoyés par `me` (conversation avec Nina, et un groupe de test « QA zone E »).
  `tool/dev.sh seed` remet l'état initial.
