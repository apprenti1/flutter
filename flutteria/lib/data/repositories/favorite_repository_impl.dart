import '../../domain/entities/entities.dart';
import '../../domain/repositories/favorite_repository.dart';
import '../datasources/collections.dart';

/// TODO(zone B · Spots & carte) : implémenter (écriture directe de
/// `users/{uid}/favorites/{spotId}` = `{spotId, createdAt}`, FAV-03/FAV-09).
class FavoriteRepositoryImpl implements FavoriteRepository {
  FavoriteRepositoryImpl(this.col);

  final Collections col;

  @override
  Stream<List<Favorite>> watchFavorites(String uid) =>
      throw UnimplementedError('Zone B : FavoriteRepository.watchFavorites');

  @override
  Stream<bool> watchIsFavorite(String uid, String spotId) =>
      throw UnimplementedError('Zone B : FavoriteRepository.watchIsFavorite');

  @override
  Future<bool> toggle(String uid, String spotId) =>
      throw UnimplementedError('Zone B : FavoriteRepository.toggle');
}
