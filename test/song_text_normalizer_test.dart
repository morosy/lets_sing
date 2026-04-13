import 'package:flutter_test/flutter_test.dart';
import 'package:lets_sing/core/utils/song_text_normalizer.dart';

void main() {
  test('comparison normalizer absorbs width and spaces', () {
    expect(SongTextNormalizer.normalizeForComparison(' ＡＢＣ　１２３ '), 'abc123');
  });

  test('edit distance detects small title gap', () {
    final int distance = SongTextNormalizer.editDistance(
      SongTextNormalizer.normalizeForComparison('シルエット'),
      SongTextNormalizer.normalizeForComparison('シルエツト'),
    );

    expect(distance, lessThanOrEqualTo(2));
  });
}
