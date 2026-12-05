import 'package:flutter/material.dart';

import 'l10n/app_localizations.dart';
import 'prototype/mock_pantry.dart';
import 'ui/screens/use_soon_screen.dart';
import 'ui/theme/entro_theme.dart';

void main() {
  runApp(const EntroApp());
}

class EntroApp extends StatelessWidget {
  const EntroApp({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return MaterialApp(
      title: 'Entro',
      theme: entroTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      // English first: it is the fallback for unsupported locales.
      supportedLocales: const [Locale('en'), Locale('it')],
      home: UseSoonScreen(places: mockPlaces, items: mockItems(now), now: now),
    );
  }
}
