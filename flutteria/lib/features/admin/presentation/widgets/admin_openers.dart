// Ouvre les tiroirs et modales du back-office depuis n'importe quel écran
// (recherche globale, journal, signalements, tables).
import 'package:material_ui/material_ui.dart';

import 'common/admin_feedback.dart';
import 'posts/post_preview_dialog.dart';
import 'spots/merge_dialog.dart';
import 'spots/spot_editor_drawer.dart';
import 'users/user_drawer.dart';

/// Fiche d'édition d'un spot (tiroir à droite).
Future<void> openSpotEditor(BuildContext context, String spotId) =>
    showAdminDrawer(context, builder: (_) => SpotEditorDrawer(spotId: spotId));

/// Fiche d'un utilisateur (tiroir à droite).
Future<void> openUserDrawer(BuildContext context, String uid) =>
    showAdminDrawer(context, builder: (_) => UserDrawer(uid: uid));

/// Aperçu d'un post : médias, légende, commentaires, actions de modération.
Future<void> openPostPreview(BuildContext context, String postId) =>
    showDialog(context: context, builder: (_) => PostPreviewDialog(postId: postId));

/// Fusion de [sourceId] dans un autre spot ([targetId] présélectionné ou non).
Future<void> openMergeDialog(BuildContext context, String sourceId, {String? targetId}) =>
    showDialog(context: context, builder: (_) => MergeDialog(sourceId: sourceId, targetId: targetId));
