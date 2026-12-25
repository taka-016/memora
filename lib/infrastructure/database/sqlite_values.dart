class SqliteValues {
  static int? dateKey(DateTime? value) =>
      value == null ? null : value.year * 10000 + value.month * 100 + value.day;

  static DateTime? calendarDate(Object? value) {
    if (value == null) return null;
    final key = value as int;
    return DateTime(key ~/ 10000, key ~/ 100 % 100, key % 100);
  }

  static DateTime? date(Object? value) =>
      value == null ? null : DateTime.fromMicrosecondsSinceEpoch(value as int);
}
