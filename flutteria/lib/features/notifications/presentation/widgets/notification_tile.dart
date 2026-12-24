import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/utils/time_ago.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/network_media.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../../profile/presentation/widgets/follow_button.dart';
import '../providers/notifications_providers.dart';

/// Texte d'une notification (FR/EN), sans mise en forme.
String notificationMessage(AppLocalizations l10n, AppNotification n, String user, String spot) {
  final text = n.text ?? '';
  return switch (n.type) {
    NotificationType.like => l10n.notifLike(user, spot),
    NotificationType.comment => l10n.notifComment(user, spot, text),
    NotificationType.follow => l10n.notifFollow(user),
    NotificationType.rating => l10n.notifRating(user, n.value ?? 0, spot),
    NotificationType.mention => l10n.notifMention(user, text),
    NotificationType.editApproved => l10n.notifEditApproved(user, spot),
    NotificationType.editRejected =>
      text.isEmpty ? l10n.notifEditRejected(user, spot) : l10n.notifEditRejectedReason(user, spot, text),
    NotificationType.reportResolved => l10n.notifReportResolved(spot),
  };
}

/// Icône de la pastille selon le type (`NOTIF_ICON` de la maquette).
(IconData, Color) notificationIcon(BuildContext context, NotificationType type) {
  final c = context.colors;
  return switch (type) {
    NotificationType.like => (Icons.favorite, c.like),
    NotificationType.comment => (Icons.chat_bubble, c.primary),
    NotificationType.follow => (Icons.person_add, c.primary),
    NotificationType.rating => (Icons.star, c.star),
    NotificationType.mention => (Icons.alternate_email, c.primary),
    NotificationType.editApproved => (Icons.check_circle, c.primary),
    NotificationType.editRejected => (Icons.cancel, c.like),
    NotificationType.reportResolved => (Icons.verified_user, c.primary),
  };
}

/// Une ligne : avatar + pastille du type, texte (pseudo et spot en gras) +
/// date, vignette ou bouton S'abonner, point des non lues.
class NotificationTile extends ConsumerWidget {
  const NotificationTile({super.key, required this.notification});

  final AppNotification notification;

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final n = notification;
    final uid = ref.read(currentUidProvider);
    // Passe en lu (écriture directe autorisée par les règles, SEC-24).
    if (!n.read && uid != null) {
      ref.read(notificationRepositoryProvider).markRead(uid, n.id).ignore();
    }
    final posts = ref.read(visiblePostsByIdProvider);
    final spots = ref.read(spotsByIdProvider);
    final target = notificationTarget(
      n,
      postExists: posts.containsKey,
      spotExists: (id) => spots[id] != null && !spots[id]!.isMerged,
    );
    switch (target) {
      case PostTarget(:final postId):
        context.openPost(postId);
      case SpotTarget(:final spotId):
        context.openSpot(spotId);
      case ProfileTarget(:final uid):
        context.openUser(uid);
      case UnavailableTarget():
        showInfoSnackBar(context, context.l10n.coreContentUnavailable);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = notification;
    final l10n = context.l10n;
    final colors = context.colors;
    final actor = n.actorId == null ? null : ref.watch(userProvider(n.actorId!)).value;
    final post = ref.watch(visiblePostsByIdProvider.select((m) => m[n.postId]));
    final spot = ref.watch(spotsByIdProvider.select((m) => m[n.spotId ?? post?.spotId]));
    final actorLabel = actor?.label ?? (n.actorId == null ? '' : l10n.notifSomeone);
    final spotTitle = spot?.title ?? l10n.notifSomeSpot;
    final thumb = post?.thumbnailUrl ?? spot?.coverUrl;
    return Material(
      color: n.read ? Colors.transparent : colors.primary.withValues(alpha: 0.06),
      child: InkWell(
        onTap: () => _open(context, ref),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              _NotificationAvatar(type: n.type, avatarUrl: actor?.avatarUrl, hasActor: n.actorId != null),
              const SizedBox(width: 12),
              Expanded(
                child: _NotificationText(
                  message: notificationMessage(l10n, n, actorLabel, spotTitle),
                  bold: [actorLabel, if (spot != null) spotTitle],
                  time: timeAgo(l10n, n.createdAt),
                ),
              ),
              const SizedBox(width: 8),
              if (n.type == NotificationType.follow && n.actorId != null)
                FollowButton(uid: n.actorId!)
              else if (thumb != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: NetworkMedia(url: thumb, width: 44, height: 44),
                ),
              if (!n.read) ...[
                const SizedBox(width: 10),
                Container(width: 8, height: 8, decoration: BoxDecoration(color: colors.like, shape: BoxShape.circle)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Avatar de l'auteur avec la petite pastille du type ; sans auteur
/// (signalement traité), un bouclier sur fond gris.
class _NotificationAvatar extends StatelessWidget {
  const _NotificationAvatar({required this.type, required this.avatarUrl, required this.hasActor});

  final NotificationType type;
  final String? avatarUrl;
  final bool hasActor;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = notificationIcon(context, type);
    final colors = context.colors;
    if (!hasActor) {
      return CircleAvatar(radius: 22, backgroundColor: colors.surface2, child: Icon(icon, color: color));
    }
    return SizedBox.square(
      dimension: 44,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AppAvatar(url: avatarUrl, size: 44),
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(color: colors.bg, shape: BoxShape.circle),
              child: Icon(icon, size: 12, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

/// Le message, avec les noms en gras, suivi de la date en gris.
class _NotificationText extends StatelessWidget {
  const _NotificationText({required this.message, required this.bold, required this.time});

  final String message;
  final List<String> bold;
  final String time;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style.copyWith(fontSize: 13.5, height: 1.35);
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          ...boldSpans(message, bold),
          TextSpan(text: ' $time', style: TextStyle(color: context.colors.muted)),
        ],
      ),
    );
  }
}

/// Découpe [text] et met en gras chaque occurrence des mots de [bold].
/// `boldSpans('lea a aimé', ['lea'])` → [**lea**, ' a aimé'].
List<TextSpan> boldSpans(String text, List<String> bold) {
  final words = bold.where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return [TextSpan(text: text)];
  final pattern = RegExp(words.map(RegExp.escape).join('|'));
  final spans = <TextSpan>[];
  var start = 0;
  for (final match in pattern.allMatches(text)) {
    if (match.start > start) spans.add(TextSpan(text: text.substring(start, match.start)));
    spans.add(TextSpan(text: match.group(0), style: const TextStyle(fontWeight: FontWeight.w700)));
    start = match.end;
  }
  if (start < text.length) spans.add(TextSpan(text: text.substring(start)));
  return spans;
}
