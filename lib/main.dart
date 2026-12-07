import 'package:flutter/material.dart';

import 'l10n/app_localizations.dart';
import 'prototype/mock_pantry.dart';
import 'ui/screens/use_soon_screen.dart';
import 'ui/theme/comelo_theme.dart';

void main() {
  runApp(const ComeloApp());
}

class ComeloApp extends StatelessWidget {
  const ComeloApp({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return MaterialApp(
      title: 'Comelo',
      theme: comeloTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      // English first: it is the fallback for unsupported locales.
      supportedLocales: const [Locale('en'), Locale('it')],
      home: UseSoonScreen(places: mockPlaces, items: mockItems(now), now: now),
    );
  }
}
