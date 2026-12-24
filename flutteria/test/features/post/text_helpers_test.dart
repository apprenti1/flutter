import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/features/post/presentation/widgets/caption_text.dart';
import 'package:flutteria/features/post/presentation/widgets/report_sheet.dart';
import 'package:flutteria/features/post/presentation/widgets/share_sheet.dart';

void main() {
  test('splitCaption : #tags et @mentions séparés du texte', () {
    final parts = splitCaption('Golden #Hour avec @lea.explore !');
    expect(parts.map((p) => p.text).toList(), ['Golden ', '#Hour', ' avec ', '@lea.explore', ' !']);
    expect(parts.where((p) => p.token).map((p) => p.text), ['#Hour', '@lea.explore']);
    expect(splitCaption(''), isEmpty);
  });

  test('shareText : légende tronquée à 80 caractères + lien (SHARE-07)', () {
    const url = 'https://hainu.fr/spotshare/post/p1';
    expect(shareText('Belleville', url), 'Belleville — $url');
    final long = 'a' * 100;
    expect(shareText(long, url), '${'a' * 80}… — $url');
    expect(shareText('  ', url), url);
  });

  test('motifs de signalement : « Doublon » seulement pour un spot', () {
    expect(reasonsFor(ReportTargetType.post), isNot(contains(ReportReason.duplicate)));
    expect(reasonsFor(ReportTargetType.spot), contains(ReportReason.duplicate));
    expect(reasonsFor(ReportTargetType.comment).length, 4);
  });
}
