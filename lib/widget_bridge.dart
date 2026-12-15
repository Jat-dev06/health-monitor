import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import 'l10n.dart';
import 'store.dart';
import 'ui.dart';

/// Pushes the "next dose" text to the Android home-screen widget.
/// No-op on other platforms or if the native side is missing.
class WidgetBridge {
  static const _channel = MethodChannel('dev.jat.health_monitor/widget');

  static Future<void> pushNextDose() async {
    if (kIsWeb) return;
    try {
      final next = Store.instance.paused
          ? t(
              'Trip mode — reminders paused.',
              'සංචාර මාදිලිය — සිහිත්තම් නවතා ඇත.',
              'பயண முறை — நினைவூட்டல்கள் நிறுத்தப்பட்டன.',
            )
          : _nextDose();
      await _channel.invokeMethod('updateNextDose', {
        'title': t('My Health', 'මගේ සෞඛ්‍යය', 'என் சுகாதாரம்'),
        'body': next ?? t('No medicines yet', 'තවම ඖෂධ නැත', 'இன்னும் மருந்து இல்லை'),
      });
    } on PlatformException {
      // Widget not present (e.g. web/emulator quirks) — ignore.
    } on MissingPluginException {
      // Not running on Android — ignore.
    }
  }

  /// Earliest upcoming dose across all slots (today or tomorrow), or null.
  static String? _nextDose() {
    final store = Store.instance;
    final meds = store.meds;
    if (meds.isEmpty) return null;
    final now = DateTime.now();

    DateTime? bestTime;
    String? bestSlot;
    final bestMeds = <Medication>[];

    for (final slot in daySlots) {
      final hour = store.slotHours[slot] ?? defaultSlotHours[slot] ?? 8;
      final slotMeds = meds.where((m) => m.times.contains(slot)).toList();
      if (slotMeds.isEmpty) continue;
      for (final addDays in [0, 1]) {
        final at = DateTime(
          now.year,
          now.month,
          now.day + addDays,
          hour,
        );
        if (!at.isAfter(now)) continue;
        if (bestTime == null || at.isBefore(bestTime)) {
          bestTime = at;
          bestSlot = slot;
          bestMeds
            ..clear()
            ..addAll(slotMeds);
        }
        break; // this slot's next occurrence found
      }
    }
    if (bestTime == null || bestSlot == null) return null;

    final timeText = DateFormat('h:mm a').format(bestTime);
    final names = bestMeds.map((m) => m.name).join(', ');
    return '${slotLabel(bestSlot)} • $timeText — $names';
  }
}
