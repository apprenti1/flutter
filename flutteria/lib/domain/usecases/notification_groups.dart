/// Groupes de la liste des notifications (NOTIF-08).
enum NotificationGroup { today, thisWeek, earlier }

/// Aujourd'hui = même jour calendaire local ; Cette semaine = depuis lundi 00:00
/// (hors aujourd'hui) ; sinon Plus tôt. [now] est injectable pour les tests.
NotificationGroup notificationGroup(DateTime createdAt, DateTime now) {
  final local = createdAt.toLocal();
  final today = DateTime(now.year, now.month, now.day);
  if (!local.isBefore(today)) return NotificationGroup.today;
  final monday = today.subtract(Duration(days: today.weekday - DateTime.monday));
  if (!local.isBefore(monday)) return NotificationGroup.thisWeek;
  return NotificationGroup.earlier;
}
