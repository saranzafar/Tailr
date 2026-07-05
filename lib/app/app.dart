import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/gen/app_localizations.dart';
import 'app_settings.dart';
import 'router.dart';
import 'theme.dart';

class TailrApp extends ConsumerWidget {
  const TailrApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Tailr',
      routerConfig: router,
      theme: buildAppTheme(settings.locale),
      locale: settings.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
