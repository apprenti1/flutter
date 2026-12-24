import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/navigation.dart';
import '../../../../core/router/routes.dart';

/// Paramètre de la page Post : `?focus=comments` fait défiler jusqu'aux
/// commentaires et donne le focus au champ (bouton 💬 du fil).
const focusCommentsQuery = 'comments';

/// Ouvre la page Post sur ses commentaires, empilée sur l'onglet courant.
void openPostComments(BuildContext context, String postId) =>
    context.push('${context.currentTab.prefix}/${Routes.postSegment}/$postId?focus=$focusCommentsQuery');
