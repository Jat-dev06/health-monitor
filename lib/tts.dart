import 'package:flutter_tts/flutter_tts.dart';

import 'l10n.dart';

/// Read-aloud helper: speaks screen content for users with poor eyesight.
/// Falls back silently when TTS is unavailable (e.g. in the browser preview).
class Tts {
  static final Tts instance = Tts._();
  Tts._();

  final FlutterTts _tts = FlutterTts();
  bool _configured = false;
  bool _speaking = false;

  Future<void> _configure() async {
    if (_configured) return;
    try {
      _tts.setStartHandler(() => _speaking = true);
      _tts.setCompletionHandler(() => _speaking = false);
      _tts.setCancelHandler(() => _speaking = false);
      _tts.setErrorHandler((_) => _speaking = false);
      _configured = true;
    } catch (_) {}
  }

  Future<void> speakOrStop(String text) async {
    await _configure();
    try {
      if (_speaking) {
        await _tts.stop();
        _speaking = false;
        return;
      }
      final code = Languages.instance.code;
      final lang = switch (code) {
        'si' => 'si-LK',
        'ta' => 'ta-IN',
        'ms' => 'ms-MY',
        _ => 'en-US',
      };
      await _tts.setLanguage(lang);
      await _tts.setSpeechRate(0.42); // slow and clear
      await _tts.setPitch(1.0);
      _speaking = true;
      await _tts.speak(text);
    } catch (_) {
      _speaking = false;
    }
  }
}
