class SingResultFormValidator {
  const SingResultFormValidator._();

  static String? validateTitle(String value) {
    if (value.trim().isEmpty) {
      return '曲名は必須です';
    }
    return null;
  }

  static String? validateScore(String value) {
    if (value.trim().isEmpty) {
      return '得点は必須です';
    }
    final double? parsed = double.tryParse(value);
    if (parsed == null) {
      return '得点は数値で入力してください';
    }
    return null;
  }
}
