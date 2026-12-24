import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../widgets/spot_actions.dart';
import 'spot_desktop_body.dart';
import 'spot_mobile_body.dart';

/// Page Spot (`…/spot/:spotId`) : les 3 états du spot (chargement, erreur,
/// données), « introuvable », et la redirection d'un spot fusionné (SPOT-27).
class SpotScreen extends ConsumerWidget {
  const SpotScreen({super.key, required this.spotId});

  final String spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spot = ref.watch(spotProvider(spotId));
    return spot.when(
      loading: () => const _SpotScaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => _SpotScaffold(
        body: ErrorView(error: e, onRetry: () => ref.invalidate(spotProvider(spotId))),
      ),
      data: (s) {
        if (s == null) {
          return _SpotScaffold(
            body: EmptyState(icon: Icons.location_off_outlined, message: context.l10n.spotNotFound),
          );
        }
        if (s.isMerged && s.mergedInto != null) return _MergedRedirect(spot: s);
        return context.isDesktop ? SpotDesktopBody(spot: s) : SpotMobileBody(spot: s);
      },
    );
  }
}

/// En-tête mobile de la page : retour, catégorie + nom au centre, partager.
class SpotAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SpotAppBar({super.key, this.spot});

  final Spot? spot;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final s = spot;
    final colors = context.colors;
    return AppBar(
      centerTitle: true,
      shape: Border(bottom: BorderSide(color: colors.line)),
      title: s == null
          ? null
          : Column(
              children: [
                Text(categoryLabel(context.l10n, s.category).toUpperCase(),
                    style: TextStyle(fontSize: 11, color: colors.muted, letterSpacing: 1)),
                Text(s.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
              ],
            ),
      actions: [
        if (s != null)
          IconButton(
            tooltip: context.l10n.commonShare,
            icon: const Icon(Icons.send_outlined),
            onPressed: () => shareSpot(context, s),
          ),
      ],
    );
  }
}

class _SpotScaffold extends StatelessWidget {
  const _SpotScaffold({required this.body});

  final Widget body;

  @override
  Widget build(BuildContext context) => Scaffold(appBar: const SpotAppBar(), body: SafeArea(child: body));
}

/// Spot fusionné : message, puis remplacement par la page du spot cible.
class _MergedRedirect extends StatefulWidget {
  const _MergedRedirect({required this.spot});

  final Spot spot;

  @override
  State<_MergedRedirect> createState() => _MergedRedirectState();
}

class _MergedRedirectState extends State<_MergedRedirect> {
  @override
  void initState() {
    super.initState();
    // Après la première image : on ne navigue pas pendant un build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showInfoSnackBar(context, context.l10n.spotMergedNotice);
      final target = widget.spot.mergedInto!;
      if (GoRouter.maybeOf(context) != null) context.replaceSpot(target);
    });
  }

  @override
  Widget build(BuildContext context) {
    return _SpotScaffold(
      body: EmptyState(icon: Icons.merge_type, message: context.l10n.spotMergedNotice),
    );
  }
}

/// Titre de section (« Notes et avis », « À PROPOS »).
class SpotSectionTitle extends StatelessWidget {
  const SpotSectionTitle(this.text, {super.key, this.upper = false});

  final String text;

  /// Desktop : petit titre en capitales grises (« À PROPOS »).
  final bool upper;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        upper ? text.toUpperCase() : text,
        style: upper
            ? TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: context.colors.muted, letterSpacing: 0.8)
            : const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    );
  }
}
