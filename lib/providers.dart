// The objects the app is made of, and how they depend on each other.

import 'dart:async';
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'account/session.dart';
import 'account/token_store.dart';
import 'api/account_api.dart';
import 'api/api_client.dart';
import 'api/household_api.dart';
import 'api/product_lookup_api.dart';
import 'config/server.dart';
import 'data/database.dart';
import 'data/pantry_store.dart';
import 'notifications/notification_scheduler.dart';
import 'platform/test_lab.dart';
import 'sync/engine/sync_api.dart';
import 'sync/engine/sync_engine.dart';
import 'sync/engine/sync_scheduler.dart';

/// The language the API answers in: Italian on an Italian device, else
/// English.
String apiLanguageFor(Locale locale) =>
    locale.languageCode == 'it' ? 'it' : 'en';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
});

/// The time now; replaced in tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final pantryStoreProvider = Provider<PantryStore>(
  (ref) => PantryStore(ref.watch(databaseProvider)),
);

final tokenStoreProvider = Provider<TokenStore>((ref) => SecureTokenStore());

final apiProvider = Provider((ref) {
  final tokens = ref.watch(tokenStoreProvider);
  return buildApi(
    server: comeloServer,
    token: tokens.read,
    languageCode: () => apiLanguageFor(PlatformDispatcher.instance.locale),
  );
});

final accountApiProvider = Provider<AccountApi>(
  (ref) => GeneratedAccountApi(ref.watch(apiProvider)),
);

final householdApiProvider = Provider<HouseholdApi>(
  (ref) => GeneratedHouseholdApi(ref.watch(apiProvider)),
);

/// The data of Open Food Facts, by barcode and by name; online only.
final productLookupApiProvider = Provider<ProductLookupApi>(
  (ref) => GeneratedProductLookupApi(ref.watch(apiProvider)),
);

final syncEngineProvider = Provider<SyncEngine>((ref) {
  final engine = SyncEngine(
    store: ref.watch(pantryStoreProvider),
    api: GeneratedSyncApi(ref.watch(apiProvider)),
  );
  ref.onDispose(() => unawaited(engine.dispose()));
  return engine;
});

/// Every result of a household sync, for the screens to react to.
final _syncResultsControllerProvider =
    Provider<StreamController<HouseholdSyncResult>>((ref) {
      final controller = StreamController<HouseholdSyncResult>.broadcast();
      ref.onDispose(controller.close);
      return controller;
    });

final syncResultsProvider = StreamProvider<HouseholdSyncResult>(
  (ref) => ref.watch(_syncResultsControllerProvider).stream,
);

/// Reports a result to the screens, as if a sync had ended with it: the
/// session tells this way of the households removed while the app was
/// closed. A household gone is also kept in [householdGoneNoticesProvider]
/// until the home screen tells it.
final reportSyncResultProvider = Provider<void Function(HouseholdSyncResult)>((
  ref,
) {
  final results = ref.watch(_syncResultsControllerProvider);
  return (result) {
    if (result is SyncHouseholdGone) {
      ref
          .read(lastSyncResultsProvider.notifier)
          .record(result.householdId, result);
      ref.read(householdGoneNoticesProvider.notifier).add(result);
    }
    if (!results.isClosed) results.add(result);
  };
});

/// The households gone that the home screen has not told yet. They wait
/// here while no home screen is shown, as when signing in again stores
/// the households before the session is signed in. A household is told
/// once, also when both a refresh and a sync find it gone, until it comes
/// back.
class HouseholdGoneNotices extends Notifier<List<SyncHouseholdGone>> {
  /// The households told or waiting to be.
  final _told = <String>{};

  @override
  List<SyncHouseholdGone> build() => const [];

  void add(SyncHouseholdGone gone) {
    if (!_told.add(gone.householdId)) return;
    state = [...state, gone];
  }

  /// The notices waiting, which are no longer kept.
  List<SyncHouseholdGone> take() {
    final waiting = state;
    if (waiting.isNotEmpty) state = const [];
    return waiting;
  }

  /// The person left or deleted [householdId] on this device: a sync that
  /// finds it gone does not tell it.
  void leftHere(String householdId) {
    _told.add(householdId);
    if (state.any((gone) => gone.householdId == householdId)) {
      state = [
        for (final gone in state)
          if (gone.householdId != householdId) gone,
      ];
    }
  }

  /// [householdIds] are households of the person again: if they go away
  /// once more, that is told.
  void stillMember(Iterable<String> householdIds) =>
      _told.removeAll(householdIds);

  /// Forgets everything, when the person signs out.
  void clear() {
    _told.clear();
    state = const [];
  }
}

final householdGoneNoticesProvider =
    NotifierProvider<HouseholdGoneNotices, List<SyncHouseholdGone>>(
      HouseholdGoneNotices.new,
    );

/// The result of the last sync of each household while the app runs; a
/// household gone has none.
class LastSyncResults extends Notifier<Map<String, HouseholdSyncResult>> {
  @override
  Map<String, HouseholdSyncResult> build() => const {};

  void record(String householdId, HouseholdSyncResult result) {
    state = {
      for (final entry in state.entries)
        if (entry.key != householdId) entry.key: entry.value,
      if (result is! SyncHouseholdGone) householdId: result,
    };
  }
}

final lastSyncResultsProvider =
    NotifierProvider<LastSyncResults, Map<String, HouseholdSyncResult>>(
      LastSyncResults.new,
    );

final syncSchedulerProvider = Provider<SyncScheduler>((ref) {
  final store = ref.watch(pantryStoreProvider);
  final report = ref.watch(reportSyncResultProvider);
  final scheduler = SyncScheduler(
    engine: ref.watch(syncEngineProvider),
    households: () async {
      await ref.read(sessionProvider.notifier).ensureAccountData();
      return [
        for (final household in await store.watchHouseholds().first)
          household.id,
      ];
    },
    onResult: (householdId, result) {
      ref.read(lastSyncResultsProvider.notifier).record(householdId, result);
      if (result is SyncSignedOut) {
        ref.read(sessionProvider.notifier).onUnauthenticated();
      }
      report(result);
    },
  );
  ref.onDispose(scheduler.stop);
  return scheduler;
});

final sessionProvider = NotifierProvider<SessionController, SessionState>(
  SessionController.new,
);

/// What the server tells about itself. Fetched once, and again only after
/// a failed request, when the screens that need it ask (`invalidate`).
final instanceProvider = FutureProvider<InstanceInfo>(
  (ref) => ref.watch(accountApiProvider).instance(),
);

/// Whether this is a test device of the Google Play pre-launch report.
final testLabProvider = FutureProvider<bool>((ref) => isTestLabDevice());

/// Opens the share sheet of the system with [text].
typedef TextSharer = Future<void> Function(String text);

final shareProvider = Provider<TextSharer>(
  (ref) =>
      (text) => SharePlus.instance.share(ShareParams(text: text)),
);

/// Opens a web page outside the app; answers whether it could.
typedef UrlOpener = Future<bool> Function(Uri uri);

final openUrlProvider = Provider<UrlOpener>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

/// The notifications of the system; replaced in tests.
final notificationPlatformProvider = Provider<NotificationPlatform>(
  (ref) => PluginNotificationPlatform(),
);

/// Schedules the morning notifications from what is on the device.
final notificationSchedulerProvider = Provider<NotificationScheduler>((ref) {
  final scheduler = NotificationScheduler(
    platform: ref.watch(notificationPlatformProvider),
    inputs: () => readNotificationInputs(ref),
    clock: ref.watch(clockProvider),
  );
  ref.onDispose(scheduler.dispose);
  return scheduler;
});
