// Ligne du journal d'audit (journal, tableau de bord, fiche utilisateur) :
// phrase traduite « Léa a suspendu @spam », détails, heure, badge de session.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/theme/spot_colors.dart';
import '../../../../../core/utils/time_ago.dart';
import '../../../../../core/widgets/app_avatar.dart';
import '../../../../../data/providers.dart';
import '../../../../../domain/entities/entities.dart';
import '../../providers/admin_providers.dart';
import '../admin_openers.dart';
import '../common/admin_format.dart';
import '../common/admin_ui.dart';

/// Ce qu'il faut pour écrire une ligne : les index des profils, spots et posts.
class AuditLookup {
  const AuditLookup(this.users, this.spots, this.posts);
  final Map<String, AppUser> users;
  final Map<String, Spot> spots;
  final Map<String, Post> posts;

  static AuditLookup of(WidgetRef ref) =>
      AuditLookup(ref.watch(adminUsersByIdProvider), ref.watch(spotsByIdProvider), ref.watch(adminPostsByIdProvider));
}

/// Libellé de la cible : « Café Loustic », « le post de @sarahk », « @spam ».
String auditTarget(AppLocalizations l10n, AuditEntry e, AuditLookup look) {
  final id = e.targetId;
  return switch (e.targetType) {
    'spot' => l10n.adminTgtSpot(look.spots[id]?.title ?? (e.details['title'] as String?) ?? id),
    'post' => look.posts[id] == null
        ? l10n.adminTgtPostUnknown
        : l10n.adminTgtPost(look.users[look.posts[id]!.authorId]?.handle ?? look.posts[id]!.authorName),
    'comment' => l10n.adminTgtComment,
    'user' => l10n.adminTgtUser(look.users[id]?.handle ?? id),
    _ => '',
  };
}

/// Phrase complète traduite d'une action (MOD-17, MOD-19).
String auditSentence(AppLocalizations l10n, AuditEntry e, AuditLookup look) {
  final actor = e.actorId == 'system' ? l10n.adminSystem : (look.users[e.actorId]?.displayName ?? e.actorId);
  final target = auditTarget(l10n, e, look);
  return switch (e.action) {
    'approve_edit' => l10n.adminLogApproveEdit(actor, target),
    'reject_edit' => l10n.adminLogRejectEdit(actor, target),
    'hide_post' => l10n.adminLogHidePost(actor, target),
    'unhide_post' => l10n.adminLogUnhidePost(actor, target),
    'auto_hide_post' => l10n.adminLogAutoHidePost(actor, target),
    'delete_post' => l10n.adminLogDeletePost(actor, target),
    'delete_comment' => l10n.adminLogDeleteComment(actor, target),
    'suspend_user' => l10n.adminLogSuspendUser(actor, target),
    'reactivate_user' => l10n.adminLogReactivateUser(actor, target),
    'change_role' => l10n.adminLogChangeRole(actor, target),
    'dismiss_report' => l10n.adminLogDismissReport(actor, target),
    'resolve_report' => l10n.adminLogResolveReport(actor, target),
    'merge_spots' => l10n.adminLogMergeSpots(
      actor,
      target,
      look.spots[e.details['into']]?.title ?? (e.details['into'] as String? ?? ''),
    ),
    'edit_spot' => l10n.adminLogEditSpot(actor, target),
    'delete_spot' => l10n.adminLogDeleteSpot(actor, target),
    'update_settings' => l10n.adminLogUpdateSettings(actor),
    _ => l10n.adminLogUnknown(actor, e.action, target),
  };
}

/// Détails utiles : motif, champs, rôles, posts déplacés, seuil…
String auditDetails(AppLocalizations l10n, AuditEntry e) {
  final d = e.details;
  final parts = <String>[
    if (d['reason'] is String && (d['reason'] as String).isNotEmpty) l10n.adminMetaReason(d['reason'] as String),
    if (d['fields'] is List) l10n.adminMetaFields((d['fields'] as List).map((f) => fieldLabel(l10n, '$f')).join(', ')),
    if (d['from'] is String && d['to'] is String)
      l10n.adminMetaRole(
        roleLabel(l10n, UserRole.fromWire(d['from'] as String)),
        roleLabel(l10n, UserRole.fromWire(d['to'] as String)),
      ),
    if (d['movedPosts'] is num) l10n.adminMetaPosts((d['movedPosts'] as num).toInt()),
    if (d['autoHideThreshold'] is num) l10n.adminMetaThreshold((d['autoHideThreshold'] as num).toInt()),
    if (d['threshold'] is num) l10n.adminMetaThreshold((d['threshold'] as num).toInt()),
    if (d['count'] is num) l10n.adminMetaCount((d['count'] as num).toInt()),
    if (d['text'] is String) '« ${d['text']} »',
  ];
  return parts.join(' · ');
}

/// Icône et teinte de chaque action (`ACTION_META` de la maquette).
(IconData, Tone) auditStyle(String action) => switch (action) {
  'approve_edit' => (Icons.done_all, Tone.ok),
  'reject_edit' => (Icons.cancel_outlined, Tone.danger),
  'hide_post' => (Icons.visibility_off_outlined, Tone.warn),
  'unhide_post' => (Icons.visibility_outlined, Tone.ok),
  'auto_hide_post' => (Icons.bolt, Tone.warn),
  'delete_post' || 'delete_comment' => (Icons.delete_outline, Tone.danger),
  'suspend_user' => (Icons.block, Tone.danger),
  'reactivate_user' => (Icons.person_add_alt, Tone.ok),
  'change_role' => (Icons.shield_outlined, Tone.info),
  'dismiss_report' || 'resolve_report' => (Icons.archive_outlined, Tone.muted),
  'merge_spots' => (Icons.merge, Tone.info),
  'edit_spot' => (Icons.edit_outlined, Tone.info),
  'delete_spot' => (Icons.delete_forever_outlined, Tone.danger),
  'update_settings' => (Icons.tune, Tone.info),
  _ => (Icons.circle_outlined, Tone.muted),
};

/// Ouvre la cible d'une ligne (tiroir spot, aperçu de post, fiche utilisateur).
void openAuditTarget(BuildContext context, AuditEntry e) {
  switch (e.targetType) {
    case 'spot':
      openSpotEditor(context, e.targetId);
    case 'post':
      openPostPreview(context, e.targetId);
    case 'user':
      openUserDrawer(context, e.targetId);
    case 'comment' when e.details['postId'] is String:
      openPostPreview(context, e.details['postId'] as String);
  }
}

class AuditRow extends ConsumerWidget {
  const AuditRow({super.key, required this.entry, this.compact = false});

  final AuditEntry entry;

  /// Version courte (tableau de bord, fiche utilisateur) : sans avatar ni date complète.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final look = AuditLookup.of(ref);
    final details = auditDetails(l10n, entry);
    final isNew = entry.createdAt?.isAfter(ref.watch(adminSessionStartProvider)) ?? false;
    final canOpen = entry.targetType != 'settings';
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: canOpen ? () => openAuditTarget(context, entry) : null,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ActionIcon(action: entry.action, size: compact ? 32 : 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(auditSentence(l10n, entry, look), style: const TextStyle(fontSize: 14)),
                  if (details.isNotEmpty)
                    Text(details, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: colors.muted)),
                  const SizedBox(height: 2),
                  _AuditTime(entry: entry, compact: compact, isNew: isNew, actor: look.users[entry.actorId]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  const _ActionIcon({required this.action, required this.size});
  final String action;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (icon, tone) = auditStyle(action);
    final colors = context.colors;
    final (bg, fg) = switch (tone) {
      Tone.ok => (colors.primary.withValues(alpha: 0.15), context.primaryInk),
      Tone.danger => (colors.like.withValues(alpha: 0.1), colors.like),
      Tone.warn => (colors.star.withValues(alpha: 0.2), colors.fg),
      Tone.info => (colors.surface2, colors.fg),
      Tone.muted => (colors.surface2, colors.muted),
    };
    return CircleAvatar(radius: size / 2, backgroundColor: bg, child: Icon(icon, size: size * 0.45, color: fg));
  }
}

class _AuditTime extends StatelessWidget {
  const _AuditTime({required this.entry, required this.compact, required this.isNew, this.actor});
  final AuditEntry entry;
  final bool compact;
  final bool isNew;
  final AppUser? actor;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final ago = timeAgo(l10n, entry.createdAt);
    return Row(
      children: [
        if (!compact && actor != null) ...[AppAvatar(url: actor!.avatarUrl, size: 16), const SizedBox(width: 6)],
        Flexible(
          child: Text(
            compact ? ago : '${adminDateTime(context, entry.createdAt)} · $ago',
            style: TextStyle(fontSize: 12, color: colors.muted),
          ),
        ),
        if (isNew) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(color: colors.primary, borderRadius: BorderRadius.circular(99)),
            child: Text(l10n.adminAuditNew, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: colors.onPrimary)),
          ),
        ],
      ],
    );
  }
}
