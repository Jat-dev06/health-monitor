import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import 'ui.dart';

// ---------- Data models ----------

class Medication {
  String name;
  String dosage; // e.g. "1 pill"
  String note; // e.g. "After food"
  int? pillsLeft; // null = not tracked
  bool alarm; // loud alarm instead of a normal reminder
  List<String> times; // subset of slots
  Map<String, bool>
  takenToday; // slot -> taken, keyed by yyyy-mm-dd handled outside

  Medication({
    required this.name,
    required this.dosage,
    this.note = '',
    this.pillsLeft,
    this.alarm = false,
    required this.times,
    Map<String, bool>? takenToday,
  }) : takenToday = takenToday ?? {};

  Map<String, dynamic> toJson() => {
    'name': name,
    'dosage': dosage,
    'note': note,
    if (pillsLeft != null) 'pillsLeft': pillsLeft,
    'alarm': alarm,
    'times': times,
    'takenToday': takenToday,
  };

  factory Medication.fromJson(Map<String, dynamic> j) => Medication(
    name: j['name'] ?? '',
    dosage: j['dosage'] ?? '',
    note: j['note'] ?? '',
    pillsLeft: j['pillsLeft'] as int?,
    alarm: j['alarm'] ?? false,
    times: List<String>.from(j['times'] ?? []),
    takenToday: Map<String, bool>.from(j['takenToday'] ?? {}),
  );
}

class VitalReading {
  final String type; // 'bp' | 'sugar' | 'pulse'
  final int value1; // systolic / sugar / pulse
  final int value2; // diastolic (bp only)
  final DateTime at;
  final String note; // e.g. "Fasting", "After meal", "Resting"

  VitalReading({
    required this.type,
    required this.value1,
    this.value2 = 0,
    required this.at,
    this.note = '',
  });

  Map<String, dynamic> toJson() => {
    'type': type,
    'value1': value1,
    'value2': value2,
    'at': at.toIso8601String(),
    'note': note,
  };

  factory VitalReading.fromJson(Map<String, dynamic> j) => VitalReading(
    type: j['type'],
    value1: j['value1'],
    value2: j['value2'] ?? 0,
    at: DateTime.parse(j['at']),
    note: j['note'] ?? '',
  );
}

class Appointment {
  String doctor;
  String place;
  DateTime at;
  String note;

  Appointment({
    required this.doctor,
    required this.place,
    required this.at,
    this.note = '',
  });

  Map<String, dynamic> toJson() => {
    'doctor': doctor,
    'place': place,
    'at': at.toIso8601String(),
    'note': note,
  };

  factory Appointment.fromJson(Map<String, dynamic> j) => Appointment(
    doctor: j['doctor'] ?? '',
    place: j['place'] ?? '',
    at: DateTime.parse(j['at']),
    note: j['note'] ?? '',
  );
}

// ---------- Store ----------

class Store {
  static final Store instance = Store._();
  Store._();

  List<Medication> meds = [];
  List<VitalReading> vitals = [];
  List<Appointment> appointments = [];
  // Adherence history: yyyy-mm-dd -> {'taken': n, 'total': m}
  Map<String, Map<String, int>> history = {};
  String userName = '';
  String emergencyName = '';
  String emergencyPhone = '';
  String emergencyServiceNumber = '911';
  String bloodType = '';
  String allergies = '';
  String conditions = '';
  String lang = 'en';
  double textScale = 1.0;
  bool setupDone = true;
  Map<String, int> slotHours = Map<String, int>.from(defaultSlotHours);

  Future<void> load() async {
    final sp = await SharedPreferences.getInstance();
    meds =
        (jsonDecode(sp.getString('meds') ?? '[]') as List)
            .map((e) => Medication.fromJson(e))
            .toList();
    vitals =
        (jsonDecode(sp.getString('vitals') ?? '[]') as List)
            .map((e) => VitalReading.fromJson(e))
            .toList();
    userName = sp.getString('userName') ?? '';
    emergencyName = sp.getString('emergencyName') ?? '';
    emergencyPhone = sp.getString('emergencyPhone') ?? '';
    emergencyServiceNumber = sp.getString('emergencyServiceNumber') ?? '911';
    bloodType = sp.getString('bloodType') ?? '';
    allergies = sp.getString('allergies') ?? '';
    conditions = sp.getString('conditions') ?? '';
    lang = sp.getString('lang') ?? 'en';
    paused = sp.getBool('paused') ?? false;
    ThemeKit.instance.mode =
        sp.getString('themeMode') ??
        ((sp.getBool('dark') ?? false) ? 'dark' : 'system');
    fontFamily = sp.getString('fontFamily') ?? 'sans';
    final rawHours = sp.getString('slotHours');
    if (rawHours != null) {
      slotHours = {
        ...defaultSlotHours,
        ...Map<String, int>.from(jsonDecode(rawHours) as Map),
      };
    } else {
      slotHours = Map<String, int>.from(defaultSlotHours);
    }
    appointments =
        (jsonDecode(sp.getString('appointments') ?? '[]') as List)
            .map((e) => Appointment.fromJson(e))
            .toList();
    appointments.sort((a, b) => a.at.compareTo(b.at));
    textScale = sp.getDouble('textScale') ?? 1.0;
    history = (jsonDecode(sp.getString('history') ?? '{}') as Map)
        .map((k, v) => MapEntry(k as String, Map<String, int>.from(v)));
    final savedSetup = sp.getBool('setupDone');
    if (savedSetup != null) {
      setupDone = savedSetup;
    } else {
      final hasExistingData =
          meds.isNotEmpty ||
          vitals.isNotEmpty ||
          appointments.isNotEmpty ||
          emergencyPhone.isNotEmpty ||
          bloodType.isNotEmpty ||
          allergies.isNotEmpty ||
          conditions.isNotEmpty;
      setupDone = hasExistingData;
      if (hasExistingData) {
        await sp.setBool('setupDone', true);
      }
    }
    await _resetDailyIfNeeded(sp);
  }

  /// Checks whether the calendar day has changed and clears today's checkmarks.
  /// Returns true if a rollover occurred.
  Future<bool> checkDayRollover({DateTime? now}) async {
    final sp = await SharedPreferences.getInstance();
    return _resetDailyIfNeeded(sp, now: now);
  }

  // Clear "taken" checkmarks once the day changes, recording the finished
  // day into the adherence history first. Returns true if a rollover occurred.
  Future<bool> _resetDailyIfNeeded(
    SharedPreferences sp, {
    DateTime? now,
  }) async {
    final today = now ?? DateTime.now();
    final key =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final lastDay = sp.getString('lastDay');
    if (lastDay == key) return false;

    // Record the finished day before wiping checkmarks.
    if (lastDay != null) {
      var taken = 0;
      var total = 0;
      for (final m in meds) {
        for (final slot in m.times) {
          total++;
          if (m.takenToday[slot] == true) taken++;
        }
      }
      if (total > 0) history[lastDay] = {'taken': taken, 'total': total};
      final keys = history.keys.toList()..sort();
      while (keys.length > 60) {
        history.remove(keys.removeAt(0));
      }
      await sp.setString('history', jsonEncode(history));
    }

    for (final m in meds) {
      m.takenToday = {};
    }
    await saveMeds();
    await sp.setString('lastDay', key);
    return true;
  }

  Future<void> saveMeds() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(
      'meds',
      jsonEncode(meds.map((m) => m.toJson()).toList()),
    );
    await sp.setString('history', jsonEncode(history));
    onMedsChanged?.call();
  }

  /// Invoked whenever medicine data changes (add/edit/delete/taken/slots).
  /// Used to refresh the home-screen widget.
  void Function()? onMedsChanged;

  Future<void> saveVitals() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(
      'vitals',
      jsonEncode(vitals.map((v) => v.toJson()).toList()),
    );
  }

  Future<void> saveEmergency() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString('emergencyName', emergencyName);
    await sp.setString('emergencyPhone', emergencyPhone);
    await sp.setString('emergencyServiceNumber', emergencyServiceNumber);
  }

  Future<void> saveHealthCard() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString('bloodType', bloodType);
    await sp.setString('allergies', allergies);
    await sp.setString('conditions', conditions);
  }

  Future<void> saveUserName() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString('userName', userName);
  }

  Future<void> saveSetupDone() async {
    setupDone = true;
    final sp = await SharedPreferences.getInstance();
    await sp.setBool('setupDone', true);
  }

  Future<void> saveSlotHours() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString('slotHours', jsonEncode(slotHours));
    onMedsChanged?.call();
  }

  Future<void> saveLang() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString('lang', lang);
  }

  /// Trip mode: pauses all medicine and appointment reminders.
  bool paused = false;

  Future<void> savePaused() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setBool('paused', paused);
  }

  /// Theme mode: 'system' | 'light' | 'dark'.
  Future<void> saveThemeMode() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString('themeMode', ThemeKit.instance.mode);
  }

  /// Typeface choice: 'sans' | 'legible' | 'serif'.
  String fontFamily = 'sans';

  Future<void> saveFontFamily() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString('fontFamily', fontFamily);
  }

  Future<void> saveTextScale() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setDouble('textScale', textScale);
  }

  Future<void> saveAppointments() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(
      'appointments',
      jsonEncode(appointments.map((a) => a.toJson()).toList()),
    );
  }
}

const daySlots = ['Morning', 'Noon', 'Evening', 'Night'];

String dateKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, "0")}-${d.day.toString().padLeft(2, "0")}';
const defaultSlotHours = {
  'Morning': 8,
  'Noon': 13,
  'Evening': 18,
  'Night': 21,
};
const bloodTypes = ['O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-'];
