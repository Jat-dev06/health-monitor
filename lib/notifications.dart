import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'store.dart';

/// Daily medicine reminders at fixed times for each slot.
class Notifications {
  static final Notifications instance = Notifications._();
  Notifications._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const slotHours = {
    'Morning': 8,
    'Noon': 13,
    'Evening': 18,
    'Night': 21,
  };

  Future<void> init() async {
    try {
      tzdata.initializeTimeZones();
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));

      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(),
        ),
      );

      // Ask once for permission (Android 13+ / iOS).
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);

      await rescheduleAll();
    } catch (_) {
      // Reminders are a bonus; never crash the app over them.
    }
  }

  /// (Re)create one daily reminder per medicine slot.
  Future<void> rescheduleAll() async {
    try {
      await _plugin.cancelAll();
      final slots = <String>{};
      for (final med in Store.instance.meds) {
        slots.addAll(med.times);
      }
      var id = 1;
      for (final slot in slots) {
        final hour = slotHours[slot];
        if (hour == null) continue;
        await _plugin.zonedSchedule(
          id: id++,
          title: 'Medicine reminder',
          body: 'It is time for your medicine.',
          scheduledDate: _nextInstanceOf(hour),
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'meds',
              'Medicine reminders',
              channelDescription: 'Daily reminders to take medicines',
              importance: Importance.high,
              priority: Priority.high,
            ),
            iOS: DarwinNotificationDetails(),
          ),
          matchDateTimeComponents: DateTimeComponents.time,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (_) {}
  }

  tz.TZDateTime _nextInstanceOf(int hour) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour);
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
