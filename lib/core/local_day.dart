class LocalDay {
  LocalDay(DateTime date)
    : start = DateTime(date.year, date.month, date.day),
      end = DateTime(date.year, date.month, date.day + 1);

  final DateTime start;
  final DateTime end;

  DateTime get utcStart => start.toUtc();
  DateTime get utcEnd => end.toUtc();

  bool contains(DateTime instant) =>
      !instant.isBefore(utcStart) && instant.isBefore(utcEnd);
}
