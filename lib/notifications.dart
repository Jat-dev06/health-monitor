import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'l10n.dart';
import 'store.dart';
import 'ui.dart';

/// Daily medicine reminders at fixed times for each slot.
class Notifications {
  static final Notifications instance = Notifications._();
  Notifications._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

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
      await rescheduleAppointmentReminders();
    } catch (_) {
      // Reminders are a bonus; never crash the app over them.
    }
  }

  /// (Re)create one daily reminder per medicine slot without touching appointment reminders.
  Future<void> rescheduleAll() async {
    try {
      final pending = await _plugin.pendingNotificationRequests();
      for (final p in pending) {
        if (p.id >= 1 && p.id < 1000) {
          await _plugin.cancel(id: p.id);
        }
      }
      final medsBySlot = <String, List<Medication>>{};
      for (final med in Store.instance.meds) {
        for (final slot in med.times) {
          medsBySlot.putIfAbsent(slot, () => []).add(med);
        }
      }
      // Trip mode: cancel medicine reminders, schedule nothing.
      if (Store.instance.paused) return;
      var id = 1;
      for (final slot in daySlots) {
        final meds = medsBySlot[slot];
        final hour = Store.instance.slotHours[slot] ?? defaultSlotHours[slot];
        if (meds == null || meds.isEmpty || hour == null) continue;
        final idx = daySlots.indexOf(slot);
        final slotText = slotLabel(slot);
        final listText = meds.map((m) => m.name).join(', ');
        final hasAlarm = meds.any((m) => m.alarm);
        final details = NotificationDetails(
            android: hasAlarm
                ? const AndroidNotificationDetails(
                    'meds-alarm',
                    'Medicine alarms',
                    channelDescription:
                        'Loud alarms for medicines that must not be missed',
                    importance: Importance.max,
                    priority: Priority.max,
                    category: AndroidNotificationCategory.alarm,
                    fullScreenIntent: true,
                    playSound: true,
                    sound: RawResourceAndroidNotificationSound('alarm'),
                    audioAttributesUsage: AudioAttributesUsage.alarm,
                    autoCancel: true,
                  )
                : AndroidNotificationDetails(
                    'meds',
                    t('Medicine reminders', 'ඖෂධ සිහිත්තම්', 'மருந்து நினைவூட்டல்கள்'),
                    channelDescription: t(
                      'Daily reminders to take medicines',
                      'දිනපතා ඖෂධ ගැනීමට සිහිත්තම්',
                      'தினசரி மருந்து எடுக்கும் நினைவூட்டல்கள்',
                    ),
                    importance: Importance.high,
                    priority: Priority.high,
                  ),
            iOS: const DarwinNotificationDetails(presentSound: true),
        );
        // The main daily reminder.
        await _plugin.zonedSchedule(
          id: id++,
          title: t(
            '$slotText medicine reminder',
            '$slotText ඖෂධ සිහිත්තම',
            '$slotText மருந்து நினைவூட்டல்',
            'Peringatan ubat $slotText',
          ),
          body: t(
            'Time to take: $listText',
            'ගැනීමට වේලාවයි: $listText',
            'எடுக்க வேண்டிய நேரம்: $listText',
            'Masa untuk ambil: $listText',
          ),
          scheduledDate: _nextInstanceOf(hour),
          notificationDetails: details,
          matchDateTimeComponents: DateTimeComponents.time,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
        // Follow-up nag: one hour later, in case the dose is still unchecked.
        await _plugin.zonedSchedule(
          id: 500 + idx,
          title: t(
            'Did you take your pills?',
            'ඖෂධ ගත්තාද?',
            'மருந்து எடுத்தீர்களா?',
          ),
          body: t(
            '$slotText dose ($listText) was due an hour ago.',
            '$slotText මාත්‍රාව ($listText) පැයකට පෙර කාලයට විය.',
            '$slotText மாத்திரை ($listText) ஒரு மணி நேரத்திற்கு முன் நேரமானது.',
            'Dos $slotText ($listText) sudah lewat satu jam.',
          ),
          scheduledDate: _nextInstanceOf(hour + 1),
          notificationDetails: details,
          matchDateTimeComponents: DateTimeComponents.time,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (_) {}
  }

  /// Cancels the follow-up nag for a slot once every medicine in it is taken.
  Future<void> cancelFollowUp(String slot) async {
    final idx = daySlots.indexOf(slot);
    if (idx < 0) return;
    try {
      await _plugin.cancel(id: 500 + idx);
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
      // Trip mode: cancel appointment reminders, schedule nothing.
      if (Store.instance.paused) return;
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
    final timeText = formatDateSafe('h:mm a', appt.at);
    final body = dayBeforeReminder
        ? t(
            'Doctor visit tomorrow at $timeText',
            'හෙට වෛද්‍ය හමුවීම $timeText',
            'நாளை மருத்துவர் சந்திப்பு $timeText',
            'Lawatan doktor esok pada $timeText',
          )
        : t(
            'Doctor visit at $timeText',
            'වෛද්‍ය හමුවීම $timeText',
            'மருத்துவர் சந்திப்பு $timeText',
            'Lawatan doktor pada $timeText',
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
