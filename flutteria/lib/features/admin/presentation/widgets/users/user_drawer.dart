// Fiche d'un utilisateur (BO-09) : profil, chiffres, rôle et statut,
// posts récents, propositions, signalements, historique de modération.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/router/routes.dart';
import '../../../../../core/theme/spot_colors.dart';
import '../../../../../core/widgets/app_avatar.dart';
import '../../../../../data/providers.dart';
import '../../../../../domain/entities/entities.dart';
import '../../../domain/admin_rules.dart';
import '../../providers/admin_filters.dart';
import '../../providers/admin_providers.dart';
import '../admin_openers.dart';
import '../audit/audit_row.dart';
import '../common/admin_feedback.dart';
import '../common/admin_format.dart';
import '../common/admin_ui.dart';
import '../posts/media_viewer.dart';
import 'role_control.dart';

class UserDrawer extends ConsumerWidget {
  const UserDrawer({super.key, required this.uid});
  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(adminUsersByIdProvider)[uid];
    if (user == null) {
      return Column(
        children: [
          AdminLayerHeader(title: l10n.adminUserDetails, icon: Icons.account_circle_outlined),
          AdminEmpty(icon: Icons.person_off_outlined, title: l10n.adminUnknownUser),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminLayerHeader(title: l10n.adminUserDetails, subtitle: '@${user.handle}', icon: Icons.account_circle_outlined),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _Profile(user: user),
              const SizedBox(height: 20),
              _Stats(user: user),
              const SizedBox(height: 20),
              _RoleStatus(user: user),
              const SizedBox(height: 24),
              _RecentPosts(uid: uid),
              const SizedBox(height: 24),
              _UserReports(uid: uid),
              const SizedBox(height: 24),
              _History(uid: uid),
            ],
          ),
        ),
      ],
    );
  }
}

class _Profile extends StatelessWidget {
  const _Profile({required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Opacity(opacity: user.isSuspended ? 0.5 : 1, child: AppAvatar(url: user.avatarUrl, size: 72)),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(user.displayName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              Text('@${user.handle} · ${l10n.adminUserJoined(adminDate(context, user.createdAt))}', style: TextStyle(fontSize: 14, color: colors.muted)),
              Wrap(spacing: 4, children: [RoleBadge(user.role), StatusBadge(user.status)]),
              if (user.isSuspended && (user.suspendedReason ?? '').isNotEmpty)
                Text(l10n.adminUserSuspendedReason(user.suspendedReason!), style: TextStyle(fontSize: 12, color: colors.like)),
              if (user.bio.isNotEmpty) Text(user.bio, style: const TextStyle(fontSize: 14)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stats extends ConsumerWidget {
  const _Stats({required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final posts = (ref.watch(adminPostsProvider).value ?? const <Post>[]).where((p) => p.authorId == user.uid).toList();
    final spots = (ref.watch(allSpotsProvider).value ?? const <Spot>[]).where((s) => s.authorId == user.uid).length;
    final reports = reportsAgainstUser(user.uid, ref.watch(adminReportsProvider).value ?? const [], ref.watch(adminPostsByIdProvider));
    final stats = [
      (l10n.adminUserPosts, posts.length),
      (l10n.adminUserSpots, spots),
      (l10n.adminUserLikes, posts.fold(0, (a, p) => a + p.likeCount)),
      (l10n.adminUserReportsAgainst, reports.length),
    ];
    return Row(
      children: [
        for (final (label, value) in stats)
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  Text('$value', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                  Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: colors.muted)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _RoleStatus extends ConsumerWidget {
  const _RoleStatus({required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final me = ref.watch(currentUidProvider);
    final done = (ref.watch(adminAuditLogProvider).value ?? const <AuditEntry>[]).where((a) => a.actorId == user.uid).length;
    final suggestions = (ref.watch(adminSuggestionsProvider).value ?? const <EditSuggestion>[]).where((s) => s.authorId == user.uid);
    int count(SuggestionStatus st) => suggestions.where((s) => s.status == st).length;
    Widget line(String label, Widget control) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)), control],
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: colors.line)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          line(l10n.adminUserRole, RoleSegment(user: user)),
          if (user.uid != me) ...[Divider(color: colors.line), line(l10n.adminColStatus, SuspendButton(user: user, full: true))],
          Divider(color: colors.line),
          line(l10n.adminUserSuggestions, Text(l10n.adminUserSugStats(count(SuggestionStatus.pending), count(SuggestionStatus.approved), count(SuggestionStatus.rejected)), style: TextStyle(fontSize: 14, color: colors.muted))),
          if (user.isModerator) ...[
            Divider(color: colors.line),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(l10n.adminUserActionsDone(done), style: TextStyle(fontSize: 12, color: colors.muted)),
            ),
          ],
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
  );
}

class _RecentPosts extends ConsumerWidget {
  const _RecentPosts({required this.uid});
  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final posts = (ref.watch(adminPostsProvider).value ?? const <Post>[]).where((p) => p.authorId == uid).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title('${l10n.adminUserPosts} (${posts.length})'),
        if (posts.isEmpty)
          Text(l10n.adminUserNoPosts, style: TextStyle(fontSize: 14, color: context.colors.muted))
        else
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: [
              for (final p in posts)
                Tooltip(
                  message: p.caption,
                  child: InkWell(onTap: () => openPostPreview(context, p.id), child: LayoutBuilder(builder: (_, c) => PostThumb(post: p, size: c.maxWidth))),
                ),
            ],
          ),
      ],
    );
  }
}

class _UserReports extends ConsumerWidget {
  const _UserReports({required this.uid});
  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final reports = reportsAgainstUser(uid, ref.watch(adminReportsProvider).value ?? const [], ref.watch(adminPostsByIdProvider));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(l10n.adminUserReportsList),
        if (reports.isEmpty) Text(l10n.adminUserNoReports, style: TextStyle(fontSize: 14, color: context.colors.muted)),
        for (final r in reports)
          ListTile(
            dense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            leading: Icon(targetTypeIcon(r.targetType), size: 18),
            title: Row(
              children: [
                ToneChip(label: reasonLabel(l10n, r.reason)),
                const SizedBox(width: 6),
                Expanded(child: Text(r.details.isEmpty ? targetTypeLabel(l10n, r.targetType) : r.details, overflow: TextOverflow.ellipsis)),
              ],
            ),
            trailing: ReportStatusBadge(r.status),
            onTap: () {
              // Ouvre la page Signalements sur ce groupe.
              ref.read(reportsFilterProvider.notifier).focus(groupKey(r.targetType, r.targetId));
              Navigator.of(context).maybePop();
              context.go(Routes.adminReports);
            },
          ),
      ],
    );
  }
}

class _History extends ConsumerWidget {
  const _History({required this.uid});
  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final posts = ref.watch(adminPostsByIdProvider);
    final history = (ref.watch(adminAuditLogProvider).value ?? const <AuditEntry>[])
        .where((a) => (a.targetType == 'user' && a.targetId == uid) || (a.targetType == 'post' && posts[a.targetId]?.authorId == uid))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(l10n.adminUserHistory),
        if (history.isEmpty) Text(l10n.adminUserNoHistory, style: TextStyle(fontSize: 14, color: context.colors.muted)),
        for (final a in history) AuditRow(entry: a, compact: true),
      ],
    );
  }
}
