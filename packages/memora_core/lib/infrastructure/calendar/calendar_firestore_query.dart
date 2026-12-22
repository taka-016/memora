import '../../application/models/calendar_display_period.dart';

enum CalendarFirestoreQuery {
  single('calendar_events', 'startDateTime', 'endDateTime'),
  recurring('calendar_events', 'startDateTime', 'recurrenceEndDateTime'),
  trips('trip_entries', 'startDate', 'endDate'),
  itinerary('itinerary_items', 'startDateTime', 'endDateTime');

  const CalendarFirestoreQuery(this.collection, this.startField, this.endField);

  final String collection;
  final String startField;
  final String endField;

  DateTime lowerBound(CalendarDisplayPeriod period) {
    final from = collection == 'calendar_events'
        ? period.queryFrom
        : period.from;
    final minimum = DateTime.utc(1);
    return from.isBefore(minimum) ? minimum : from;
  }

  DateTime? upperBound(CalendarDisplayPeriod period) {
    final to = collection == 'calendar_events' ? period.queryTo : period.to;
    return to.isBefore(DateTime.utc(10000)) ? to : null;
  }
}
