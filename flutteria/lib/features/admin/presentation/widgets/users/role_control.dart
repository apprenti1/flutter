// Contrôle du rôle d'un compte (ROLE-04) : liste déroulante pour un admin,
// badge verrouillé avec explication pour un modérateur, « (vous) » pour soi.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/theme/spot_colors.dart';
import '../../../../../data/providers.dart';
import '../../../../../domain/entities/entities.dart';
import '../../providers/admin_providers.dart';
import '../common/admin_feedback.dart';
import '../common/admin_fields.dart';
import '../common/admin_format.dart';
import '../common/admin_ui.dart';
import '../common/moderation_flows.dart';

class RoleControl extends ConsumerWidget {
  const RoleControl({super.key, required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final me = ref.watch(currentUidProvider);
    final isAdmin = ref.watch(adminIsAdminProvider);
    if (user.uid == me) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RoleBadge(user.role),
          const SizedBox(width: 4),
          Text('(${l10n.adminYou})', style: TextStyle(fontSize: 12, color: context.colors.muted)),
        ],
      );
    }
    if (!isAdmin) {
      return Tooltip(
        message: l10n.adminRoleLocked,
        child: InkWell(
          onTap: () => showAdminToast(context, l10n.adminRoleLocked, icon: Icons.lock_outline, tone: Tone.warn),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [RoleBadge(user.role), const SizedBox(width: 4), Icon(Icons.lock_outline, size: 14, color: context.colors.muted)],
          ),
        ),
      );
    }
    return AdminDropdown<UserRole>(
      value: user.role,
      label: l10n.adminUserRole,
      items: [for (final r in UserRole.values) (r, roleLabel(l10n, r))],
      onChanged: (r) => changeRoleFlow(context, ref, user, r),
    );
  }
}

/// Contrôle segmenté du rôle dans la fiche utilisateur (admin seulement).
class RoleSegment extends ConsumerWidget {
  const RoleSegment({super.key, required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final me = ref.watch(currentUidProvider);
    if (user.uid == me || !ref.watch(adminIsAdminProvider)) return RoleControl(user: user);
    return AdminSegmented<UserRole>(
      items: [for (final r in UserRole.values) SegmentItem(r, roleLabel(l10n, r))],
      value: user.role,
      onChanged: (r) => changeRoleFlow(context, ref, user, r),
    );
  }
}

/// Bouton Suspendre / Réactiver (icône dans la table, complet dans la fiche).
class SuspendButton extends ConsumerWidget {
  const SuspendButton({super.key, required this.user, this.full = false});
  final AppUser user;
  final bool full;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (user.uid == ref.watch(currentUidProvider)) return const SizedBox.shrink();
    final suspended = user.isSuspended;
    void act() => suspended ? reactivateFlow(context, ref, user) : suspendFlow(context, ref, user);
    final label = suspended ? l10n.adminActReactivate : l10n.adminActSuspend;
    if (!full) {
      return AdminIconButton(icon: suspended ? Icons.person_add_alt : Icons.block, tooltip: label, danger: !suspended, onPressed: act);
    }
    return AdminButton(
      label: label,
      icon: suspended ? Icons.person_add_alt : Icons.block,
      kind: suspended ? AdminButtonKind.ghost : AdminButtonKind.danger,
      onPressed: act,
    );
  }
}
