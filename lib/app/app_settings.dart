import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  final Locale locale;
  final bool onboarded;
  const AppSettings({required this.locale, required this.onboarded});
}

class AppSettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final prefs = ref.watch(sharedPrefsProvider);
    return AppSettings(
      locale: Locale(prefs.getString('locale') ?? 'en'),
      onboarded: prefs.getBool('onboarded') ?? false,
    );
  }

  Future<void> setLocale(Locale l) async {
    await ref.read(sharedPrefsProvider).setString('locale', l.languageCode);
    state = AppSettings(locale: l, onboarded: state.onboarded);
  }

  Future<void> completeOnboarding() async {
    await ref.read(sharedPrefsProvider).setBool('onboarded', true);
    state = AppSettings(locale: state.locale, onboarded: true);
  }
}

final appSettingsProvider =
    NotifierProvider<AppSettingsController, AppSettings>(
      AppSettingsController.new,
    );

final sharedPrefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('override in main'),
);
