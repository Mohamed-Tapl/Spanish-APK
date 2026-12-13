import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

enum TtsVoiceStatus {
  checking,
  ready,
  missingSpanishVoice,
  unavailable,
}

class TtsState {
  const TtsState({
    this.status = TtsVoiceStatus.checking,
    this.activeAccent = 'es-ES',
    this.isSpeaking = false,
    this.noticeDismissed = false,
  });

  final TtsVoiceStatus status;
  final String activeAccent;
  final bool isSpeaking;
  final bool noticeDismissed;

  TtsState copyWith({
    TtsVoiceStatus? status,
    String? activeAccent,
    bool? isSpeaking,
    bool? noticeDismissed,
  }) {
    return TtsState(
      status: status ?? this.status,
      activeAccent: activeAccent ?? this.activeAccent,
      isSpeaking: isSpeaking ?? this.isSpeaking,
      noticeDismissed: noticeDismissed ?? this.noticeDismissed,
    );
  }
}

/// Offline Android TTS Service supporting `es-ES` and `es-MX` at 1.0x and 0.75x speeds.
class TtsService {
  TtsService();

  static const MethodChannel _systemChannel =
      MethodChannel('com.solara.spanish/system');

  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;
  String _currentAccent = 'es-ES';
  TtsVoiceStatus _voiceStatus = TtsVoiceStatus.checking;

  void Function()? onStateChanged;
  bool _isSpeaking = false;

  TtsVoiceStatus get voiceStatus => _voiceStatus;
  bool get isSpeaking => _isSpeaking;
  String get currentAccent => _currentAccent;

  Future<TtsVoiceStatus> init({String accent = 'es-ES'}) async {
    _currentAccent = accent;
    try {
      await _tts.awaitSpeakCompletion(false);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);

      _tts.setStartHandler(() {
        _isSpeaking = true;
        onStateChanged?.call();
      });
      _tts.setCompletionHandler(() {
        _isSpeaking = false;
        onStateChanged?.call();
      });
      _tts.setCancelHandler(() {
        _isSpeaking = false;
        onStateChanged?.call();
      });
      _tts.setErrorHandler((_) {
        _isSpeaking = false;
        onStateChanged?.call();
      });

      _initialized = true;
      return await checkAndSelectAccent(accent);
    } catch (_) {
      _voiceStatus = TtsVoiceStatus.unavailable;
      onStateChanged?.call();
      return _voiceStatus;
    }
  }

  Future<TtsVoiceStatus> checkAndSelectAccent(String accent) async {
    _currentAccent = accent;
    if (!_initialized) {
      return init(accent: accent);
    }
    try {
      final bool preferredOk = await _isLocaleInstalled(accent);
      if (preferredOk) {
        await _tts.setLanguage(accent);
        _voiceStatus = TtsVoiceStatus.ready;
        onStateChanged?.call();
        return _voiceStatus;
      }

      final String fallback = accent == 'es-ES' ? 'es-MX' : 'es-ES';
      final bool fallbackOk = await _isLocaleInstalled(fallback);
      if (fallbackOk) {
        await _tts.setLanguage(fallback);
        _voiceStatus = TtsVoiceStatus.ready;
        onStateChanged?.call();
        return _voiceStatus;
      }

      // Some Android OEMs report generic 'es' or return null from isLanguageAvailable
      final dynamic genericRes = await _tts.setLanguage(accent);
      if (genericRes == 1) {
        _voiceStatus = TtsVoiceStatus.ready;
      } else {
        _voiceStatus = TtsVoiceStatus.missingSpanishVoice;
      }
      onStateChanged?.call();
      return _voiceStatus;
    } catch (_) {
      _voiceStatus = TtsVoiceStatus.missingSpanishVoice;
      onStateChanged?.call();
      return _voiceStatus;
    }
  }

  Future<bool> _isLocaleInstalled(String locale) async {
    try {
      final dynamic available = await _tts.isLanguageAvailable(locale);
      if (available is bool) return available;
      if (available is int) return available >= 0;
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Speaks Spanish text at Normal (1.0x) speed.
  /// Android flutter_tts normal speech rate is ~0.5 on its 0.0..1.0 scale.
  Future<void> speakNormal(String text) async {
    await _speakWithRate(text, 0.50);
  }

  /// Speaks Spanish text at Slow (0.75x) learner articulation speed.
  Future<void> speakSlow(String text) async {
    await _speakWithRate(text, 0.36);
  }

  Future<void> _speakWithRate(String text, double rate) async {
    final cleaned = text.trim();
    if (cleaned.isEmpty) return;
    try {
      if (!_initialized) {
        await init(accent: _currentAccent);
      }
      await _tts.stop();
      await _tts.setLanguage(_currentAccent);
      await _tts.setSpeechRate(rate);
      await _tts.speak(cleaned);
    } catch (_) {
      _voiceStatus = TtsVoiceStatus.missingSpanishVoice;
      onStateChanged?.call();
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
      _isSpeaking = false;
      onStateChanged?.call();
    } catch (_) {}
  }

  /// Opens Android's native Text-to-Speech settings so user can download es-ES/es-MX offline voices.
  Future<bool> openSystemTtsSettings() async {
    try {
      final result = await _systemChannel.invokeMethod<bool>('openTtsSettings');
      return result ?? false;
    } catch (_) {
      return false;
    }
  }
}
