import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../features/verification/domain/verification_models.dart';
import '../localization/app_language.dart';
import '../localization/app_strings.dart';

enum AudioPlaybackState {
  idle,
  playing,
  paused,
  completed,
  error,
}

class AudioServiceStatus {
  const AudioServiceStatus({
    this.playbackState = AudioPlaybackState.idle,
    this.activeLanguage = AppLanguage.english,
    this.usedFallbackVoice = false,
    this.noticeMessage,
  });

  final AudioPlaybackState playbackState;
  final AppLanguage activeLanguage;
  final bool usedFallbackVoice;
  final String? noticeMessage;

  AudioServiceStatus copyWith({
    AudioPlaybackState? playbackState,
    AppLanguage? activeLanguage,
    bool? usedFallbackVoice,
    String? noticeMessage,
    bool clearNotice = false,
  }) {
    return AudioServiceStatus(
      playbackState: playbackState ?? this.playbackState,
      activeLanguage: activeLanguage ?? this.activeLanguage,
      usedFallbackVoice: usedFallbackVoice ?? this.usedFallbackVoice,
      noticeMessage: clearNotice ? null : (noticeMessage ?? this.noticeMessage),
    );
  }
}

/// Abstract TTS engine wrapper enabling deterministic unit testing without
/// native Android/iOS TTS platform channels.
abstract class TtsEngine {
  Future<void> configure({
    required VoidCallback onStart,
    required VoidCallback onComplete,
    required VoidCallback onPause,
    required VoidCallback onCancel,
    required void Function(String message) onError,
  });

  Future<bool> isLanguageAvailable(String locale);
  Future<void> setLanguage(String locale);
  Future<void> setSpeechRate(double rate);
  Future<void> setPitch(double pitch);
  Future<void> setVolume(double volume);
  Future<void> speak(String text);
  Future<bool> pause();
  Future<void> stop();
}

class FlutterTtsEngine implements TtsEngine {
  FlutterTtsEngine([FlutterTts? tts]) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;

  @override
  Future<void> configure({
    required VoidCallback onStart,
    required VoidCallback onComplete,
    required VoidCallback onPause,
    required VoidCallback onCancel,
    required void Function(String message) onError,
  }) async {
    _tts.setStartHandler(onStart);
    _tts.setCompletionHandler(onComplete);
    _tts.setPauseHandler(onPause);
    _tts.setCancelHandler(onCancel);
    _tts.setErrorHandler((msg) => onError(msg?.toString() ?? 'TTS error'));
    try {
      await _tts.awaitSpeakCompletion(false);
    } catch (_) {}
  }

  @override
  Future<bool> isLanguageAvailable(String locale) async {
    try {
      final result = await _tts.isLanguageAvailable(locale);
      if (result is bool) return result;
      if (result is num) return result > 0;
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> setLanguage(String locale) async {
    await _tts.setLanguage(locale);
  }

  @override
  Future<void> setSpeechRate(double rate) async {
    await _tts.setSpeechRate(rate);
  }

  @override
  Future<void> setPitch(double pitch) async {
    await _tts.setPitch(pitch);
  }

  @override
  Future<void> setVolume(double volume) async {
    await _tts.setVolume(volume);
  }

  @override
  Future<void> speak(String text) async {
    await _tts.speak(text);
  }

  @override
  Future<bool> pause() async {
    try {
      final result = await _tts.pause();
      if (result is int) return result == 1;
      if (result is bool) return result;
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> stop() async {
    await _tts.stop();
  }
}

/// Offline-first multilingual Text-to-Speech controller supporting
/// Play, Pause, Stop, Replay, and graceful fallback when a device voice
/// pack for Hindi or Marathi is not installed.
class TtsAudioService {
  TtsAudioService({TtsEngine? engine}) : _engine = engine ?? FlutterTtsEngine();

  final TtsEngine _engine;
  final ValueNotifier<AudioServiceStatus> statusNotifier =
      ValueNotifier<AudioServiceStatus>(const AudioServiceStatus());

  bool _configured = false;
  bool _disposed = false;
  String _lastText = '';
  AppLanguage _lastLanguage = AppLanguage.english;
  String _lastEffectiveLocale = AppLanguage.english.ttsLocale;

  AudioServiceStatus get status => statusNotifier.value;

  Future<void> _ensureConfigured() async {
    if (_configured || _disposed) return;
    await _engine.configure(
      onStart: () => _emit(
        status.copyWith(playbackState: AudioPlaybackState.playing),
      ),
      onComplete: () => _emit(
        status.copyWith(playbackState: AudioPlaybackState.completed),
      ),
      onPause: () => _emit(
        status.copyWith(playbackState: AudioPlaybackState.paused),
      ),
      onCancel: () => _emit(
        status.copyWith(playbackState: AudioPlaybackState.idle),
      ),
      onError: (msg) => _emit(
        status.copyWith(
          playbackState: AudioPlaybackState.error,
          noticeMessage: msg,
        ),
      ),
    );
    try {
      await _engine.setSpeechRate(0.46);
      await _engine.setPitch(1.0);
      await _engine.setVolume(1.0);
    } catch (_) {
      // Non-fatal parameter customization errors on some OEM TTS engines.
    }
    _configured = true;
  }

  void _emit(AudioServiceStatus next) {
    if (!_disposed) {
      statusNotifier.value = next;
    }
  }

  /// Checks whether [language]'s offline voice is available on device and
  /// returns the best usable locale tag.
  Future<({String locale, bool usedFallback, AppLanguage effectiveLanguage})>
      resolveVoiceLocale(AppLanguage language) async {
    await _ensureConfigured();

    final exact = language.ttsLocale;
    if (await _engine.isLanguageAvailable(exact)) {
      return (locale: exact, usedFallback: false, effectiveLanguage: language);
    }

    if (await _engine.isLanguageAvailable(language.code)) {
      return (
        locale: language.code,
        usedFallback: false,
        effectiveLanguage: language,
      );
    }

    // Graceful fallback when regional offline voice pack is missing.
    if (language != AppLanguage.english) {
      if (await _engine.isLanguageAvailable(AppLanguage.english.ttsLocale)) {
        return (
          locale: AppLanguage.english.ttsLocale,
          usedFallback: true,
          effectiveLanguage: AppLanguage.english,
        );
      }
      if (await _engine.isLanguageAvailable(AppLanguage.english.code)) {
        return (
          locale: AppLanguage.english.code,
          usedFallback: true,
          effectiveLanguage: AppLanguage.english,
        );
      }
    }

    return (
      locale: exact,
      usedFallback: language != AppLanguage.english,
      effectiveLanguage: AppLanguage.english,
    );
  }

  /// Builds a clear spoken announcement containing verdict, medicine name,
  /// batch number, result meaning, and role-appropriate next steps.
  static String buildVerificationSpeech({
    required MedicineVerificationResult result,
    required AppStrings strings,
    required GuidanceRole role,
  }) {
    final medName = result.query.medicineName.trim().isNotEmpty
        ? result.query.medicineName.trim()
        : (result.primaryCandidate?.record.medicineName ?? '');
    final batch = result.query.batchNumber.trim().toUpperCase();

    final intro = switch (strings.language) {
      AppLanguage.english =>
        '${strings.statusLabel(result.status)}. '
            '${medName.isNotEmpty ? 'Medicine: $medName. ' : ''}'
            'Batch number: $batch. ',
      AppLanguage.hindi =>
        '${strings.statusLabel(result.status)}। '
            '${medName.isNotEmpty ? 'दवा: $medName। ' : ''}'
            'बैच नंबर: $batch। ',
      AppLanguage.marathi =>
        '${strings.statusLabel(result.status)}. '
            '${medName.isNotEmpty ? 'औषध: $medName. ' : ''}'
            'बॅच नंबर: $batch. ',
    };

    final meaning = strings.resultSummaryGuidance(
      result.status,
      isSample: result.isSampleDataset,
    );

    final steps = strings.roleSpecificSteps(result.status, role);
    final nextStepPrefix = switch (strings.language) {
      AppLanguage.english => ' Next steps for ${strings.roleLabel(role)}: ',
      AppLanguage.hindi => ' ${strings.roleLabel(role)} के लिए अगले कदम: ',
      AppLanguage.marathi => ' ${strings.roleLabel(role)} साठी पुढील पायऱ्या: ',
    };

    return '$intro$meaning$nextStepPrefix${steps.join(' ')}';
  }

  Future<void> play({
    required String text,
    required AppLanguage language,
    String? fallbackText,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _disposed) return;

    await _ensureConfigured();
    await _engine.stop();

    final resolved = await resolveVoiceLocale(language);
    final spokenText =
        (resolved.usedFallback && fallbackText != null && fallbackText.isNotEmpty)
            ? fallbackText.trim()
            : trimmed;

    String? notice;
    if (resolved.usedFallback) {
      final strings = AppStrings.forLanguage(language);
      notice = strings.voiceUnavailableNotice(
        language,
        resolved.effectiveLanguage,
      );
    }

    _lastText = spokenText;
    _lastLanguage = language;
    _lastEffectiveLocale = resolved.locale;

    try {
      await _engine.setLanguage(resolved.locale);
      _emit(
        AudioServiceStatus(
          playbackState: AudioPlaybackState.playing,
          activeLanguage: resolved.effectiveLanguage,
          usedFallbackVoice: resolved.usedFallback,
          noticeMessage: notice,
        ),
      );
      await _engine.speak(spokenText);
    } catch (e) {
      final strings = AppStrings.forLanguage(language);
      _emit(
        AudioServiceStatus(
          playbackState: AudioPlaybackState.error,
          activeLanguage: resolved.effectiveLanguage,
          usedFallbackVoice: resolved.usedFallback,
          noticeMessage: strings.voicePlaybackErrorNotice('$e'),
        ),
      );
    }
  }

  Future<void> pause() async {
    if (_disposed) return;
    if (status.playbackState != AudioPlaybackState.playing) return;

    final paused = await _engine.pause();
    if (paused) {
      _emit(status.copyWith(playbackState: AudioPlaybackState.paused));
    } else {
      // Some older Android TTS engines lack native pause; stop cleanly instead.
      await _engine.stop();
      final strings = AppStrings.forLanguage(_lastLanguage);
      _emit(
        status.copyWith(
          playbackState: AudioPlaybackState.idle,
          noticeMessage: strings.voicePauseUnsupportedNotice,
        ),
      );
    }
  }

  Future<void> stop() async {
    if (_disposed) return;
    await _engine.stop();
    _emit(status.copyWith(playbackState: AudioPlaybackState.idle));
  }

  Future<void> replay() async {
    if (_disposed || _lastText.isEmpty) return;
    await _ensureConfigured();
    await _engine.stop();
    try {
      await _engine.setLanguage(_lastEffectiveLocale);
      _emit(
        status.copyWith(
          playbackState: AudioPlaybackState.playing,
          activeLanguage: status.activeLanguage,
        ),
      );
      await _engine.speak(_lastText);
    } catch (_) {
      await play(text: _lastText, language: _lastLanguage);
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    try {
      await _engine.stop();
    } catch (_) {}
    statusNotifier.dispose();
  }
}

final ttsAudioServiceProvider = Provider<TtsAudioService>((ref) {
  final service = TtsAudioService();
  ref.onDispose(service.dispose);
  return service;
});
