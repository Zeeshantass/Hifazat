import 'package:flutter_tts/flutter_tts.dart';

/// Wraps FlutterTts and probes for Urdu voice availability once.
/// If Urdu is not available the service falls back to English silently.
class TtsService {
  final FlutterTts _tts = FlutterTts();
  bool? _urduAvailable;
  bool _speaking = false;

  /// Probe once per session. Caches the result.
  Future<bool> isUrduAvailable() async {
    if (_urduAvailable != null) return _urduAvailable!;
    try {
      final langs = (await _tts.getLanguages as List?) ?? [];
      _urduAvailable = langs.any(
        (l) => l.toString().toLowerCase().startsWith('ur'),
      );
    } catch (_) {
      _urduAvailable = false;
    }
    return _urduAvailable!;
  }

  /// Returns the exact Urdu language tag returned by the TTS engine, or null.
  Future<String?> urduLanguageTag() async {
    try {
      final langs = (await _tts.getLanguages as List?) ?? [];
      for (final l in langs) {
        if (l.toString().toLowerCase().startsWith('ur')) {
          return l.toString();
        }
      }
    } catch (_) {}
    return null;
  }

  /// Speaks [text] in Urdu if available, otherwise in English.
  /// Stops any currently playing speech first.
  Future<void> speak(String text, {bool preferUrdu = true}) async {
    if (_speaking) await stop();
    _speaking = true;

    try {
      if (preferUrdu && await isUrduAvailable()) {
        final tag = await urduLanguageTag() ?? 'ur-PK';
        await _tts.setLanguage(tag);
      } else {
        await _tts.setLanguage('en-US');
      }
      await _tts.setSpeechRate(0.45);
      await _tts.setPitch(1.0);

      _tts.setCompletionHandler(() => _speaking = false);
      _tts.setCancelHandler(() => _speaking = false);
      _tts.setErrorHandler((_) => _speaking = false);

      await _tts.speak(text);
    } catch (_) {
      _speaking = false;
    }
  }

  Future<void> stop() async {
    _speaking = false;
    await _tts.stop();
  }

  bool get isSpeaking => _speaking;

  void dispose() => _tts.stop();
}
