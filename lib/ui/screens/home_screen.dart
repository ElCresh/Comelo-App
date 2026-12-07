import 'dart:async';

import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app.dart';
import '../../data/account_models.dart';
import '../../l10n/app_localizations.dart';
import '../../pantry/pantry_view.dart';
import '../../providers.dart';
import '../../sync/engine/sync_engine.dart';
import '../widgets/pinned_note.dart';
import 'auth/auth_note.dart';
import 'household_picker_screen.dart';
import 'use_soon_screen.dart';

/// The threshold of the shelf until the settings are on the device.
const _defaultThresholdDays = 7;

/// The screen of a signed-in person: the pantry of the active household.
///
/// Every household is synced on a pull and when the app comes back to the
/// foreground; the periodic syncs stop while the app is in the background.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        unawaited(_refresh());
        ref.read(syncSchedulerProvider).start();
      },
      onPause: () => ref.read(syncSchedulerProvider).stop(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// Fetches the households and the settings again (at most every 30 s),
  /// so a household joined or left elsewhere shows, then syncs every
  /// household.
  Future<void> _refresh() async {
    await ref.read(sessionProvider.notifier).refreshAccountData();
    if (!mounted) return;
    await ref.read(syncSchedulerProvider).syncAll();
  }

  void _showGone(SyncHouseholdGone gone) {
    final l10n = AppLocalizations.of(context)!;
    final name = gone.householdName;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          name == null ? l10n.householdGoneUnnamed : l10n.householdGone(name),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(syncResultsProvider, (_, next) {
      final result = next.valueOrNull;
      if (result is SyncHouseholdGone) _showGone(result);
    });
    final active = ref.watch(activeHouseholdProvider);
    return switch (active) {
      AsyncData(value: final HouseholdInfo household) => _Pantry(
        household: household,
        onRefresh: _refresh,
      ),
      AsyncData() => _NoHouseholds(onRefresh: _refresh),
      _ => const LoadingScreen(),
    };
  }
}

/// The use soon screen of [household], with the shown state of the device.
class _Pantry extends ConsumerWidget {
  const _Pantry({required this.household, required this.onRefresh});

  final HouseholdInfo household;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shown = ref.watch(shownStateProvider(household.id)).valueOrNull;
    if (shown == null) return const LoadingScreen();
    final settings = ref.watch(settingsProvider).valueOrNull;
    final households = ref.watch(householdsProvider).valueOrNull ?? const [];
    final utcNow = ref.watch(clockProvider)().toUtc();
    final now = settings == null
        ? utcNow.toLocal()
        : nowIn(settings.timezone, utcNow);
    final (:places, :items) = pantryView(shown);
    return UseSoonScreen(
      places: places,
      items: items,
      now: now,
      thresholdDays: settings?.showcaseThresholdDays ?? _defaultThresholdDays,
      onRefresh: onRefresh,
      barAction: households.length > 1 ? const _PickerButton() : null,
    );
  }
}

/// Opens the household picker from the title bar.
class _PickerButton extends StatelessWidget {
  const _PickerButton();

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: AppLocalizations.of(context)!.changeHousehold,
    color: ComeloColors.cream,
    icon: const Icon(Icons.home_outlined),
    onPressed: () => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const HouseholdPickerScreen()),
    ),
  );
}

/// Shown while the person belongs to no household.
class _NoHouseholds extends StatelessWidget {
  const _NoHouseholds({required this.onRefresh});

  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AuthNote(
      centered: true,
      onRefresh: onRefresh,
      children: [NoteTitle(l10n.noHouseholds), NoteLead(l10n.noHouseholdsLead)],
    );
  }
}
