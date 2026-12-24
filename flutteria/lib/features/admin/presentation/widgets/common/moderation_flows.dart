// Parcours de modération partagés par plusieurs écrans (signalements, posts,
// utilisateurs, fiches) : confirmation → action → toast. L'API revérifie
// toujours le rôle ; ces contrôles évitent juste un aller-retour inutile.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/theme/spot_colors.dart';
import '../../../../../data/providers.dart';
import '../../../../../domain/entities/entities.dart';
import '../../../domain/admin_rules.dart';
import '../../providers/admin_actions.dart';
import '../../providers/admin_providers.dart';
import 'admin_feedback.dart';
import 'admin_format.dart';
import 'admin_ui.dart';

/// Masquer ou réafficher un post (MOD-12) : immédiat, réversible, sans confirmation.
Future<void> togglePostHidden(BuildContext context, WidgetRef ref, Post post) {
  final l10n = context.l10n;
  final hide = !post.hidden;
  return runAdminAction(
    context,
    () => ref.read(adminActionsProvider).setPostHidden(post.id, hidden: hide),
    success: () => hide ? l10n.adminToastPostHidden : l10n.adminToastPostShown,
    icon: hide ? Icons.visibility_off_outlined : Icons.visibility_outlined,
  );
}

/// Supprimer un commentaire (MOD-13) après confirmation (texte cité).
Future<void> deleteCommentFlow(BuildContext context, WidgetRef ref, Comment comment) async {
  final l10n = context.l10n;
  final author = userOrUnknown(context, ref.read(adminUsersByIdProvider), comment.authorId);
  final ok = await showAdminConfirm(
    context,
    title: l10n.adminCommentDeleteTitle,
    body: l10n.adminCommentDeleteBody(author.handle),
    extra: _Quote(comment.text),
    icon: Icons.delete_outline,
    destructive: true,
    confirmLabel: l10n.commonDelete,
  );
  if (ok == null || !context.mounted) return;
  await runAdminAction(
    context,
    () => ref.read(adminActionsProvider).deleteComment(comment.postId, comment.id),
    success: () => l10n.adminToastCommentDeleted,
    icon: Icons.delete_outline,
  );
}

class _Quote extends StatelessWidget {
  const _Quote(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(color: context.colors.surface, borderRadius: BorderRadius.circular(8)),
    child: Text(text, style: const TextStyle(fontSize: 14)),
  );
}

/// Peut-on suspendre / réactiver [user] ? Sinon, toast d'explication (ROLE-04).
bool _canModerate(BuildContext context, WidgetRef ref, AppUser user) {
  final l10n = context.l10n;
  if (user.uid == ref.read(currentUidProvider)) {
    showAdminToast(context, l10n.adminSuspSelf, icon: Icons.error_outline, tone: Tone.warn);
    return false;
  }
  if (!ref.read(adminIsAdminProvider) && user.role != UserRole.user) {
    showAdminToast(context, l10n.adminSuspMod, icon: Icons.lock_outline, tone: Tone.warn);
    return false;
  }
  return true;
}

/// Suspendre un compte avec un motif obligatoire (MOD-14).
Future<void> suspendFlow(BuildContext context, WidgetRef ref, AppUser user) async {
  if (!_canModerate(context, ref, user)) return;
  final l10n = context.l10n;
  final reason = await showAdminConfirm(
    context,
    title: l10n.adminSuspTitle(user.handle),
    body: l10n.adminSuspBody,
    icon: Icons.block,
    destructive: true,
    confirmLabel: l10n.adminActSuspend,
    reason: ReasonSpec(
      label: l10n.adminSuspReason,
      presets: [l10n.adminPresetSpam, l10n.adminPresetHarass, l10n.adminPresetFake, l10n.adminPresetInappropriate],
    ),
  );
  if (reason == null || !context.mounted) return;
  await runAdminAction(
    context,
    () => ref.read(adminActionsProvider).suspendUser(user.uid, reason),
    success: () => l10n.adminToastUserSuspended(user.handle),
    icon: Icons.block,
  );
}

/// Réactiver un compte suspendu.
Future<void> reactivateFlow(BuildContext context, WidgetRef ref, AppUser user) async {
  if (!_canModerate(context, ref, user)) return;
  final l10n = context.l10n;
  final ok = await showAdminConfirm(
    context,
    title: l10n.adminReactTitle(user.handle),
    body: l10n.adminReactBody,
    icon: Icons.person_add_alt,
    confirmLabel: l10n.adminActReactivate,
  );
  if (ok == null || !context.mounted) return;
  await runAdminAction(
    context,
    () => ref.read(adminActionsProvider).reactivateUser(user.uid),
    success: () => l10n.adminToastUserReactivated(user.handle),
    icon: Icons.person_add_alt,
  );
}

/// Changer le rôle (admin seulement, ROLE-04) après confirmation.
Future<void> changeRoleFlow(BuildContext context, WidgetRef ref, AppUser user, UserRole role) async {
  final l10n = context.l10n;
  if (user.role == role) return;
  if (!ref.read(adminIsAdminProvider)) {
    showAdminToast(context, l10n.adminRoleLocked, icon: Icons.lock_outline, tone: Tone.warn);
    return;
  }
  if (user.uid == ref.read(currentUidProvider)) {
    showAdminToast(context, l10n.adminRoleSelf, icon: Icons.lock_outline, tone: Tone.warn);
    return;
  }
  final ok = await showAdminConfirm(
    context,
    title: l10n.adminRoleTitle(user.handle),
    body: l10n.adminRoleBody(roleLabel(l10n, user.role), roleLabel(l10n, role), user.displayName),
    icon: Icons.shield_outlined,
  );
  if (ok == null || !context.mounted) return;
  await runAdminAction(
    context,
    () => ref.read(adminActionsProvider).setRole(user.uid, role),
    success: () => l10n.adminRoleDone(user.handle, roleLabel(l10n, role)),
    icon: Icons.verified_user_outlined,
  );
}

/// Classer sans suite les signalements ouverts d'une cible (MOD-11).
Future<void> dismissFlow(BuildContext context, WidgetRef ref, ReportGroup group) async {
  final l10n = context.l10n;
  final ok = await showAdminConfirm(
    context,
    title: l10n.adminRepDismissTitle,
    body: l10n.adminRepDismissBody(group.openCount),
    icon: Icons.archive_outlined,
    confirmLabel: l10n.adminActDismiss,
  );
  if (ok == null || !context.mounted) return;
  var n = 0;
  await runAdminAction(
    context,
    () async => n = await ref.read(adminActionsProvider).dismissReports(group.targetType, group.targetId),
    success: () => l10n.adminToastDismissed(n),
    icon: Icons.archive_outlined,
  );
}
