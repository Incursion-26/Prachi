import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'app_strings.dart';

/// Supported offline UI and Text-to-Speech languages in MediGuard.
enum AppLanguage {
  english('en', 'en-IN', 'English', 'English'),
  hindi('hi', 'hi-IN', 'Hindi', 'हिंदी'),
  marathi('mr', 'mr-IN', 'Marathi', 'मराठी');

  const AppLanguage(
    this.code,
    this.ttsLocale,
    this.englishName,
    this.nativeName,
  );

  final String code;
  final String ttsLocale;
  final String englishName;
  final String nativeName;

  static AppLanguage fromCode(String? code) {
    final normalized = (code ?? '').trim().toLowerCase();
    for (final lang in AppLanguage.values) {
      if (lang.code == normalized) return lang;
    }
    return AppLanguage.english;
  }
}

/// Tailors result explanations and next-step guidance to the reader's role.
enum GuidanceRole {
  pharmacist('pharmacist'),
  ashaWorker('asha_worker'),
  shopkeeper('shopkeeper');

  const GuidanceRole(this.id);

  final String id;

  static GuidanceRole fromId(String? id) {
    final normalized = (id ?? '').trim().toLowerCase();
    for (final role in GuidanceRole.values) {
      if (role.id == normalized) return role;
    }
    return GuidanceRole.shopkeeper;
  }
}

/// Persistence interface for language, guidance role, and audio preferences.
abstract class PreferencesStorage {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}

class SecurePreferencesStorage implements PreferencesStorage {
  SecurePreferencesStorage([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);
}

final preferencesStorageProvider = Provider<PreferencesStorage>((ref) {
  return SecurePreferencesStorage();
});

class AppLanguageNotifier extends Notifier<AppLanguage> {
  AppLanguageNotifier([this._initial = AppLanguage.english]);

  static const String storageKey = 'mediguard_app_language';
  final AppLanguage _initial;

  @override
  AppLanguage build() {
    _load();
    return _initial;
  }

  Future<void> _load() async {
    try {
      final saved = await ref.read(preferencesStorageProvider).read(storageKey);
      if (saved != null) {
        state = AppLanguage.fromCode(saved);
      }
    } catch (_) {
      // Keep default English cleanly if secure storage is unavailable.
    }
  }

  Future<void> setLanguage(AppLanguage language) async {
    state = language;
    await ref.read(preferencesStorageProvider).write(storageKey, language.code);
  }
}

final appLanguageProvider = NotifierProvider<AppLanguageNotifier, AppLanguage>(
  AppLanguageNotifier.new,
);

class GuidanceRoleNotifier extends Notifier<GuidanceRole> {
  static const String storageKey = 'mediguard_guidance_role';

  @override
  GuidanceRole build() {
    _load();
    return GuidanceRole.shopkeeper;
  }

  Future<void> _load() async {
    try {
      final saved = await ref.read(preferencesStorageProvider).read(storageKey);
      if (saved != null) {
        state = GuidanceRole.fromId(saved);
      }
    } catch (_) {
      // Keep default role cleanly if storage is unavailable.
    }
  }

  Future<void> setRole(GuidanceRole role) async {
    state = role;
    await ref.read(preferencesStorageProvider).write(storageKey, role.id);
  }
}

final guidanceRoleProvider =
    NotifierProvider<GuidanceRoleNotifier, GuidanceRole>(
  GuidanceRoleNotifier.new,
);

class AutoReadAudioNotifier extends Notifier<bool> {
  static const String storageKey = 'mediguard_auto_read_audio';

  @override
  bool build() {
    _load();
    return true;
  }

  Future<void> _load() async {
    try {
      final saved = await ref.read(preferencesStorageProvider).read(storageKey);
      if (saved != null) {
        state = saved == 'true';
      }
    } catch (_) {
      // Default to enabled cleanly.
    }
  }

  Future<void> setEnabled(bool enabled) async {
    state = enabled;
    await ref
        .read(preferencesStorageProvider)
        .write(storageKey, enabled ? 'true' : 'false');
  }
}

final autoReadAudioProvider = NotifierProvider<AutoReadAudioNotifier, bool>(
  AutoReadAudioNotifier.new,
);

final appStringsProvider = Provider<AppStrings>((ref) {
  return AppStrings.forLanguage(ref.watch(appLanguageProvider));
});
