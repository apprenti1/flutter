import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../domain/usecases/usecases.dart';
import '../../feed/presentation/providers/feed_providers.dart' show feedCategoryProvider;
import 'providers/create_providers.dart';

/// Actions de l'assistant appelées par plusieurs widgets (en-tête, boutons) :
/// elles enchaînent le Notifier, la navigation et les messages.

/// Clé du `RepaintBoundary` qui entoure la photo + le dessin à l'étape 2.
final annotationBoundaryKeyProvider = Provider.autoDispose<GlobalKey>((ref) => GlobalKey());

/// Exporte la photo active avec son dessin en PNG (RepaintBoundary.toImage)
/// et la range dans le Notifier : c'est elle qui sera envoyée.
Future<void> exportAnnotation(WidgetRef ref) async {
  final notifier = ref.read(createPostProvider.notifier);
  final media = ref.read(createPostProvider).activeMedia;
  if (media == null || media.isVideo) return;
  if (media.strokes.isEmpty) return notifier.setAnnotated(media.id, null);
  final context = ref.read(annotationBoundaryKeyProvider).currentContext;
  final boundary = context?.findRenderObject();
  if (boundary is! RenderRepaintBoundary || boundary.size.width == 0) return;
  // Résolution proche de la photo d'origine, 1440 px au plus sur le grand côté.
  final originalLong = math.max(media.width ?? 1080, media.height ?? 1080);
  var ratio = math.max(1.0, math.min(1440, originalLong) / boundary.size.longestSide);
  Uint8List? png;
  // Un PNG doit rester sous 5 Mo (MEDIA-02) : on réduit si besoin.
  for (var i = 0; i < 3; i++) {
    final image = await boundary.toImage(pixelRatio: ratio);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    png = data?.buffer.asUint8List();
    if (png == null || png.length <= MediaRules.maxImageBytes) break;
    ratio *= 0.7;
  }
  if (png != null) notifier.setAnnotated(media.id, png);
}

/// Bouton « Suivant ».
Future<void> goNext(WidgetRef ref) async {
  if (ref.read(createPostProvider).step == 2) await exportAnnotation(ref);
  ref.read(createPostProvider.notifier).next();
}

/// Changer de photo à l'étape 2 : on exporte d'abord celle qu'on quitte.
Future<void> selectMediaToAnnotate(WidgetRef ref, int index) async {
  await exportAnnotation(ref);
  ref.read(createPostProvider.notifier).selectMedia(index);
}

/// Croix (étape 1) ou flèche retour : confirmation si quelque chose est saisi.
Future<void> closeOrBack(BuildContext context, WidgetRef ref) async {
  final state = ref.read(createPostProvider);
  if (state.step > 1) {
    if (state.step == 2) await exportAnnotation(ref);
    ref.read(createPostProvider.notifier).back();
    return;
  }
  if (state.isDirty) {
    final l10n = context.l10n;
    final ok = await showConfirmDialog(
      context,
      title: l10n.createDiscardTitle,
      body: l10n.createDiscardBody,
      confirmLabel: l10n.createDiscard,
      destructive: true,
    );
    if (!ok || !context.mounted) return;
  }
  _leave(context);
}

void _leave(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(Routes.home);
  }
}

/// Bouton « Publier » : publie puis revient au fil avec un message.
Future<void> publish(BuildContext context, WidgetRef ref) async {
  final outcome = await ref.read(createPostProvider.notifier).publish();
  if (outcome == null || !context.mounted) return;
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.of(context);
  // Retour au fil sur « Tout » pour que le nouveau post soit visible en tête.
  ref.invalidate(feedCategoryProvider);
  switch (outcome) {
    case PublishedOnline(:final spotId, :final spotTitle):
      context.go(Routes.home);
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.createPublished(spotTitle)),
          action: SnackBarAction(label: l10n.createSeeSpot, onPressed: () => router.push(Routes.spot(spotId))),
        ),
      );
    case PublishedOffline():
      context.go(Routes.home);
      messenger.showSnackBar(SnackBar(content: Text(l10n.createPublishedOffline)));
    case PublishRejected(:final error):
      messenger.showSnackBar(SnackBar(content: Text(l10n.createPublishFailed(failureMessageOrText(l10n, error)))));
  }
}

/// Message d'une erreur : `Failure` traduite, ou texte gardé par la file
/// d'envoi (`ValidationFailure(Vidéo trop longue)` → `Vidéo trop longue`).
String failureMessageOrText(AppLocalizations l10n, Object error) {
  if (error is! String) return failureMessage(l10n, error);
  final match = RegExp(r'^\w+\((.*)\)$').firstMatch(error);
  final inner = match?.group(1);
  return (inner == null || inner.isEmpty || inner == 'null') ? l10n.errorUnknown : inner;
}
