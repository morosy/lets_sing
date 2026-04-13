class SongTextNormalizer {
  const SongTextNormalizer._();

  static String normalizeForDisplaySearch(String value) {
    return _normalizeWidth(value).trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  static String normalizeForComparison(String value) {
    final String normalized = normalizeForDisplaySearch(value).toLowerCase();
    return normalized.replaceAll(
      RegExp(r'''[\s\-\u30fc_・･!！?？.,，、。/／\\()（）\[\]「」『』"'`]+'''),
      '',
    );
  }

  static int editDistance(String left, String right) {
    if (left == right) {
      return 0;
    }
    if (left.isEmpty) {
      return right.length;
    }
    if (right.isEmpty) {
      return left.length;
    }

    final List<int> previous = List<int>.generate(
      right.length + 1,
      (int index) => index,
    );

    for (int leftIndex = 0; leftIndex < left.length; leftIndex += 1) {
      int current = leftIndex + 1;
      int diagonal = leftIndex;
      for (int rightIndex = 0; rightIndex < right.length; rightIndex += 1) {
        final int nextDiagonal = previous[rightIndex + 1];
        final int cost = left[leftIndex] == right[rightIndex] ? 0 : 1;
        previous[rightIndex + 1] = _min3(
          previous[rightIndex + 1] + 1,
          current + 1,
          diagonal + cost,
        );
        current = previous[rightIndex + 1];
        diagonal = nextDiagonal;
      }
    }

    return previous.last;
  }

  static String _normalizeWidth(String value) {
    final StringBuffer buffer = StringBuffer();
    for (final int rune in value.runes) {
      if (rune == 0x3000) {
        buffer.write(' ');
        continue;
      }
      if (rune >= 0xFF01 && rune <= 0xFF5E) {
        buffer.writeCharCode(rune - 0xFEE0);
        continue;
      }
      buffer.writeCharCode(rune);
    }
    return buffer.toString();
  }

  static int _min3(int a, int b, int c) {
    final int first = a < b ? a : b;
    return first < c ? first : c;
  }
}
