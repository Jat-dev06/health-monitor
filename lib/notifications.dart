import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'l10n.dart';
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

  /// Reminders for doctor appointments: 1 day before (9:00) and 1 hour before.
  Future<void> rescheduleAppointmentReminders() async {
    try {
      // Cancel the appointment id range, leave medicine ids (1..999) alone.
      final pending = await _plugin.pendingNotificationRequests();
      for (final p in pending) {
        final id = p.id;
        if (id >= 1000 && id < 2000) {
          await _plugin.cancel(id: id);
        }
      }
      var i = 0;
      for (final appt in Store.instance.appointments) {
        final base = 1000 + i * 2;
        final when = tz.TZDateTime.from(appt.at, tz.local);
        final dayDate = when.subtract(const Duration(days: 1));
        final dayBefore = tz.TZDateTime(
          tz.local,
          dayDate.year,
          dayDate.month,
          dayDate.day,
          9,
        );
        final hourBefore = when.subtract(const Duration(hours: 1));
        final now = tz.TZDateTime.now(tz.local);
        if (dayBefore.isAfter(now)) {
          await _notify(base, dayBefore, appt, dayBeforeReminder: true);
        }
        if (hourBefore.isAfter(now)) {
          await _notify(base + 1, hourBefore, appt);
        }
        i++;
        if (i > 40) break; // sane cap
      }
    } catch (_) {}
  }

  Future<void> _notify(
    int id,
    tz.TZDateTime when,
    Appointment appt, {
    bool dayBeforeReminder = false,
  }) async {
    final body = dayBeforeReminder
        ? t(
            'Doctor visit tomorrow at ${DateFormat('h:mm a').format(appt.at)}',
            'හෙට වෛද්‍ය හමුවීම ${DateFormat('h:mm a').format(appt.at)}',
            'நாளை மருத்துவர் சந்திப்பு ${DateFormat('h:mm a').format(appt.at)}',
          )
        : t(
            'Doctor visit at ${DateFormat('h:mm a').format(appt.at)}',
            'වෛද්‍ය හමුවීම ${DateFormat('h:mm a').format(appt.at)}',
            'மருத்துவர் சந்திப்பு ${DateFormat('h:mm a').format(appt.at)}',
          );
    await _plugin.zonedSchedule(
      id: id,
      title: t(
        'Appointment reminder',
        'හමුවීම් සිහිත්තම',
        'சந்திப்பு நினைவூட்டல்',
      ),
      body: '${appt.doctor} - $body',
      scheduledDate: when,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'appts',
          'Appointment reminders',
          channelDescription: 'Reminders before doctor visits',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }
}
