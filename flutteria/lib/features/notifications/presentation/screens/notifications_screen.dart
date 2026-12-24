import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../domain/usecases/notification_groups.dart';
import '../providers/notifications_providers.dart';
import '../widgets/notification_tile.dart';

/// Notifications (`.../notifications`) : groupées Aujourd'hui / Cette semaine /
/// Plus tôt, non lues surlignées, « Tout marquer comme lu » (NOTIF-06 à NOTIF-10).
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: Text(context.l10n.navNotifications)),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: Breakpoints.contentMaxWidth),
            child: Column(
              children: [
                const _ReadAllBar(),
                Expanded(
                  child: AsyncValueView<Map<NotificationGroup, List<AppNotification>>>(
                    value: ref.watch(groupedNotificationsProvider),
                    onRetry: () => ref.invalidate(notificationsProvider),
                    // Fondu entre le chargement et la liste.
                    data: (groups) => AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: groups.isEmpty
                          ? EmptyState(icon: Icons.notifications_none, message: context.l10n.notifEmpty)
                          : _GroupedList(groups: groups),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// « 3 non lues » + bouton « Tout marquer comme lu » (désactivé si tout est lu).
class _ReadAllBar extends ConsumerWidget {
  const _ReadAllBar();

  Future<void> _readAll(BuildContext context, WidgetRef ref) async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    final message = context.l10n.notifAllRead;
    try {
      await ref.read(notificationRepositoryProvider).markAllRead(uid);
      if (context.mounted) showInfoSnackBar(context, message);
    } catch (error) {
      if (context.mounted) showErrorSnackBar(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final unread = ref.watch(unreadNotificationsCountProvider).value ?? 0;
    return Container(
      height: 44,
      padding: const EdgeInsets.only(left: 16, right: 4),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: colors.line))),
      child: Row(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Text(
                unread > 0 ? l10n.notifUnreadCount(unread) : l10n.notifAllCaughtUp,
                key: ValueKey(unread),
                style: TextStyle(fontSize: 13, color: colors.muted),
              ),
            ),
          ),
          TextButton.icon(
            onPressed: unread > 0 ? () => _readAll(context, ref) : null,
            icon: const Icon(Icons.done_all, size: 18),
            label: Text(l10n.notifReadAll, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _GroupedList extends StatelessWidget {
  const _GroupedList({required this.groups});

  final Map<NotificationGroup, List<AppNotification>> groups;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String title(NotificationGroup g) => switch (g) {
      NotificationGroup.today => l10n.notifGroupToday,
      NotificationGroup.thisWeek => l10n.notifGroupWeek,
      NotificationGroup.earlier => l10n.notifGroupEarlier,
    };
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        for (final entry in groups.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
            child: Text(title(entry.key), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          ),
          for (final n in entry.value) NotificationTile(key: ValueKey(n.id), notification: n),
        ],
      ],
    );
  }
}
