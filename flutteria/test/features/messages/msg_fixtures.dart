import 'package:flutteria/domain/entities/entities.dart';

/// Conversations et messages de `maquettes/assets/data.js:122-143`
/// (vecteurs de docs/README.md §5.4.5, MSG-07 et MSG-08).

DateTime utc(String iso) => DateTime.parse(iso);

Message msg(String id, String from, String at, {String? text, String? spotId, String? postId}) =>
    Message(id: id, from: from, text: text, spotId: spotId, postId: postId, createdAt: utc(at));

final m1Messages = [
  msg('x1', 'lea', '2026-12-10T08:50:00Z', text: 'Tu as vu le nouveau rooftop ?'),
  msg('x2', 'lea', '2026-12-10T08:51:00Z', postId: 'p1'),
  msg('x3', 'me', '2026-12-10T09:00:00Z', text: 'Trop beau ! On y va samedi ?'),
  msg('x4', 'lea', '2026-12-10T09:10:00Z', text: 'Carrément, 18h là-bas 🌅'),
];
final m2Messages = [
  msg('x5', 'me', '2026-12-09T19:55:00Z', spotId: 's3'),
  msg('x6', 'yanis', '2026-12-09T20:10:00Z', text: "Je connais, j'y étais hier pour filmer 🎥"),
  msg('x7', 'yanis', '2026-12-10T08:00:00Z', text: 'Je poste la vidéo demain'),
];
final m3Messages = [
  msg('x8', 'sarah', '2026-12-08T11:00:00Z', text: 'Dimanche brunch au Train Bleu ?'),
  msg('x9', 'tom', '2026-12-08T11:30:00Z', text: 'Partant !'),
  msg('x10', 'sarah', '2026-12-08T11:31:00Z', spotId: 's5'),
  msg('x11', 'sarah', '2026-12-10T10:00:00Z', text: "J'ai réservé pour 4 à 11h30"),
];
final m4Messages = [
  msg('x12', 'nina', '2026-12-01T11:00:00Z', text: 'Merci pour le conseil du Luxembourg !'),
  msg('x13', 'me', '2026-12-01T12:00:00Z', text: 'Avec plaisir 😊'),
];

LastMessage lastOf(List<Message> list, String preview) =>
    LastMessage(preview: preview, from: list.last.from, createdAt: list.last.createdAt);

final m1 = Conversation(
  id: 'm1',
  participants: const ['me', 'lea'],
  lastReadAt: {'me': utc('2026-12-10T09:00:00Z'), 'lea': utc('2026-12-10T09:10:00Z')},
  lastMessage: lastOf(m1Messages, 'Carrément, 18h là-bas 🌅'),
);
final m2 = Conversation(
  id: 'm2',
  participants: const ['me', 'yanis'],
  lastReadAt: {'me': utc('2026-12-09T20:00:00Z'), 'yanis': utc('2026-12-10T08:00:00Z')},
  lastMessage: lastOf(m2Messages, 'Je poste la vidéo demain'),
);
final m3 = Conversation(
  id: 'm3',
  participants: const ['me', 'sarah', 'tom'],
  isGroup: true,
  name: 'Brunch du dimanche 🥐',
  lastReadAt: {'me': utc('2026-12-08T12:00:00Z')},
  lastMessage: lastOf(m3Messages, "J'ai réservé pour 4 à 11h30"),
);
final m4 = Conversation(
  id: 'm4',
  participants: const ['me', 'nina'],
  lastReadAt: {'me': utc('2026-12-01T12:00:00Z'), 'nina': utc('2026-12-01T12:00:00Z')},
  lastMessage: lastOf(m4Messages, 'Avec plaisir 😊'),
);

const users = {
  'me': AppUser(uid: 'me', displayName: 'Elias', handle: 'elias'),
  'lea': AppUser(uid: 'lea', displayName: 'Léa Martin', handle: 'lea.explore'),
  'yanis': AppUser(uid: 'yanis', displayName: 'Yanis B.', handle: 'yanis.spots'),
  'sarah': AppUser(uid: 'sarah', displayName: 'Sarah K.', handle: 'sarahk'),
  'tom': AppUser(uid: 'tom', displayName: 'Tom Leroy', handle: 'tom.leroy'),
  'nina': AppUser(uid: 'nina', displayName: 'Nina', handle: 'nina.nomad'),
};
