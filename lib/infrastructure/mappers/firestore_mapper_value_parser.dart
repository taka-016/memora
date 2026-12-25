import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreMapperValueParser {
  const FirestoreMapperValueParser._();

  static int asInt(dynamic value, {int defaultValue = 0}) {
    if (value is num) {
      return value.toInt();
    }
    return defaultValue;
  }

  static int? asNullableInt(dynamic value) {
    if (value is num) {
      return value.toInt();
    }
    return null;
  }

  static double asDouble(dynamic value, {double defaultValue = 0.0}) {
    if (value is num) {
      return value.toDouble();
    }
    return defaultValue;
  }

  static String? dateString(DateTime? value) =>
      value?.toIso8601String().split('T').first;

  static DateTime? asDate(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  static DateTime? asDateTime(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    return null;
  }
}
