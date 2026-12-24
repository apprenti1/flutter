import 'package:collection/collection.dart';

/// Égalité par valeur, sans génération de code.
///
/// Une entité liste ses champs dans [props] ; deux objets sont égaux si leurs
/// props sont égales (listes et maps comparées en profondeur).
mixin ValueEquality {
  List<Object?> get props;

  static const _deep = DeepCollectionEquality();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other.runtimeType == runtimeType &&
          other is ValueEquality &&
          _deep.equals(props, other.props);

  @override
  int get hashCode => Object.hash(runtimeType, _deep.hash(props));
}
