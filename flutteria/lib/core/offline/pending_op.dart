import 'dart:convert';

import 'package:flutter/foundation.dart';

/// État d'une opération en file : `pending` (sera retentée) ou `failed`
/// (refusée par le serveur, plus de nouvel essai : OFF-09, OFF-19).
enum PendingOpStatus { pending, failed }

/// Une écriture vers l'API mise en file d'attente (création de post hors ligne…).
@immutable
class PendingOp {
  const PendingOp({
    required this.id,
    required this.type,
    required this.payload,
    required this.createdAt,
    this.attempts = 0,
    this.lastError,
    this.status = PendingOpStatus.pending,
  });

  /// Identifiant de l'opération (souvent l'UUID du post : idempotence, OFF-04).
  final String id;

  /// Type, qui choisit le handler (`create_post`…).
  final String type;

  /// Données JSON de l'opération.
  final Map<String, dynamic> payload;
  final DateTime createdAt;
  final int attempts;
  final String? lastError;
  final PendingOpStatus status;

  bool get isFailed => status == PendingOpStatus.failed;

  String get payloadJson => jsonEncode(payload);

  PendingOp copyWith({
    Map<String, dynamic>? payload,
    int? attempts,
    String? lastError,
    PendingOpStatus? status,
  }) => PendingOp(
    id: id,
    type: type,
    payload: payload ?? this.payload,
    createdAt: createdAt,
    attempts: attempts ?? this.attempts,
    lastError: lastError ?? this.lastError,
    status: status ?? this.status,
  );
}
