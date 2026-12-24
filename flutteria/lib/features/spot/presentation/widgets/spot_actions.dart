import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/utils/share_links.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../domain/entities/entities.dart';
import '../providers/spot_providers.dart';
import '../screens/spot_edit_screen.dart';
import 'spot_bookmark_button.dart';
import 'spot_report_sheet.dart';

/// Feuille de partage native avec le lien profond du spot (décision 4).
/// Sans partage natif (navigateur de bureau), le lien est copié.
Future<void> shareSpot(BuildContext context, Spot spot) async {
  final url = spotShareUrl(spot.id);
  final copied = context.l10n.spotLinkCopied;
  try {
    final result = await SharePlus.instance.share(ShareParams(text: '${spot.title}\n$url', subject: spot.title));
    if (result.status != ShareResultStatus.unavailable) return;
  } catch (_) {
    // Partage indisponible : on copie le lien ci-dessous.
  }
  await Clipboard.setData(ClipboardData(text: url));
  if (context.mounted) showInfoSnackBar(context, copied);
}

/// Itinéraire dans l'app de cartes du téléphone (ou Google Maps sur le web).
Future<void> openDirections(BuildContext context, Spot spot) async {
  final p = spot.location;
  final uri = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=${p.lat},${p.lng}');
  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) showInfoSnackBar(context, context.l10n.spotDirectionsUnavailable);
}

/// Actions de la page Spot sur mobile : deux rangées comme la maquette.
class SpotMobileActions extends StatelessWidget {
  const SpotMobileActions({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: SpotBookmarkPill(spotId: spot.id)),
              const SizedBox(width: 8),
              Expanded(
                child: SpotActionButton(
                  icon: Icons.near_me_outlined,
                  label: l10n.commonDirections,
                  onPressed: () => openDirections(context, spot),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SpotActionButton(
                  icon: Icons.send_outlined,
                  label: l10n.commonShare,
                  onPressed: () => shareSpot(context, spot),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: SpotEditButton(spot: spot)),
              const SizedBox(width: 8),
              SpotReportButton(spot: spot),
            ],
          ),
        ],
      ),
    );
  }
}

/// Barre d'actions desktop : Publier ici, signet, partager, itinéraire,
/// modifier ou proposer, signaler.
class SpotDesktopActions extends StatelessWidget {
  const SpotDesktopActions({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        SpotActionButton(
          dense: true,
          icon: Icons.add_circle_outline,
          label: l10n.spotPublishHere,
          background: colors.primary,
          foreground: colors.onPrimary,
          onPressed: () => context.openCreate(spotId: spot.id),
        ),
        SpotBookmarkPill(spotId: spot.id, dense: true),
        SpotActionButton(
          dense: true,
          icon: Icons.send_outlined,
          label: l10n.commonShare,
          onPressed: () => shareSpot(context, spot),
        ),
        SpotActionButton(
          dense: true,
          icon: Icons.near_me_outlined,
          label: l10n.commonDirections,
          onPressed: () => openDirections(context, spot),
        ),
        SpotEditButton(spot: spot, dense: true),
        SpotReportButton(spot: spot, dense: true),
      ],
    );
  }
}

/// « Modifier » (créateur ou modérateur) ou « Proposer une modification ».
class SpotEditButton extends ConsumerWidget {
  const SpotEditButton({super.key, required this.spot, this.dense = false});

  final Spot spot;
  final bool dense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canEdit = ref.watch(canEditSpotProvider(spot.id));
    final l10n = context.l10n;
    return SpotActionButton(
      key: const ValueKey('spot-edit'),
      dense: dense,
      outlined: !dense,
      icon: canEdit ? Icons.edit_square : Icons.rate_review_outlined,
      label: canEdit ? l10n.commonEdit : l10n.spotPropose,
      onPressed: () => openSpotEditor(context, spot, canEdit: canEdit),
    );
  }
}

/// « Signaler » en rouge.
class SpotReportButton extends StatelessWidget {
  const SpotReportButton({super.key, required this.spot, this.dense = false});

  final Spot spot;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final like = context.colors.like;
    return SpotActionButton(
      dense: dense,
      outlined: !dense,
      background: dense ? like.withValues(alpha: 0.08) : null,
      foreground: like,
      icon: Icons.outlined_flag,
      label: context.l10n.commonReport,
      onPressed: () => showSpotReportSheet(context, spot.id),
    );
  }
}
