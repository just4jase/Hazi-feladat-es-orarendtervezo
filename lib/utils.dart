import 'package:flutter/material.dart';

import 'models/subject.dart';

const weekdayNames = [
  'Hétfő',
  'Kedd',
  'Szerda',
  'Csütörtök',
  'Péntek',
  'Szombat',
  'Vasárnap',
];

const subjectColors = <Color>[
  Colors.indigo,
  Colors.teal,
  Colors.deepOrange,
  Colors.purple,
  Colors.green,
  Colors.pink,
  Colors.blueGrey,
  Colors.amber,
];

Color subjectColor(Subject? s) =>
    s == null ? Colors.grey : subjectColors[s.colorIndex % subjectColors.length];

String _two(int n) => n.toString().padLeft(2, '0');

String fmtDateTime(DateTime d) =>
    '${d.year}. ${_two(d.month)}. ${_two(d.day)}. ${_two(d.hour)}:${_two(d.minute)}';

String fmtMinutes(int m) => '${_two(m ~/ 60)}:${_two(m % 60)}';

/// Hátralévő idő röviden: "3 nap", "5 óra", "12 perc" vagy "lejárt".
String fmtRemaining(DateTime target, DateTime now) {
  final diff = target.difference(now);
  if (diff.isNegative) return 'lejárt';
  if (diff.inDays > 0) return '${diff.inDays} nap';
  if (diff.inHours > 0) return '${diff.inHours} óra';
  return '${diff.inMinutes} perc';
}

String fmtReminder(int minutes) {
  if (minutes % 10080 == 0) return '${minutes ~/ 10080} hét';
  if (minutes % 1440 == 0) return '${minutes ~/ 1440} nap';
  if (minutes % 60 == 0) return '${minutes ~/ 60} óra';
  return '$minutes perc';
}

/// Dátum- majd időválasztó egymás után. Megszakításkor null.
Future<DateTime?> pickDateTime(BuildContext context, DateTime? initial) async {
  final now = DateTime.now();
  final date = await showDatePicker(
    context: context,
    initialDate: initial ?? now,
    firstDate: DateTime(now.year - 1),
    lastDate: DateTime(now.year + 3),
  );
  if (date == null || !context.mounted) return null;
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(initial ?? now),
  );
  if (time == null) return null;
  return DateTime(date.year, date.month, date.day, time.hour, time.minute);
}