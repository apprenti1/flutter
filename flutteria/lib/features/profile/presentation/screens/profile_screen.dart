import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../data/providers.dart';
import '../widgets/profile_actions.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_tabs.dart';

/// Profil (`.../user/:uid`), le sien ou celui d'un autre (PROF-15, PROF-16).
///
/// La page n'écoute que « le profil existe-t-il ? » : quand un compteur change
/// (abonnés…), seul l'en-tête se reconstruit, pas la grille des posts.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key, required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exists = ref.watch(userProvider(uid).select((user) => user.whenData((u) => u != null)));
    return AsyncValueView<bool>(
      value: exists,
      onRetry: () => ref.invalidate(userProvider(uid)),
      loading: const Scaffold(body: Center(child: CircularProgressIndicator())),
      data: (exists) => exists
          ? _ProfileView(uid: uid)
          : Scaffold(
              appBar: AppBar(),
              body: EmptyState(icon: Icons.person_off_outlined, message: context.l10n.profileNotFound),
            ),
    );
  }
}

class _ProfileView extends ConsumerWidget {
  const _ProfileView({required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMe = ref.watch(currentUidProvider) == uid;
    final handle = ref.watch(userProvider(uid).select((u) => u.value?.label ?? ''));
    final l10n = context.l10n;
    final desktop = context.isDesktop;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(handle, style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          if (isMe)
            IconButton(
              tooltip: l10n.navSettings,
              icon: const Icon(Icons.settings_outlined),
              onPressed: context.openSettings,
            )
          else
            IconButton(
              tooltip: l10n.profileMore,
              icon: const Icon(Icons.more_horiz),
              onPressed: () => showUserMenu(context, ref, uid),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            // Sur desktop, le profil est centré comme dans la maquette.
            constraints: const BoxConstraints(maxWidth: 935),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: desktop
                      ? DesktopProfileHeader(uid: uid, isMe: isMe)
                      : MobileProfileHeader(uid: uid, isMe: isMe),
                ),
                SliverToBoxAdapter(child: ProfileTabBar(uid: uid, isMe: isMe, desktop: desktop)),
                SliverToBoxAdapter(child: ProfileTabContent(uid: uid, isMe: isMe)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
