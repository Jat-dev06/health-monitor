import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Daily step count from the phone's step sensor. Local-only.
/// The sensor reports a cumulative count since boot; we keep a daily
/// baseline so `sensor - baseline` is today's steps.
class StepsStore extends ChangeNotifier {
  StepsStore._();
  static final StepsStore instance = StepsStore._();

  /// Daily goal used for the "% of goal" status.
  static const int goal = 6000;

  int today = 0;
  StreamSubscription<StepCount>? _sub;

  Future<void> init() async {
    if (kIsWeb) return;
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }

    // Restore today's count (and baseline for the running sensor total).
    final sp = await SharedPreferences.getInstance();
    final todayKey = _dayKey(DateTime.now());
    final savedDay = sp.getString('stepsDate');
    final savedBaseline = sp.getInt('stepsBaseline') ?? 0;
    final savedSteps = sp.getInt('stepsToday') ?? 0;
    if (savedDay == todayKey) {
      today = savedSteps;
      _baseline = savedBaseline;
    }

    // Step counting needs the activity-recognition permission on Android 10+.
    final status = await Permission.activityRecognition.request();
    if (!status.isGranted) return;

    await _sub?.cancel();
    _sub = Pedometer.stepCountStream.listen(
      _onStepCount,
      onError: (_) {}, // sensor unavailable: tile simply stays at its last value
    );
  }

  int _baseline = 0;
  int _lastSaved = -1;
  String _day = '';

  static String _dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void _onStepCount(StepCount e) {
    final now = DateTime.now();
    final key = _dayKey(now);

    // Midnight rollover (or first event of a new day): restart from now.
    if (key != _day) {
      _day = key;
      _baseline = e.steps;
      today = 0;
    }

    final delta = e.steps - _baseline;
    if (delta < 0) {
      // Phone rebooted: sensor total restarted from a low value.
      _baseline = e.steps;
      today = 0;
    } else {
      today = delta;
    }

    // Throttle persistence a little; still cheap either way.
    if (today - _lastSaved >= 10 || _lastSaved < 0 || today < _lastSaved) {
      _lastSaved = today;
      _persist();
    }
    notifyListeners();
  }

  Future<void> _persist() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString('stepsDate', _day);
    await sp.setInt('stepsBaseline', _baseline);
    await sp.setInt('stepsToday', today);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
