import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/location/location_providers.dart';
import '../../../../core/offline/offline_providers.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../data/providers.dart';
import '../../../../domain/usecases/usecases.dart';
import '../providers/create_providers.dart';
import 'new_spot_form.dart';
import 'spot_pick_row.dart';

/// Étape 3 : choisir un spot proche / chercher par nom, ou en créer un.
class StepSpot extends ConsumerWidget {
  const StepSpot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(createPostProvider.select((s) => s.spotMode));
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: switch (mode) {
        SpotMode.existing => const _ExistingSpot(key: ValueKey('existing')),
        SpotMode.newSpot => const NewSpotFormView(key: ValueKey('new')),
        SpotMode.pick => const _SpotPicker(key: ValueKey('pick')),
      },
    );
  }
}

/// Bandeau « Vous êtes hors ligne : le post sera mis en file… ».
class OfflineNote extends ConsumerWidget {
  const OfflineNote({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(isOnlineProvider)) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: context.colors.surface2, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          const Icon(Icons.cloud_off_outlined, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(context.l10n.createOfflineNote, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}

/// Spot déjà choisi (ou présélectionné par « Publier ici ») + « Changer de spot ».
class _ExistingSpot extends ConsumerWidget {
  const _ExistingSpot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ref.watch(createPostProvider.select((s) => s.selectedSpotId));
    final spot = id == null ? null : ref.watch(spotsByIdProvider)[id];
    final position = ref.watch(currentPositionProvider);
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const OfflineNote(),
        Text(l10n.createSelectedSpot, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        if (spot == null)
          const Center(
            child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()),
          )
        else
          SpotPickRow(spot: spot, distanceKm: haversineKm(position, spot.location), selected: true),
        const SizedBox(height: 12),
        FilledButton.tonal(
          onPressed: ref.read(createPostProvider.notifier).changeSpot,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(44)),
          child: Text(l10n.createChangeSpot),
        ),
      ],
    );
  }
}

/// Recherche + « Créer un nouveau spot » + liste des spots proches.
class _SpotPicker extends ConsumerWidget {
  const _SpotPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(createPostProvider.notifier);
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const OfflineNote(),
        TextFormField(
          initialValue: ref.read(createPostProvider).spotQuery,
          onChanged: notifier.setSpotQuery,
          decoration: InputDecoration(hintText: l10n.createSearchSpot, prefixIcon: const Icon(Icons.search)),
        ),
        const SizedBox(height: 12),
        _NewSpotButton(onPressed: notifier.startNewSpot),
        const SizedBox(height: 14),
        const _SpotChoices(),
      ],
    );
  }
}

class _NewSpotButton extends StatelessWidget {
  const _NewSpotButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final primary = context.colors.primary;
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.add_circle_outline),
      label: Text(context.l10n.createNewSpot),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        foregroundColor: primary,
        side: BorderSide(color: primary, width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Titre (« Spots proches de vous » ou « n résultat(s) ») et lignes de spots.
class _SpotChoices extends ConsumerWidget {
  const _SpotChoices();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searching = ref.watch(createPostProvider.select((s) => s.spotQuery.trim().isNotEmpty));
    final choices = ref.watch(spotChoicesProvider);
    final l10n = context.l10n;
    return AsyncValueView<List<SpotDistance>>(
      value: choices,
      onRetry: () => ref.invalidate(allSpotsIncludingMergedProvider),
      data: (list) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(searching ? Icons.search : Icons.near_me, size: 16, color: context.colors.primary),
              const SizedBox(width: 6),
              Text(
                searching ? l10n.createResults(list.length) : l10n.createNearbySpots,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(l10n.createNoSpotFound, style: TextStyle(color: context.colors.muted)),
              ),
            ),
          for (final item in list)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: SpotPickRow(
                spot: item.spot,
                distanceKm: item.distanceKm,
                onTap: () => ref.read(createPostProvider.notifier).pickSpot(item.spot.id),
              ),
            ),
        ],
      ),
    );
  }
}
