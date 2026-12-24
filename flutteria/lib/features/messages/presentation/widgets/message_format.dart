import 'package:intl/intl.dart';

import '../../../../core/utils/time_ago.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/message_rules.dart';

/// Textes calculés de la messagerie (aperçu, heures), partagés par les widgets.

/// Aperçu du dernier message dans la liste (MSG-06) :
/// « Vous : … », « Sarah : … » (groupe), « a partagé un spot ».
String conversationPreview(
  AppLocalizations l10n,
  Conversation c,
  Map<String, AppUser> users,
  String uid,
) {
  final last = c.lastMessage;
  if (last == null) {
    return isGroupConversation(c) ? l10n.messagesNewGroup : l10n.messagesStartConversation;
  }
  final who = last.from == uid
      ? l10n.messagesYouPrefix
      : isGroupConversation(c)
      ? l10n.messagesSenderPrefix(firstName(users[last.from]?.displayName ?? ''))
      : '';
  // L'API écrit « Spot partagé » / « Post partagé » (MSG-05) : on traduit.
  final body = switch (last.preview) {
    'Spot partagé' => l10n.messagesSharedSpot,
    'Post partagé' => l10n.messagesSharedPost,
    final text => text,
  };
  return '$who$body';
}

/// Heure courte de la liste : « 11:00 » aujourd'hui, sinon « 9 j » (maquette `shortTime`).
String shortTime(AppLocalizations l10n, DateTime? date, {DateTime? now}) {
  if (date == null) return '';
  final today = now ?? DateTime.now();
  final local = date.toLocal();
  if (local.year == today.year && local.month == today.month && local.day == today.day) {
    return clock(local);
  }
  // « il y a 9 j » → « 9 j » ; « 9 d ago » → « 9 d ».
  return timeAgo(l10n, date, now: today)
      .replaceFirst(RegExp(r'^il y a '), '')
      .replaceFirst(RegExp(r' ago$'), '');
}

/// « 13:03 ».
String clock(DateTime date) => DateFormat.Hm().format(date.toLocal());

/// « 10 décembre 2026 · 09:50 » (séparateur de date dans la conversation).
String dateSeparator(AppLocalizations l10n, DateTime date) =>
    '${DateFormat.yMMMMd(l10n.localeName).format(date.toLocal())} · ${clock(date)}';
