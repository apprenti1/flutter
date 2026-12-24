import 'package:cloud_firestore/cloud_firestore.dart';

/// Lecture tolérante des champs Firestore : un document incomplet (vieux
/// format, émulateur) ne doit jamais faire planter l'affichage.

typedef Json = Map<String, dynamic>;

/// `Timestamp` Firestore, chaîne ISO (données de démo) ou `null`.
DateTime? readDate(Object? value) => switch (value) {
  Timestamp t => t.toDate(),
  DateTime d => d,
  String s => DateTime.tryParse(s),
  _ => null,
};

int readInt(Object? value, [int fallback = 0]) =>
    value is num ? value.toInt() : fallback;

double readDouble(Object? value, [double fallback = 0]) =>
    value is num ? value.toDouble() : fallback;

String readString(Object? value, [String fallback = '']) =>
    value is String ? value : fallback;

List<String> readStringList(Object? value) =>
    value is List ? value.whereType<String>().toList() : const [];

Json readMap(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};
