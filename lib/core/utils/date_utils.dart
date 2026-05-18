import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

DateTime parseFirestoreDate(dynamic value) {
  if (value is Timestamp) {
    return value.toDate();
  }
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    return DateTime.tryParse(value) ?? DateTime.now();
  }
  return DateTime.now();
}

Timestamp toTimestamp(DateTime value) => Timestamp.fromDate(value);

String formatDateTime(DateTime value) {
  return DateFormat('d MMM • HH:mm').format(value);
}

String formatDateOnly(DateTime value) {
  return DateFormat('d MMM yyyy').format(value);
}
