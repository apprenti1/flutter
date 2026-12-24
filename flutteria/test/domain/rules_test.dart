import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/domain/usecases/usecases.dart';

void main() {
  group('ratingAverage (décision 3, demi-supérieur)', () {
    test('vecteurs enchaînés NOTE-04 à NOTE-06', () {
      expect(ratingAverage(0, 0), 0);
      expect(ratingAverage(4, 1), 4.0);
      expect(ratingAverage(9, 2), 4.5);
      expect(ratingAverage(7, 2), 3.5);
      expect(ratingAverage(12, 3), 4.0);
      expect(ratingAverage(17, 4), 4.3); // 4,25 → 4,3 (comme data.js)
      expect(ratingAverage(13, 4), 3.3); // 3,25 → 3,3
    });
    test('vecteurs isolés', () {
      expect(ratingAverage(14, 3), 4.7);
      expect(ratingAverage(11, 3), 3.7);
      expect(ratingAverage(13, 3), 4.3);
      expect(ratingAverage(21, 5), 4.2);
      expect(ratingAverage(5, 4), 1.3);
      expect(ratingAverage(971, 216), 4.5);
    });
    test('répartition', () {
      const h = {5: 3, 4: 1};
      expect(histogramTotal(h), 4);
      expect(histogramShare(h, 5), 0.75);
      expect(histogramShare(const {}, 5), 0);
    });
  });

  group('hashtags et mentions (POST-13, POST-14)', () {
    test('hashtags', () {
      expect(extractHashtags('Golden #Hour à #paris #hour'), ['hour', 'paris']);
      expect(extractHashtags('#café #street-art #a_b'), ['café', 'street-art', 'a_b']);
      expect(extractHashtags('rien'), isEmpty);
      expect(extractHashtags('#a #b'), ['a', 'b']);
      expect(extractHashtags(List.generate(40, (i) => '#t$i').join(' ')), hasLength(30));
    });
    test('mentions', () {
      expect(extractMentions('Top @Lea.Explore et @elias. @elias'), ['lea.explore', 'elias']);
      expect(extractMentions('a @ab b'), isEmpty);
    });
  });

  group('validateurs', () {
    test('titre de spot 3 à 80 (SPOT-03)', () {
      expect(SpotValidators.title('ab')?.code, FieldErrorCode.tooShort);
      expect(SpotValidators.title('  ab  ')?.code, FieldErrorCode.tooShort);
      expect(SpotValidators.title('abc'), isNull);
      expect(SpotValidators.title('a' * 80), isNull);
      expect(SpotValidators.title('a' * 81), const FieldError(FieldErrorCode.tooLong, 80));
      expect(SpotValidators.title('')?.code, FieldErrorCode.required);
    });
    test('tags (SPOT-08, décision 7)', () {
      expect(SpotValidators.normalizeTags(['  Rooftop ', '', 'SUNSET', 'rooftop']), ['rooftop', 'sunset']);
      expect(SpotValidators.tags(List.generate(11, (i) => 't$i'))?.code, FieldErrorCode.tooManyTags);
      expect(SpotValidators.tags([...List.generate(10, (i) => 't$i'), '']), isNull);
      expect(SpotValidators.tags([...List.generate(10, (i) => 't$i'), 't0']), isNull);
      expect(SpotValidators.tags(['a' * 31])?.code, FieldErrorCode.tagTooLong);
    });
    test('description, adresse, position', () {
      expect(SpotValidators.description('a' * 2000), isNull);
      expect(SpotValidators.description('a' * 2001)?.code, FieldErrorCode.tooLong);
      expect(SpotValidators.address('a' * 201)?.code, FieldErrorCode.tooLong);
      expect(SpotValidators.location(const GeoPosition(90, 180)), isNull);
      expect(SpotValidators.location(const GeoPosition(90.0001, 0))?.code, FieldErrorCode.invalidLocation);
      expect(SpotValidators.location(null)?.code, FieldErrorCode.invalidLocation);
    });
    test('légende ≤ 2200 (POST-04) et commentaire 1 à 500', () {
      expect(TextValidators.caption(''), isNull);
      expect(TextValidators.caption('a' * 2200), isNull);
      expect(TextValidators.caption('a' * 2201)?.code, FieldErrorCode.tooLong);
      expect(TextValidators.comment('   ')?.code, FieldErrorCode.required);
      expect(TextValidators.comment('a' * 501)?.code, FieldErrorCode.tooLong);
      expect(TextValidators.comment(' ok '), isNull);
    });
    test('auth (AUTH-01 à AUTH-04)', () {
      for (final bad in ['alice', 'alice@example', 'a b@c.fr', 'a@@b.fr']) {
        expect(AuthValidators.email(bad)?.code, FieldErrorCode.invalidEmail, reason: bad);
      }
      expect(AuthValidators.email('   ')?.code, FieldErrorCode.required);
      expect(AuthValidators.email(' alice@example.com '), isNull);
      expect(AuthValidators.email('a@b.c'), isNull);
      expect(AuthValidators.password('12345')?.code, FieldErrorCode.passwordTooShort);
      expect(AuthValidators.password('      '), isNull);
      expect(AuthValidators.confirmPassword('Abc', 'abc')?.code, FieldErrorCode.passwordsDoNotMatch);
      expect(AuthValidators.displayName('a' * 50), isNull);
      expect(AuthValidators.displayName('a' * 51)?.code, FieldErrorCode.tooLong);
    });
    test('pseudo (PROF-14)', () {
      expect(ProfileValidators.normalizeHandle(' Lea.Explore '), 'lea.explore');
      expect(ProfileValidators.handle('Lea.Explore'), isNull);
      expect(ProfileValidators.handle('ab')?.code, FieldErrorCode.invalidHandle);
    });
  });

  group('médias (MEDIA_RULES)', () {
    test('10 médias au plus', () {
      expect(checkCanAddMedia(9), isNull);
      expect(checkCanAddMedia(10), MediaError.tooManyItems);
      expect(checkMediaCount(0), MediaError.empty);
      expect(checkMediaCount(11), MediaError.tooManyItems);
    });
    test('vidéo ≤ 60 s', () {
      expect(checkVideoDuration(const Duration(seconds: 60)), isNull);
      expect(checkVideoDuration(const Duration(milliseconds: 60040)), MediaError.videoTooLong);
    });
    test('tailles', () {
      expect(checkFileSize(isVideo: false, bytes: 5242880), isNull);
      expect(checkFileSize(isVideo: false, bytes: 5242881), MediaError.fileTooLarge);
      expect(checkFileSize(isVideo: true, bytes: 52428800), isNull);
      expect(checkFileSize(isVideo: true, bytes: 52428801), MediaError.fileTooLarge);
    });
  });

  group('droits (ROLE-02, ROLE-03)', () {
    const me = AppUser(uid: 'me', displayName: 'Elias', role: UserRole.admin);
    const lea = AppUser(uid: 'lea', displayName: 'Léa', role: UserRole.moderator);
    const tom = AppUser(uid: 'tom', displayName: 'Tom');
    const sarah = AppUser(uid: 'sarah', displayName: 'Sarah');
    const s2 = Spot(id: 's2', title: 'Café Loustic', category: Category.cafe, location: GeoPosition(0, 0), authorId: 'sarah');

    test('canEditSpot', () {
      expect(canEditSpot(me, s2), isTrue);
      expect(canEditSpot(lea, s2), isTrue);
      expect(canEditSpot(sarah, s2), isTrue);
      expect(canEditSpot(tom, s2), isFalse);
      expect(canEditSpot(null, s2), isFalse);
      expect(canEditSpot(sarah.copyWith(status: UserStatus.suspended), s2), isFalse);
    });
    test('isModerator', () {
      expect(isModerator(me), isTrue);
      expect(isModerator(lea), isTrue);
      expect(isModerator(tom), isFalse);
      expect(isModerator(null), isFalse);
    });
    test('canDeleteComment (COM-11)', () {
      expect(canDeleteComment(tom, commentAuthorId: 'tom', postAuthorId: 'x'), isTrue);
      expect(canDeleteComment(sarah, commentAuthorId: 'tom', postAuthorId: 'sarah'), isTrue);
      expect(canDeleteComment(sarah, commentAuthorId: 'tom', postAuthorId: 'x'), isFalse);
    });
  });

  group('messagerie (MSG-07, MSG-08)', () {
    DateTime t(String s) => DateTime.parse(s);
    test('non lu et Vu', () {
      final m1 = Conversation(
        id: 'm1',
        participants: const ['me', 'lea'],
        lastReadAt: {'me': t('2026-12-10T09:00:00Z'), 'lea': t('2026-12-10T09:10:00Z')},
        lastMessage: LastMessage(preview: '…', from: 'lea', createdAt: t('2026-12-10T09:10:00Z')),
      );
      expect(m1.isUnreadFor('me'), isTrue);
      expect(m1.isUnreadFor('lea'), isFalse);
      expect(m1.isSeenBy('lea', t('2026-12-10T09:00:00Z')), isTrue);
      expect(m1.isSeenBy('lea', t('2026-12-10T09:10:00Z')), isTrue); // borne incluse
      expect(m1.isSeenBy('lea', t('2026-12-10T09:11:00Z')), isFalse);
      expect(m1.otherParticipant('me'), 'lea');
    });
    test('jamais lu', () {
      const c = Conversation(
        id: 'm3',
        participants: ['me', 'sarah', 'tom'],
        lastMessage: LastMessage(preview: '…', from: 'sarah'),
      );
      expect(c.isUnreadFor('me'), isTrue);
    });
  });

  group('groupes de notifications (NOTIF-08)', () {
    // « maintenant » = jeudi 10/12/2026 12:00 (heure locale).
    final now = DateTime(2026, 12, 10, 12);
    test('aujourd\'hui, cette semaine, plus tôt', () {
      expect(notificationGroup(DateTime(2026, 12, 10, 8), now), NotificationGroup.today);
      expect(notificationGroup(DateTime(2026, 12, 9, 18), now), NotificationGroup.thisWeek);
      expect(notificationGroup(DateTime(2026, 12, 7, 10), now), NotificationGroup.thisWeek);
      expect(notificationGroup(DateTime(2026, 12, 6, 10), now), NotificationGroup.earlier);
    });
  });

  group('recherche (SEARCH-02)', () {
    test('normalisation', () {
      expect(normalizeForSearch('  Café '), 'cafe');
      expect(anyWordStartsWith('Café Loustic', 'cafe'), isTrue);
      expect(anyWordStartsWith('Ten Belles', 'ten'), isTrue);
      expect(anyWordStartsWith('Ten Belles', 'bel'), isTrue);
      expect(anyWordStartsWith('Ten Belles', 'elles'), isFalse);
    });
  });

  group('entités', () {
    test('égalité par valeur et copyWith', () {
      const a = Media(type: MediaType.image, url: 'u');
      const b = Media(type: MediaType.image, url: 'u');
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a.copyWith(url: 'v'), isNot(a));
      expect(Category.fromWire('street_art'), Category.streetArt);
      expect(Category.fromWire('bar'), Category.other);
      expect(NotificationType.fromWire('edit_approved'), NotificationType.editApproved);
    });
    test('post vidéo et vignette', () {
      const post = Post(id: 'p', spotId: 's', authorId: 'a', media: [
        Media(type: MediaType.video, url: 'v.mp4', posterUrl: 'poster.jpg'),
      ]);
      expect(post.hasVideo, isTrue);
      expect(post.thumbnailUrl, 'poster.jpg');
    });
    test('SpotDraft aller-retour JSON', () {
      const draft = SpotDraft(
        id: 'id', title: 'T', category: Category.park, location: GeoPosition(1, 2), tags: ['a'],
      );
      expect(SpotDraft.fromJson(draft.toJson()), draft);
    });
  });
}
