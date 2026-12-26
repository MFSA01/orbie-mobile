import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Settings {
  const Settings({this.locale = const Locale('id'), this.reduceMotion = false});

  final Locale locale;
  final bool reduceMotion;
}

class SettingsNotifier extends Notifier<Settings> {
  @override
  Settings build() => const Settings();

  void setLanguage(String code) =>
      state = Settings(locale: Locale(code), reduceMotion: state.reduceMotion);

  void toggleReduceMotion() =>
      state = Settings(locale: state.locale, reduceMotion: !state.reduceMotion);
}

final settingsProvider = NotifierProvider<SettingsNotifier, Settings>(
  SettingsNotifier.new,
);
