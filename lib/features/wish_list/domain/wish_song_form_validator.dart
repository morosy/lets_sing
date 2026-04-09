class WishSongFormValidator {
  const WishSongFormValidator._();

  static String? validateTitle(String value) {
    if (value.trim().isEmpty) {
      return '曲名は必須です';
    }
    return null;
  }
}
