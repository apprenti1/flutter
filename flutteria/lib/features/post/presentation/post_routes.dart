// Contrat de la zone A · Fil & posts : ce fichier exporte [PostDetailScreen].
//
// Il exporte aussi ce que les autres zones peuvent réutiliser :
// - `postHeroTag(postId)` : tag Hero des vignettes de post → page Post ;
// - `openShareSheet(context, postId: / spotId:)` : feuille Partager ;
// - `openReportSheet(context, type:, targetId:, postId:)` : feuille Signaler ;
// - `openCommentsSheet(context, postId)`, `openPostMenu(context, postId)`.
export 'screens/post_detail_screen.dart' show PostDetailScreen;
export 'widgets/comments_sheet.dart' show openCommentsSheet;
export 'widgets/guarded_action.dart' show postHeroTag;
export 'widgets/post_menu_sheet.dart' show openPostMenu;
export 'widgets/report_sheet.dart' show openReportSheet;
export 'widgets/share_sheet.dart' show openShareSheet;
