import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/exam.dart';
import '../utils.dart';

/// Az összes platformfüggő értesítéskezelés egyetlen helyen.
///
/// Androidon ütemezett (helyi) rendszerértesítést küld a közelgő ZH-król.
/// Weben / nem támogatott platformon a metódusok csendben `false`-t adnak
/// vissza, ilyenkor az alkalmazáson belüli emlékeztető (SnackBar) dolgozik.
class NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  bool get isReady => _ready;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'zh_reminders',
      'ZH emlékeztetők',
      channelDescription: 'Közelgő zárthelyi dolgozatok emlékeztetői',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  Future<void> init() async {
    if (kIsWeb) return;
    try {
      tzdata.initializeTimeZones();
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      );
      await _plugin.initialize(settings);
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await android?.requestNotificationsPermission();
      _ready = true;
    } catch (_) {
      _ready = false; // pl. asztali platform: marad az alkalmazáson belüli jelzés
    }
  }

  /// Beütemezi a ZH-emlékeztetőt. `true`, ha a rendszerértesítés létrejött.
  Future<bool> scheduleExam(Exam exam, String subjectName) async {
    if (!_ready) return false;
    final when = exam.reminderTime;
    if (when.isBefore(DateTime.now())) return false;
    try {
      await _plugin.zonedSchedule(
        exam.id,
        'Közelgő ZH: $subjectName',
        '${exam.title} – ${fmtDateTime(exam.dateTime)}',
        // Abszolút időpont: az UTC-re váltás nem változtatja meg a pillanatot.
        tz.TZDateTime.from(when, tz.UTC),
        _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> cancel(int id) async {
    if (!_ready) return;
    await _plugin.cancel(id);
  }

  /// Azonnali próbaértesítés a bemutatóhoz.
  Future<bool> showTest() async {
    if (!_ready) return false;
    try {
      await _plugin.show(0, 'Teszt értesítés', 'Az értesítések működnek.', _details);
      return true;
    } catch (_) {
      return false;
    }
  }
}