import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../domain/usecases/usecases.dart';
import '../providers/create_providers.dart';
import 'new_spot_form.dart';
import 'spot_pick_row.dart';

/// Position du nouveau spot : bouton GPS, ou recherche d'adresse avec
/// suggestions ; une fois choisie, une carte récapitulative « Modifier ».
class LocationBlock extends ConsumerWidget {
  const LocationBlock({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = ref.watch(createPostProvider.select((s) => s.newSpot.location));
    final showError = ref.watch(createPostProvider.select((s) => s.triedNext && s.newSpot.location == null));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: location == null
              ? const _LocationInputs(key: ValueKey('inputs'))
              : _PickedLocationCard(key: const ValueKey('picked'), location: location),
        ),
        FieldErrorText(showError ? context.l10n.createErrorLocation : null),
      ],
    );
  }
}

class _LocationInputs extends ConsumerWidget {
  const _LocationInputs({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loading = ref.watch(createPostProvider.select((s) => s.newSpot.gpsLoading));
    final notifier = ref.read(createPostProvider.notifier);
    final l10n = context.l10n;
    final muted = context.colors.muted;
    return Column(
      children: [
        FilledButton.tonalIcon(
          onPressed: loading ? null : () => notifier.useGps(lang: context.languageCode),
          icon: loading
              ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : Icon(Icons.near_me_outlined, color: context.colors.primary),
          label: Text(loading ? l10n.createLocating : l10n.createUseGps),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(44)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(l10n.createOr, style: TextStyle(fontSize: 12, color: muted)),
              ),
              const Expanded(child: Divider()),
            ],
          ),
        ),
        TextFormField(
          initialValue: ref.read(createPostProvider).newSpot.addressQuery,
          onChanged: notifier.setAddressQuery,
          decoration: InputDecoration(hintText: l10n.createSearchAddress, prefixIcon: const Icon(Icons.search)),
        ),
        const _AddressSuggestions(),
      ],
    );
  }
}

/// Résultats de `/geocode/search` (5 au plus) pour le texte « debouncé ».
class _AddressSuggestions extends ConsumerWidget {
  const _AddressSuggestions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(createPostProvider.select((s) => s.newSpot.addressSearch));
    if (query.length < 2) return const SizedBox.shrink();
    final results = ref.watch(addressSuggestionsProvider((query: query, lang: context.languageCode)));
    final l10n = context.l10n;
    final colors = context.colors;
    Widget message(String text) => ListTile(
      dense: true,
      title: Text(text, style: TextStyle(color: colors.muted)),
    );
    return Container(
      margin: const EdgeInsets.only(top: 4),
      decoration: BoxDecoration(
        border: Border.all(color: colors.line),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: results.when(
        loading: () => message(l10n.createSearching),
        error: (_, _) => message(l10n.createAddressError),
        data: (places) => places.isEmpty
            ? message(l10n.createNoAddress)
            : Column(
                children: [
                  for (final place in places)
                    ListTile(
                      dense: true,
                      leading: Icon(Icons.location_on_outlined, color: colors.muted),
                      title: Text(place.label),
                      onTap: () => ref.read(createPostProvider.notifier).pickAddress(place),
                    ),
                ],
              ),
      ),
    );
  }
}

/// Position choisie : libellé, source (GPS / Adresse) et coordonnées.
class _PickedLocationCard extends ConsumerWidget {
  const _PickedLocationCard({super.key, required this.location});
  final PickedLocation location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final p = location.position;
    final source = location.fromGps ? l10n.createGpsSource : l10n.createAddressSource;
    return Container(
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.06),
        border: Border.all(color: colors.primary),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          if (context.isDesktop) _MiniMap(position: p),
          ListTile(
            leading: CircleAvatar(
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              child: Icon(location.fromGps ? Icons.navigation : Icons.location_on),
            ),
            title: Text(
              location.label.isEmpty ? l10n.createUseGps : location.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              location.approximate
                  ? l10n.createGpsApprox
                  : '$source · ${p.lat.toStringAsFixed(4)}, ${p.lng.toStringAsFixed(4)}',
            ),
            trailing: TextButton(
              onPressed: ref.read(createPostProvider.notifier).clearLocation,
              child: Text(l10n.createChange),
            ),
          ),
        ],
      ),
    );
  }
}

/// Mini-carte (desktop) : toucher la carte déplace l'épingle du nouveau spot.
class _MiniMap extends ConsumerWidget {
  const _MiniMap({required this.position});
  final GeoPosition position;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final point = LatLng(position.lat, position.lng);
    return SizedBox(
      height: 170,
      child: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: point,
              initialZoom: 16,
              onTap: (_, ll) =>
                  ref.read(createPostProvider.notifier).moveLocation(GeoPosition(ll.latitude, ll.longitude)),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'fr.hainu.flutteria',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: point,
                    width: 36,
                    height: 36,
                    alignment: Alignment.topCenter,
                    child: Icon(Icons.location_on, size: 36, color: context.colors.primary),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            left: 8,
            bottom: 6,
            child: Text(
              context.l10n.createMapHint,
              style: const TextStyle(fontSize: 11, shadows: [Shadow(color: Colors.white, blurRadius: 4)]),
            ),
          ),
        ],
      ),
    );
  }
}

/// Anti-doublon (SPOT-24) : un spot existe à 50 m ou moins → « Utiliser ce spot ».
class DuplicateBlock extends ConsumerWidget {
  const DuplicateBlock({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dups = ref.watch(duplicatesProvider);
    final ignored = ref.watch(createPostProvider.select((s) => s.newSpot.dupIgnored));
    final visible = dups.isNotEmpty && !ignored;
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      child: visible ? _DuplicateCard(dups: dups) : const SizedBox(width: double.infinity),
    );
  }
}

class _DuplicateCard extends ConsumerWidget {
  const _DuplicateCard({required this.dups});
  final List<SpotDistance> dups;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final notifier = ref.read(createPostProvider.notifier);
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.star.withValues(alpha: 0.1),
        border: Border.all(color: colors.star, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning, color: colors.star, size: 20),
              const SizedBox(width: 6),
              Expanded(
                child: Text(l10n.createDupTitle, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(l10n.createDupHint, style: TextStyle(fontSize: 12.5, color: colors.muted)),
          for (final d in dups) ...[
            const SizedBox(height: 8),
            SpotPickRow(
              spot: d.spot,
              distanceKm: d.distanceKm,
              actionLabel: l10n.createDupUse,
              onTap: () => notifier.useDuplicate(d.spot.id),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 4, top: 4),
              child: Text(
                l10n.createDupDistance((d.distanceKm * 1000).round()),
                style: TextStyle(fontSize: 11.5, color: colors.muted),
              ),
            ),
          ],
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: notifier.ignoreDuplicate,
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(40), backgroundColor: colors.bg),
            child: Text(l10n.createDupIgnore),
          ),
        ],
      ),
    );
  }
}
