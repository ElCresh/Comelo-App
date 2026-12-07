import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'providers.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final container = ProviderContainer();
  unawaited(container.read(sessionProvider.notifier).restore());
  runApp(
    UncontrolledProviderScope(container: container, child: const ComeloApp()),
  );
}
