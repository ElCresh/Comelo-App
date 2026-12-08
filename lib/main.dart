import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'app.dart';
import 'invite/invite_links.dart';
import 'notifications/notification_scheduler.dart';
import 'providers.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // The time zones of the accounts, for the dates of the pantry.
  tz.initializeTimeZones();
  final container = ProviderContainer();
  unawaited(container.read(sessionProvider.notifier).restore());
  // Early, so the link that opened the app is not missed.
  listenToInviteLinks(container, AppLinks().uriLinkStream);
  // Also early, for the notification whose tap opened the app.
  startNotifications(container);
  runApp(
    UncontrolledProviderScope(container: container, child: const ComeloApp()),
  );
}
