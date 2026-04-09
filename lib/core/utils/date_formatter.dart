class DateFormatter {
  const DateFormatter._();

  static String yyyyMmDd(DateTime value) {
    final String year = value.year.toString().padLeft(4, '0');
    final String month = value.month.toString().padLeft(2, '0');
    final String day = value.day.toString().padLeft(2, '0');
    return '$year/$month/$day';
  }
}
