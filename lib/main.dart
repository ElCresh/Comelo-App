import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'app.dart';
import 'providers.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // The time zones of the accounts, for the dates of the pantry.
  tz.initializeTimeZones();
  final container = ProviderContainer();
  unawaited(container.read(sessionProvider.notifier).restore());
  runApp(
    UncontrolledProviderScope(container: container, child: const ComeloApp()),
  );
}
