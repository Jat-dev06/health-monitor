import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// ---------- Data models ----------

class Medication {
  String name;
  String dosage; // e.g. "1 pill"
  List<String> times; // subset of slots
  Map<String, bool>
  takenToday; // slot -> taken, keyed by yyyy-mm-dd handled outside

  Medication({
    required this.name,
    required this.dosage,
    required this.times,
    Map<String, bool>? takenToday,
  }) : takenToday = takenToday ?? {};

  Map<String, dynamic> toJson() => {
    'name': name,
    'dosage': dosage,
    'times': times,
    'takenToday': takenToday,
  };

  factory Medication.fromJson(Map<String, dynamic> j) => Medication(
    name: j['name'] ?? '',
    dosage: j['dosage'] ?? '',
    times: List<String>.from(j['times'] ?? []),
    takenToday: Map<String, bool>.from(j['takenToday'] ?? {}),
  );
}

class VitalReading {
  final String type; // 'bp' | 'sugar' | 'pulse'
  final int value1; // systolic / sugar / pulse
  final int value2; // diastolic (bp only)
  final DateTime at;

  VitalReading({
    required this.type,
    required this.value1,
    this.value2 = 0,
    required this.at,
  });

  Map<String, dynamic> toJson() => {
    'type': type,
    'value1': value1,
    'value2': value2,
    'at': at.toIso8601String(),
  };

  factory VitalReading.fromJson(Map<String, dynamic> j) => VitalReading(
    type: j['type'],
    value1: j['value1'],
    value2: j['value2'] ?? 0,
    at: DateTime.parse(j['at']),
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
  String emergencyName = '';
  String emergencyPhone = '';
  String lang = 'en';
  double textScale = 1.0;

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
    emergencyName = sp.getString('emergencyName') ?? '';
    emergencyPhone = sp.getString('emergencyPhone') ?? '';
    lang = sp.getString('lang') ?? 'en';
    appointments =
        (jsonDecode(sp.getString('appointments') ?? '[]') as List)
            .map((e) => Appointment.fromJson(e))
            .toList();
    appointments.sort((a, b) => a.at.compareTo(b.at));
    textScale = sp.getDouble('textScale') ?? 1.0;
    await _resetDailyIfNeeded(sp);
  }

  // Clear "taken" checkmarks once the day changes.
  Future<void> _resetDailyIfNeeded(SharedPreferences sp) async {
    final today = DateTime.now();
    final key =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    if (sp.getString('lastDay') == key) return;
    for (final m in meds) {
      m.takenToday = {};
    }
    await saveMeds();
    await sp.setString('lastDay', key);
  }

  Future<void> saveMeds() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(
      'meds',
      jsonEncode(meds.map((m) => m.toJson()).toList()),
    );
  }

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
  }

  Future<void> saveLang() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString('lang', lang);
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
