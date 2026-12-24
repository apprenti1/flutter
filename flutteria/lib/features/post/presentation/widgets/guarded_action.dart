import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/error_view.dart';

/// Lance une action asynchrone et affiche l'erreur traduite si elle échoue
/// (les repositories lèvent des `Failure`, voir `failure_message.dart`).
Future<T?> guarded<T>(BuildContext context, Future<T> Function() action) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  try {
    return await action();
  } catch (error) {
    if (context.mounted) {
      showErrorSnackBar(context, error);
    } else {
      messenger?.hideCurrentSnackBar();
    }
    return null;
  }
}

/// Tag Hero du premier média d'un post (FEED-06), partagé avec les grilles
/// des autres zones : `Hero(tag: postHeroTag(post.id), ...)`.
String postHeroTag(String postId) => 'post-media-$postId';
