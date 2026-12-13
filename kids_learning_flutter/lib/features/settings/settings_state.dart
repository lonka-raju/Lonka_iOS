import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/models/app_language.dart';
import '../../core/storage/prefs.dart';
import '../../core/ui.dart';

class SettingsState {
  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.lang = AppLang.en,
    this.voiceOn = true,
    this.speed = defaultSpeed,
    this.pitch = defaultPitch,
    this.sfxOn = true,
    this.reduceMotion = false,
    this.parentGate = true,
  });

  /// Kid-friendly default: noticeably slower than normal (0.5).
  static const defaultSpeed = 0.35;
  static const defaultPitch = 1.1;

  final ThemeMode themeMode;
  final AppLang lang;
  final bool voiceOn;
  final double speed;
  final double pitch;
  final bool sfxOn;
  final bool reduceMotion;
  final bool parentGate;

  SettingsState copyWith({
    ThemeMode? themeMode,
    AppLang? lang,
    bool? voiceOn,
    double? speed,
    double? pitch,
    bool? sfxOn,
    bool? reduceMotion,
    bool? parentGate,
  }) =>
      SettingsState(
        themeMode: themeMode ?? this.themeMode,
        lang: lang ?? this.lang,
        voiceOn: voiceOn ?? this.voiceOn,
        speed: speed ?? this.speed,
        pitch: pitch ?? this.pitch,
        sfxOn: sfxOn ?? this.sfxOn,
        reduceMotion: reduceMotion ?? this.reduceMotion,
        parentGate: parentGate ?? this.parentGate,
      );
}

class SettingsNotifier extends Notifier<SettingsState> {
  static const _kTheme = 'settings.theme';
  static const _kLang = 'settings.lang';
  static const _kVoice = 'settings.voiceOn';
  static const _kSpeed = 'settings.speed';
  static const _kPitch = 'settings.pitch';
  static const _kSfx = 'settings.sfxOn';
  static const _kReduce = 'settings.reduceMotion';
  static const _kGate = 'settings.parentGate';

  late SharedPreferences _prefs;

  @override
  SettingsState build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    final themeName = _prefs.getString(_kTheme);
    return SettingsState(
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == themeName,
        orElse: () => ThemeMode.system,
      ),
      lang: AppLang.fromCode(_prefs.getString(_kLang)),
      voiceOn: _prefs.getBool(_kVoice) ?? true,
      speed: (_prefs.getDouble(_kSpeed) ?? SettingsState.defaultSpeed)
          .clamp(0.1, 0.9),
      pitch: (_prefs.getDouble(_kPitch) ?? SettingsState.defaultPitch)
          .clamp(0.6, 1.6),
      sfxOn: _prefs.getBool(_kSfx) ?? true,
      reduceMotion: _prefs.getBool(_kReduce) ?? false,
      parentGate: _prefs.getBool(_kGate) ?? true,
    );
  }

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
    _prefs.setString(_kTheme, mode.name);
  }

  void setLang(AppLang lang) {
    state = state.copyWith(lang: lang);
    _prefs.setString(_kLang, lang.code);
  }

  void setVoiceOn(bool on) {
    state = state.copyWith(voiceOn: on);
    _prefs.setBool(_kVoice, on);
  }

  void setSpeed(double v) {
    state = state.copyWith(speed: v);
    _prefs.setDouble(_kSpeed, v);
  }

  void setPitch(double v) {
    state = state.copyWith(pitch: v);
    _prefs.setDouble(_kPitch, v);
  }

  void setSfxOn(bool on) {
    state = state.copyWith(sfxOn: on);
    _prefs.setBool(_kSfx, on);
  }

  void setReduceMotion(bool on) {
    state = state.copyWith(reduceMotion: on);
    _prefs.setBool(_kReduce, on);
  }

  void setParentGate(bool on) {
    state = state.copyWith(parentGate: on);
    _prefs.setBool(_kGate, on);
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, SettingsState>(SettingsNotifier.new);
