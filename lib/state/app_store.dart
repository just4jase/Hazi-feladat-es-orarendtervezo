import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/assignment.dart';
import '../models/class_slot.dart';
import '../models/exam.dart';
import '../models/subject.dart';
import '../services/notification_service.dart';

/// Az alkalmazás egyetlen állapottárolója (Provider + ChangeNotifier).
/// Minden változás után menti az adatokat (shared_preferences, JSON).
class AppStore extends ChangeNotifier {
  AppStore._(this._prefs, this.notifications);

  static const _key = 'planner_data_v1';

  final SharedPreferences _prefs;
  final NotificationService notifications;

  List<Subject> subjects = [];
  List<Assignment> assignments = [];
  List<Exam> exams = [];
  List<ClassSlot> slots = [];

  int _nextId = 1; // 0 az azonnali próbaértesítésé
  final Set<int> _alerted = {};

  static Future<AppStore> load(
    SharedPreferences prefs,
    NotificationService notifications,
  ) async {
    final store = AppStore._(prefs, notifications);
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        final json = jsonDecode(raw) as Map<String, dynamic>;
        store._nextId = json['nextId'] as int? ?? 1;
        store.subjects = _list(json['subjects'], Subject.fromJson);
        store.assignments = _list(json['assignments'], Assignment.fromJson);
        store.exams = _list(json['exams'], Exam.fromJson);
        store.slots = _list(json['slots'], ClassSlot.fromJson);
      } catch (_) {
        // sérült mentés esetén üres állapotról indulunk
      }
    }
    return store;
  }

  static List<T> _list<T>(Object? raw, T Function(Map<String, dynamic>) from) =>
      (raw as List? ?? []).map((e) => from(e as Map<String, dynamic>)).toList();

  // ---------- lekérdezések ----------

  Subject? subjectById(int id) => subjects.where((s) => s.id == id).firstOrNull;

  String subjectName(int id) => subjectById(id)?.name ?? '—';

  List<Assignment> get sortedAssignments {
    final list = [...assignments];
    list.sort((a, b) {
      if (a.done != b.done) return a.done ? 1 : -1;
      return a.deadline.compareTo(b.deadline);
    });
    return list;
  }

  List<Exam> get sortedExams =>
      [...exams]..sort((a, b) => a.dateTime.compareTo(b.dateTime));

  List<ClassSlot> slotsForDay(int weekday) =>
      slots.where((s) => s.weekday == weekday).toList()
        ..sort((a, b) => a.startMinutes.compareTo(b.startMinutes));

  /// Azok a ZH-k, amelyek emlékeztetési ideje már elérkezett, de még nem
  /// jeleztünk róluk. A visszaadott elemeket "jelzettnek" jelöli.
  List<Exam> takeDueExams(DateTime now) {
    final due = exams
        .where((e) =>
            e.dateTime.isAfter(now) &&
            !now.isBefore(e.reminderTime) &&
            !_alerted.contains(e.id))
        .toList();
    _alerted.addAll(due.map((e) => e.id));
    return due;
  }

  // ---------- módosítások ----------

  void addSubject(String name, int colorIndex) {
    subjects.add(Subject(id: _nextId++, name: name, colorIndex: colorIndex));
    _save();
  }

  Future<void> removeSubject(int id) async {
    for (final e in exams.where((e) => e.subjectId == id)) {
      await notifications.cancel(e.id);
    }
    subjects.removeWhere((s) => s.id == id);
    assignments.removeWhere((a) => a.subjectId == id);
    exams.removeWhere((e) => e.subjectId == id);
    slots.removeWhere((s) => s.subjectId == id);
    _save();
  }

  void addAssignment({
    required int subjectId,
    required String title,
    required DateTime deadline,
  }) {
    assignments.add(Assignment(
      id: _nextId++,
      subjectId: subjectId,
      title: title,
      deadline: deadline,
    ));
    _save();
  }

  void toggleAssignment(int id) {
    assignments = [
      for (final a in assignments) a.id == id ? a.copyWith(done: !a.done) : a,
    ];
    _save();
  }

  void removeAssignment(int id) {
    assignments.removeWhere((a) => a.id == id);
    _save();
  }

  /// Menti a ZH-t és beütemezi az értesítést. `true`, ha rendszerértesítés készült.
  Future<bool> addExam({
    required int subjectId,
    required String title,
    required DateTime dateTime,
    required int reminderMinutes,
  }) async {
    final exam = Exam(
      id: _nextId++,
      subjectId: subjectId,
      title: title,
      dateTime: dateTime,
      reminderMinutes: reminderMinutes,
    );
    exams.add(exam);
    _save();
    return notifications.scheduleExam(exam, subjectName(subjectId));
  }

  Future<void> removeExam(int id) async {
    exams.removeWhere((e) => e.id == id);
    _save();
    await notifications.cancel(id);
  }

  void addSlot({
    required int subjectId,
    required int weekday,
    required int startMinutes,
    required int endMinutes,
    required String room,
  }) {
    slots.add(ClassSlot(
      id: _nextId++,
      subjectId: subjectId,
      weekday: weekday,
      startMinutes: startMinutes,
      endMinutes: endMinutes,
      room: room,
    ));
    _save();
  }

  void removeSlot(int id) {
    slots.removeWhere((s) => s.id == id);
    _save();
  }

  /// Induláskor újraütemezi a még jövőbeli ZH-emlékeztetőket.
  Future<void> rescheduleAll() async {
    for (final e in exams) {
      await notifications.scheduleExam(e, subjectName(e.subjectId));
    }
  }

  void _save() {
    _prefs.setString(
      _key,
      jsonEncode({
        'nextId': _nextId,
        'subjects': subjects.map((e) => e.toJson()).toList(),
        'assignments': assignments.map((e) => e.toJson()).toList(),
        'exams': exams.map((e) => e.toJson()).toList(),
        'slots': slots.map((e) => e.toJson()).toList(),
      }),
    );
    notifyListeners();
  }
}