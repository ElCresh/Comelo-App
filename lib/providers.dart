// The objects the app is made of, and how they depend on each other.

import 'dart:async';
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'account/session.dart';
import 'account/token_store.dart';
import 'api/account_api.dart';
import 'api/api_client.dart';
import 'api/product_lookup_api.dart';
import 'config/server.dart';
import 'data/database.dart';
import 'data/pantry_store.dart';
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

/// The data of Open Food Facts, by barcode and by name; online only.
final productLookupApiProvider = Provider<ProductLookupApi>(
  (ref) => GeneratedProductLookupApi(ref.watch(apiProvider)),
);

final syncEngineProvider = Provider<SyncEngine>(
  (ref) => SyncEngine(
    store: ref.watch(pantryStoreProvider),
    api: GeneratedSyncApi(ref.watch(apiProvider)),
  ),
);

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
/// closed.
final reportSyncResultProvider = Provider<void Function(HouseholdSyncResult)>((
  ref,
) {
  final results = ref.watch(_syncResultsControllerProvider);
  return (result) {
    if (result is SyncHouseholdGone) {
      ref
          .read(lastSyncResultsProvider.notifier)
          .record(result.householdId, result);
    }
    if (!results.isClosed) results.add(result);
  };
});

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

/// Opens a web page outside the app; answers whether it could.
typedef UrlOpener = Future<bool> Function(Uri uri);

final openUrlProvider = Provider<UrlOpener>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);
