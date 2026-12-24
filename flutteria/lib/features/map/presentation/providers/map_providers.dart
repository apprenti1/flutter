import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/location/location_providers.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../domain/usecases/usecases.dart';

/// Onglets de la liste sous la carte.
enum MapListTab { spots, posts }

/// État de l'écran Carte (rien de lié au widget FlutterMap lui-même).
class MapState {
  const MapState({
    this.pin,
    this.radiusKm = 1,
    this.category,
    this.selectedSpotId,
    this.tab = MapListTab.spots,
    this.focusSerial = 0,
    this.fitSerial = 0,
    this.placing = false,
  });

  /// Repère posé par l'utilisateur (GEO-14), `null` = autour de moi.
  final GeoPosition? pin;

  /// Rayon de recherche, 100 m à 10 km (GEO-15), 1 km par défaut.
  final double radiusKm;

  /// Filtre de catégorie, `null` = tout.
  final Category? category;

  /// Spot dont l'aperçu est ouvert.
  final String? selectedSpotId;
  final MapListTab tab;

  /// Change quand la carte doit se recentrer sur [selectedSpotId]
  /// (« Voir sur la carte » depuis la page Spot, ligne de la liste).
  final int focusSerial;

  /// Change quand la carte doit cadrer le cercle de recherche (« Autour de moi »).
  final int fitSerial;

  /// Desktop : mode « Poser un signet » actif, le prochain clic pose le repère.
  final bool placing;

  MapState _copy({
    GeoPosition? Function()? pin,
    double? radiusKm,
    Category? Function()? category,
    String? Function()? selectedSpotId,
    MapListTab? tab,
    int? focusSerial,
    int? fitSerial,
    bool? placing,
  }) => MapState(
    pin: pin == null ? this.pin : pin(),
    radiusKm: radiusKm ?? this.radiusKm,
    category: category == null ? this.category : category(),
    selectedSpotId: selectedSpotId == null ? this.selectedSpotId : selectedSpotId(),
    tab: tab ?? this.tab,
    focusSerial: focusSerial ?? this.focusSerial,
    fitSerial: fitSerial ?? this.fitSerial,
    placing: placing ?? this.placing,
  );
}

class MapStateNotifier extends Notifier<MapState> {
  @override
  MapState build() => const MapState();

  /// Pose ou déplace le repère : un seul à la fois (GEO-14). Ferme l'aperçu.
  void placePin(GeoPosition position) => state = state._copy(
    pin: () => position,
    selectedSpotId: () => null,
    placing: false,
    fitSerial: state.fitSerial + 1,
  );

  /// « Autour de moi » : retire le repère et recadre sur ma position.
  void aroundMe() => state = state._copy(
    pin: () => null,
    selectedSpotId: () => null,
    placing: false,
    fitSerial: state.fitSerial + 1,
  );

  /// Desktop : active ou annule le mode « Poser un signet ».
  void togglePlacing() => state = state._copy(placing: !state.placing);

  /// Bornes 100 m – 10 km (GEO-15).
  void setRadius(double km) => state = state._copy(radiusKm: clampRadiusKm(km));

  void setCategory(Category? category) =>
      state = state._copy(category: () => category, selectedSpotId: () => null);

  void select(String? spotId) => state = state._copy(selectedSpotId: () => spotId);

  /// Ouvre l'aperçu du spot et demande à la carte de se centrer dessus.
  /// Si le filtre de catégorie le cache, le filtre est retiré.
  void focusSpot(Spot spot) => state = state._copy(
    selectedSpotId: () => spot.id,
    category: state.category != null && state.category != spot.category ? () => null : null,
    focusSerial: state.focusSerial + 1,
  );

  void setTab(MapListTab tab) => state = state._copy(tab: tab);

  /// État de base, au retour sur l'onglet (comme `resetMap` de la maquette).
  void reset() => state = const MapState();
}

/// Crans du curseur de rayon (GEO-15) : 100 m à 1 km par 100 m, puis par 500 m.
const List<double> radiusSteps = [
  0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1, //
  1.5, 2, 2.5, 3, 3.5, 4, 4.5, 5, 5.5, 6, 6.5, 7, 7.5, 8, 8.5, 9, 9.5, 10,
];

/// Cran le plus proche d'un rayon (position du curseur).
int radiusStepIndex(double km) {
  var best = 0;
  for (var i = 1; i < radiusSteps.length; i++) {
    if ((radiusSteps[i] - km).abs() < (radiusSteps[best] - km).abs()) best = i;
  }
  return best;
}

final mapStateProvider = NotifierProvider<MapStateNotifier, MapState>(MapStateNotifier.new);

/// Centre de la recherche : le repère s'il existe, sinon ma position.
final mapCenterProvider = Provider<GeoPosition>((ref) {
  return ref.watch(mapStateProvider.select((s) => s.pin)) ?? ref.watch(currentPositionProvider);
});

/// Spots affichés sur la carte : actifs et du bon filtre de catégorie.
final mapSpotsProvider = Provider<AsyncValue<List<Spot>>>((ref) {
  final category = ref.watch(mapStateProvider.select((s) => s.category));
  return ref.watch(allSpotsProvider).whenData(
    (spots) => category == null ? spots : spots.where((s) => s.category == category).toList(),
  );
});

/// Spots dans le rayon, triés par distance (GEO-16, use case du domaine).
final mapNearbySpotsProvider = Provider<List<SpotDistance>>((ref) {
  final spots = ref.watch(mapSpotsProvider).value ?? const <Spot>[];
  final radius = ref.watch(mapStateProvider.select((s) => s.radiusKm));
  return spotsWithinRadius(spots, ref.watch(mapCenterProvider), radius);
});

/// Un post de la liste de la carte, avec la distance de son spot.
class PostDistance {
  const PostDistance(this.post, this.spot, this.distanceKm);
  final Post post;
  final Spot spot;
  final double distanceKm;
}

/// Posts visibles des spots du rayon : par distance, puis du plus récent (GEO-16).
final mapNearbyPostsProvider = Provider<List<PostDistance>>((ref) {
  final nearby = ref.watch(mapNearbySpotsProvider);
  final posts = ref.watch(postsFeedProvider).value ?? const <Post>[];
  final bySpot = <String, List<Post>>{};
  for (final p in posts) {
    bySpot.putIfAbsent(p.spotId, () => []).add(p);
  }
  // `postsFeedProvider` est déjà trié du plus récent au plus ancien.
  return [
    for (final s in nearby)
      for (final p in bySpot[s.spot.id] ?? const <Post>[]) PostDistance(p, s.spot, s.distanceKm),
  ];
});
