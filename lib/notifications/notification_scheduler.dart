// The morning notifications on this device: scheduled again after every
// sync, change of settings or households and return to the foreground;
// cleared when the person signs out. Local only: nothing is pushed by a
// server.

import 'dart:async';
import 'dart:developer' as developer;
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../account/session.dart';
import '../data/account_models.dart';
import '../data/shown_state.dart';
import '../l10n/app_localizations.dart';
import '../pantry/pantry_view.dart';
import '../providers.dart';
import '../sync/engine/sync_engine.dart';
import '../sync/rules/state.dart';
import 'notification_plan.dart';

/// The notifications of the system, as the app uses them.
abstract interface class NotificationPlatform {
  /// Prepares the plugin; [onTap] gets the payload of a notification
  /// tapped while the app runs.
  Future<void> initialize(void Function(String payload) onTap);

  /// The payload of the notification whose tap started the app, if any.
  Future<String?> launchPayload();

  /// Whether the app may post notifications; null when unknown.
  Future<bool?> permitted();

  /// Asks the person to let the app post notifications (Android 13 and
  /// later, iOS); answers whether it may.
  Future<bool?> requestPermission();

  /// Opens the notification settings of the app in the system.
  Future<void> openSettings();

  /// Removes the notifications scheduled and not shown yet; the ones
  /// already in the notification shade stay.
  Future<void> cancelPending();

  /// Removes every notification, also the ones already shown.
  Future<void> cancelAll();

  Future<void> schedule({
    required int id,
    required tz.TZDateTime at,
    required String title,
    required String body,
    required String payload,
    required String channelName,
  });
}

/// The small icon of the notifications, a drawable of the Android app.
const notificationIcon = 'ic_stat_comelo';

const _channelId = 'expiry';

/// [NotificationPlatform] over flutter_local_notifications. A failure of
/// the plugin is logged and read as "unknown".
class PluginNotificationPlatform implements NotificationPlatform {
  final _plugin = FlutterLocalNotificationsPlugin();

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  @override
  Future<void> initialize(void Function(String payload) onTap) async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(notificationIcon),
        // The permission is asked by the app, when the person turns the
        // notifications on.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null) onTap(payload);
      },
    );
  }

  @override
  Future<String?> launchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return details.notificationResponse?.payload;
  }

  @override
  Future<bool?> permitted() async {
    final android = _android;
    if (android != null) return android.areNotificationsEnabled();
    final options = await _ios?.checkPermissions();
    return options?.isEnabled;
  }

  @override
  Future<bool?> requestPermission() async {
    final android = _android;
    if (android != null) return android.requestNotificationsPermission();
    return _ios?.requestPermissions(alert: true, sound: true);
  }

  @override
  Future<void> openSettings() async {
    final android = _android;
    if (android != null) {
      await android.openAppNotificationSettings();
    } else {
      await _ios?.openAppNotificationSettings();
    }
  }

  @override
  Future<void> cancelPending() => _plugin.cancelAllPendingNotifications();

  @override
  Future<void> cancelAll() => _plugin.cancelAll();

  @override
  Future<void> schedule({
    required int id,
    required tz.TZDateTime at,
    required String title,
    required String body,
    required String payload,
    required String channelName,
  }) => _plugin.zonedSchedule(
    id: id,
    scheduledDate: at,
    title: title,
    body: body,
    payload: payload,
    notificationDetails: NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        channelName,
        icon: notificationIcon,
        category: AndroidNotificationCategory.reminder,
      ),
      iOS: const DarwinNotificationDetails(),
    ),
    // No exact alarms: the morning can wait a few minutes.
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
  );
}

/// What the plan is made of: the settings of the account, its households
/// and the shown pantry of each household not muted.
typedef NotificationInputs = ({
  AppSettings settings,
  List<HouseholdInfo> households,
  Map<String, SyncState> shown,
});

/// How long [NotificationScheduler.schedule] waits, so a burst of changes
/// (a sync of every household) schedules once.
const notificationDelay = Duration(seconds: 2);

class NotificationScheduler {
  NotificationScheduler({
    required this.platform,
    required this.inputs,
    required this.clock,
    this.delay = notificationDelay,
  });

  final NotificationPlatform platform;

  /// Null when nobody is signed in or the settings are not on the device.
  final Future<NotificationInputs?> Function() inputs;
  final DateTime Function() clock;
  final Duration delay;

  Timer? _timer;

  /// The work started last; the next one waits for it.
  Future<void> _last = Future.value();

  /// Reschedules after [delay]; calls in the meantime start the wait again.
  void schedule() {
    _timer?.cancel();
    _timer = Timer(delay, () {
      _timer = null;
      unawaited(reschedule());
    });
  }

  /// Replaces the notifications not shown yet with the plan of the next
  /// week (none when the notifications are off or not permitted). The ones
  /// already shown stay; nothing is done when the plan is the one
  /// scheduled last.
  Future<void> reschedule() => _enqueue(_reschedule);

  /// Clears every notification, also the ones shown, after any
  /// rescheduling already started; for signing out.
  Future<void> cancelAll() {
    _timer?.cancel();
    _timer = null;
    return _enqueue(() async {
      _scheduled = null;
      await platform.cancelAll();
    });
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _enqueue(Future<void> Function() work) {
    final next = _last.then((_) => work()).catchError((
      Object error,
      StackTrace stack,
    ) {
      developer.log(
        'The notifications could not be scheduled (${error.runtimeType})',
        name: 'comelo.notifications',
        stackTrace: stack,
      );
    });
    _last = next;
    return next;
  }

  /// The notifications scheduled last, as handed to the platform; null
  /// when unknown (at launch, after a failure or a sign-out).
  List<_Scheduled>? _scheduled;

  Future<void> _reschedule() async {
    final wanted = await _wanted();
    final last = _scheduled;
    if (last != null && listEquals(last, wanted)) return;
    _scheduled = null;
    await platform.cancelPending();
    for (final n in wanted) {
      await platform.schedule(
        id: n.id,
        at: n.at,
        title: n.title,
        body: n.body,
        payload: n.payload,
        channelName: n.channelName,
      );
    }
    _scheduled = wanted;
  }

  Future<List<_Scheduled>> _wanted() async {
    final data = await inputs();
    if (data == null || !data.settings.notificationsEnabled) return const [];
    if (await platform.permitted() == false) return const [];
    final l10n = lookupAppLocalizations(Locale(data.settings.locale));
    final plan = planNotifications(
      shown: data.shown,
      households: data.households,
      settings: data.settings,
      now: tz.TZDateTime.from(clock(), tz.UTC),
    );
    return [
      for (final n in plan)
        (
          id: n.id,
          at: n.at,
          title: n.householdName,
          body: notificationBody(l10n, n.counts),
          payload: n.householdId,
          channelName: l10n.notificationChannelName,
        ),
    ];
  }
}

/// One notification as handed to the platform; records compare by value.
typedef _Scheduled = ({
  int id,
  tz.TZDateTime at,
  String title,
  String body,
  String payload,
  String channelName,
});

/// The inputs of the plan read from the device, for the person signed in.
Future<NotificationInputs?> readNotificationInputs(Ref ref) async {
  if (ref.read(sessionProvider) is! SignedInState) return null;
  final store = ref.read(pantryStoreProvider);
  final settings = await store.watchSettings().first;
  if (settings == null) return null;
  final households = await store.watchHouseholds().first;
  final clock = ref.read(clockProvider);
  final shown = <String, SyncState>{};
  for (final household in households) {
    if (household.notificationsMuted) continue;
    shown[household.id] = await watchShownState(
      store,
      household.id,
      clock: clock,
    ).first;
  }
  return (settings: settings, households: households, shown: shown);
}

/// The preference set once the permission was asked on this device.
const notificationPermissionAskedKey = 'notification_permission_asked';

/// Whether the app may post notifications (null when unknown), checked
/// again when the app comes back to the foreground.
class NotificationPermission extends AsyncNotifier<bool?> {
  @override
  Future<bool?> build() => ref.watch(notificationPlatformProvider).permitted();

  /// Asks the person and remembers that it was asked.
  Future<void> request() async {
    final platform = ref.read(notificationPlatformProvider);
    final store = ref.read(pantryStoreProvider);
    bool? allowed;
    try {
      allowed = await platform.requestPermission();
      await store.setPreference(notificationPermissionAskedKey, '1');
    } catch (e, stack) {
      developer.log(
        'The notification permission could not be asked (${e.runtimeType})',
        name: 'comelo.notifications',
        stackTrace: stack,
      );
    }
    // The notifications are scheduled again when this changes.
    state = AsyncData(allowed ?? await _permitted(platform));
  }

  /// Asks once on this device, if the account has the notifications on.
  Future<void> requestIfNeverAsked() async {
    final store = ref.read(pantryStoreProvider);
    if (await store.preference(notificationPermissionAskedKey) != null) {
      return;
    }
    await request();
  }

  Future<bool?> _permitted(NotificationPlatform platform) async {
    try {
      return await platform.permitted();
    } catch (_) {
      return null;
    }
  }
}

final notificationPermissionProvider =
    AsyncNotifierProvider<NotificationPermission, bool?>(
      NotificationPermission.new,
    );

/// The household of the notification tapped last, until the app shows it.
class NotificationTap extends Notifier<String?> {
  @override
  String? build() => null;

  void open(String householdId) {
    if (householdId == state) {
      ref.notifyListeners();
    } else {
      state = householdId;
    }
  }

  void clear() => state = null;
}

final notificationTapProvider = NotifierProvider<NotificationTap, String?>(
  NotificationTap.new,
);

/// Starts the notifications of the app in [container]: the plugin, the
/// tap that opened the app, the permission asked at launch when it never
/// was, and the rescheduling. Answers a function that stops listening.
VoidCallback startNotifications(ProviderContainer container) {
  final platform = container.read(notificationPlatformProvider);
  final scheduler = container.read(notificationSchedulerProvider);
  void openTapped(String payload) =>
      container.read(notificationTapProvider.notifier).open(payload);

  unawaited(
    () async {
      await platform.initialize(openTapped);
      final launch = await platform.launchPayload();
      if (launch != null) openTapped(launch);
    }().catchError((Object e, StackTrace stack) {
      developer.log(
        'The notifications could not be started (${e.runtimeType})',
        name: 'comelo.notifications',
        stackTrace: stack,
      );
    }),
  );

  bool signedIn() => container.read(sessionProvider) is SignedInState;
  void reschedule() {
    if (signedIn()) scheduler.schedule();
  }

  var askedAtLaunch = false;
  void askAtLaunch(AppSettings? settings) {
    if (askedAtLaunch || !signedIn()) return;
    if (settings == null || !settings.notificationsEnabled) return;
    askedAtLaunch = true;
    unawaited(
      container
          .read(notificationPermissionProvider.notifier)
          .requestIfNeverAsked(),
    );
  }

  final subscriptions = <ProviderSubscription<Object?>>[
    container.listen<SessionState>(sessionProvider, (previous, next) {
      if (previous is SignedInState && next is SignedOutState) {
        unawaited(scheduler.cancelAll());
      } else if (next is SignedInState && previous is! SignedInState) {
        scheduler.schedule();
        askAtLaunch(container.read(settingsProvider).valueOrNull);
      }
    }, fireImmediately: true),
    container.listen<AsyncValue<AppSettings?>>(settingsProvider, (_, next) {
      askAtLaunch(next.valueOrNull);
      reschedule();
    }),
    container.listen<AsyncValue<List<HouseholdInfo>>>(
      householdsProvider,
      (_, _) => reschedule(),
    ),
    container.listen<AsyncValue<bool?>>(
      notificationPermissionProvider,
      (_, _) => reschedule(),
    ),
    container.listen<AsyncValue<HouseholdSyncResult>>(
      syncResultsProvider,
      (_, _) => reschedule(),
    ),
  ];
  final lifecycle = AppLifecycleListener(
    onResume: () {
      // The person may have changed the permission in the system settings.
      container.invalidate(notificationPermissionProvider);
      reschedule();
    },
  );
  return () {
    for (final subscription in subscriptions) {
      subscription.close();
    }
    lifecycle.dispose();
  };
}
