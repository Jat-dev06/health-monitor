import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'l10n.dart';
import 'store.dart';

/// Export everything as one JSON backup file, and restore it on a new phone.
class Backup {
  static Map<String, dynamic> exportMap(Store s) => {
    'app': 'health-monitor',
    'version': 1,
    'exportedAt': DateTime.now().toIso8601String(),
    'meds': s.meds.map((m) => m.toJson()).toList(),
    'vitals': s.vitals.map((v) => v.toJson()).toList(),
    'appointments': s.appointments.map((a) => a.toJson()).toList(),
    'history': s.history,
    'userName': s.userName,
    'emergencyName': s.emergencyName,
    'emergencyPhone': s.emergencyPhone,
    'emergencyServiceNumber': s.emergencyServiceNumber,
    'bloodType': s.bloodType,
    'allergies': s.allergies,
    'conditions': s.conditions,
    'lang': s.lang,
    'textScale': s.textScale,
    'slotHours': s.slotHours,
  };

  /// Applies a backup map to the store. Returns true when it was valid.
  static Future<bool> importMap(Map<String, dynamic> data, Store s) async {
    if (data['app'] != 'health-monitor') return false;
    try {
      s.meds =
          ((data['meds'] ?? []) as List)
              .map((e) => Medication.fromJson(e))
              .toList();
      s.vitals =
          ((data['vitals'] ?? []) as List)
              .map((e) => VitalReading.fromJson(e))
              .toList();
      s.appointments =
          ((data['appointments'] ?? []) as List)
              .map((e) => Appointment.fromJson(e))
              .toList();
      s.appointments.sort((a, b) => a.at.compareTo(b.at));
      s.history = {
        for (final e in ((data['history'] ?? {}) as Map).entries)
          e.key as String: Map<String, int>.from(e.value as Map),
      };
      s.userName = data['userName'] ?? '';
      s.emergencyName = data['emergencyName'] ?? '';
      s.emergencyPhone = data['emergencyPhone'] ?? '';
      s.emergencyServiceNumber = data['emergencyServiceNumber'] ?? '911';
      s.bloodType = data['bloodType'] ?? '';
      s.allergies = data['allergies'] ?? '';
      s.conditions = data['conditions'] ?? '';
      s.lang = data['lang'] ?? 'en';
      s.textScale = (data['textScale'] as num?)?.toDouble() ?? 1.0;
      if (data['slotHours'] != null) {
        s.slotHours = {
          ...defaultSlotHours,
          ...Map<String, int>.from(data['slotHours']),
        };
      }
      await s.saveMeds();
      await s.saveVitals();
      await s.saveAppointments();
      await s.saveEmergency();
      await s.saveHealthCard();
      await s.saveUserName();
      await s.saveLang();
      await s.saveTextScale();
      await s.saveSlotHours();
      Languages.instance.code = s.lang;
      Languages.instance.textScale = s.textScale;
      return true;
    } catch (e) {
      // ignore: avoid_print
      print('IMPORT ERROR: $e');
      return false;
    }
  }

  /// Share the backup file (or text on web). Returns the shared JSON string.
  static Future<String?> exportAndShare(Store s) async {
    final json = const JsonEncoder.withIndent('  ').convert(exportMap(s));
    try {
      if (kIsWeb) {
        await SharePlus.instance.share(
          ShareParams(
            text: json,
            title: 'My Health backup',
          ),
        );
        return json;
      }
      final dir = await getTemporaryDirectory();
      final stamp = DateTime.now().toIso8601String().substring(0, 10);
      final file = File('${dir.path}/my-health-backup-$stamp.json');
      await file.writeAsString(json);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          subject: 'My Health backup $stamp',
        ),
      );
      return json;
    } catch (_) {
      return null;
    }
  }

  /// Opens the file picker and restores. Returns null if cancelled,
  /// true/false for restore success.
  static Future<bool?> pickAndRestore(Store s) async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json', 'txt'],
      );
      if (result.isEmpty) return null;
      final picked = result.first;
      String contents;
      if (picked.path != null) {
        contents = await File(picked.path!).readAsString();
      } else {
        contents = utf8.decode(await picked.xFile.readAsBytes());
      }
      return importMap(jsonDecode(contents) as Map<String, dynamic>, s);
    } catch (_) {
      return false;
    }
  }
}
