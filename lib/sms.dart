import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n.dart';
import 'ui.dart';
import 'store.dart';

/// Care-circle SMS alerts via Twilio, sent directly from the phone.
/// No backend: when a dose is missed, the app calls Twilio's API and the
/// family's normal messaging app receives a plain SMS.
class SmsStore extends ChangeNotifier {
  SmsStore._();
  static final SmsStore instance = SmsStore._();

  bool enabled = false;
  String sid = '';
  String token = '';
  String from = '';
  List<String> recipients = [];
  String alertedDate = '';
  final Set<String> alertedSlots = {};

  Future<void> load() async {
    final sp = await SharedPreferences.getInstance();
    enabled = sp.getBool('smsEnabled') ?? false;
    sid = sp.getString('smsSid') ?? '';
    token = sp.getString('smsToken') ?? '';
    from = sp.getString('smsFrom') ?? '';
    recipients = sp.getStringList('smsRecipients') ?? [];
    alertedDate = sp.getString('smsAlertDate') ?? '';
    alertedSlots.addAll(sp.getStringList('smsAlertSlots') ?? []);
  }

  Future<void> save() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setBool('smsEnabled', enabled);
    await sp.setString('smsSid', sid);
    await sp.setString('smsToken', token);
    await sp.setString('smsFrom', from);
    await sp.setStringList('smsRecipients', recipients);
    await sp.setString('smsAlertDate', alertedDate);
    await sp.setStringList('smsAlertSlots', alertedSlots.toList());
    notifyListeners();
  }

  bool get configured =>
      sid.isNotEmpty && token.isNotEmpty && from.isNotEmpty && recipients.isNotEmpty;

  /// Sends one SMS to every recipient. Returns an error string, or null on success.
  Future<String?> send(String body) async {
    if (!configured) return t('Not configured', 'සැකසුම් නැත', 'அமைப்புகள் இல்லை');
    final basic = base64Encode(utf8.encode('$sid:$token'));
    for (final to in recipients) {
      try {
        final res = await http.post(
          Uri.parse('https://api.twilio.com/2010-04-01/Accounts/$sid/Messages.json'),
          headers: {
            'Authorization': 'Basic $basic',
            'content-type': 'application/x-www-form-urlencoded',
          },
          body: {'From': from, 'To': to, 'Body': body},
        );
        if (res.statusCode != 201) {
          return '${res.statusCode}: ${res.body.length > 160 ? res.body.substring(0, 160) : res.body}';
        }
      } catch (e) {
        return e.toString();
      }
    }
    return null;
  }

  /// Checks for missed doses and texts the family once per missed slot per day.
  /// Runs on app open and (best-effort) when the follow-up nag fires.
  Future<void> checkMissedNow() async {
    if (!enabled || !configured) return;
    final store = Store.instance;
    if (store.paused) return;
    final now = DateTime.now();
    final today = '${now.year}-${now.month}-${now.day}';
    if (alertedDate != today) {
      alertedDate = today;
      alertedSlots.clear();
    }

    final missed = <String>[];
    for (var i = 0; i < daySlots.length; i++) {
      final slot = daySlots[i];
      final parts = slot.split(':').map(int.parse).toList();
      final slotTime = DateTime(now.year, now.month, now.day, parts[0], parts[1]);
      if (!slotTime.isBefore(now.subtract(const Duration(hours: 1)))) continue;
      if (alertedSlots.contains(slot)) continue;
      final missedMeds = store.meds
          .where((m) => m.times.contains(slot) && m.takenToday[slot] != true)
          .toList();
      if (missedMeds.isEmpty) continue;
      missed.add(slot);
    }
    if (missed.isEmpty) return;

    final listText = missed
        .map((s) => '${slotLabel(s)} (${slotTimeHint(s)})')
        .join(', ');
    final who = store.userName.isEmpty ? '' : '${store.userName}: ';
    final body = t(
      '${who}My Health alert — pills not marked taken: $listText. Please check in.',
      '${who}My Health දැනුම්දීම — ගත් බව සලකුණු නොකළ ඖෂධ: $listText. කරුණාකර බලන්න.',
      '${who}My Health எச்சரிக்கை — எடுத்ததாக குறிக்கப்படாத மருந்து: $listText. சரிபார்க்கவும்.',
      '${who}Amaran My Health — pil tidak ditanda diambil: $listText. Sila semak.',
    );
    final err = await send(body);
    if (err == null) alertedSlots.addAll(missed);
    await save();
  }
}
