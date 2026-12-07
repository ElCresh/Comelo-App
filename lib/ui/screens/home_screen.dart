import 'dart:async';

import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app.dart';
import '../../data/account_models.dart';
import '../../l10n/app_localizations.dart';
import '../../pantry/notices.dart';
import '../../pantry/pantry_view.dart';
import '../../providers.dart';
import '../../sync/engine/sync_engine.dart';
import '../../sync/rules/state.dart';
import '../theme/comelo_theme.dart';
import '../widgets/item_sheet.dart';
import '../widgets/paper_sheet.dart';
import '../widgets/pinned_note.dart';
import '../widgets/sync_status.dart';
import 'add/add_product_screen.dart';
import 'auth/auth_note.dart';
import 'edit_item_sheet.dart';
import 'household_picker_screen.dart';
import 'settings/households_section.dart';
import 'settings/settings_page.dart';
import 'settings/settings_screen.dart';
import 'use_soon_screen.dart';

/// The screen of a signed-in person: the pantry of the active household.
///
/// Every household is synced on a pull and when the app comes back to the
/// foreground; the periodic syncs stop while the app is in the background.
/// The operations of this phone that the server reduced or rejected are
/// told in a snack bar.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final AppLifecycleListener _lifecycle;
  late final StreamSubscription<List<OperationOutcome>> _outcomes;

  @override
  void initState() {
    super.initState();
    _outcomes = ref.read(syncEngineProvider).outcomes.listen(_showNotices);
    // Also the notices that came before this screen was shown.
    ref.listenManual(householdGoneNoticesProvider, (_, waiting) {
      if (waiting.isNotEmpty) scheduleMicrotask(_showGone);
    }, fireImmediately: true);
    _lifecycle = AppLifecycleListener(
      onResume: () {
        // The midnight timer does not count the time asleep: read the time
        // again, which also arms the timer from now.
        ref.invalidate(accountNowProvider);
        unawaited(_refresh());
        ref.read(syncSchedulerProvider).start();
      },
      onPause: () => ref.read(syncSchedulerProvider).stop(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    unawaited(_outcomes.cancel());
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

  /// Tells the reduced and rejected outcomes of one answered request in one
  /// snack bar. The engine sends only the queue of this phone, so every
  /// outcome is of an operation made here, also before a restart.
  void _showNotices(List<OperationOutcome> outcomes) {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final notices = <String>{
      for (final outcome in outcomes) ?noticeFor(l10n, outcome),
    };
    if (notices.isEmpty) return;
    ScaffoldMessenger.maybeOf(
      context,
    )?.showSnackBar(SnackBar(content: Text(notices.join('\n'))));
  }

  /// Tells the households gone not told yet, one snack bar each.
  void _showGone() {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    for (final gone in ref.read(householdGoneNoticesProvider.notifier).take()) {
      final name = gone.householdName;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            name == null ? l10n.householdGoneUnnamed : l10n.householdGone(name),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = ref.watch(activeHouseholdProvider);
    return switch (active) {
      AsyncData(value: final HouseholdInfo household) => _Pantry(
        household: household,
        onRefresh: _refresh,
      ),
      AsyncData() => _NoHouseholds(onRefresh: _refresh),
      AsyncError() => _LoadFailed(
        onRetry: () => ref.invalidate(activeHouseholdProvider),
      ),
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
    final shownState = ref.watch(shownStateProvider(household.id));
    if (shownState.hasError && !shownState.isLoading) {
      return _LoadFailed(
        onRetry: () => ref.invalidate(shownStateProvider(household.id)),
      );
    }
    final shown = shownState.valueOrNull;
    if (shown == null) return const LoadingScreen();
    final settings = ref.watch(settingsProvider).valueOrNull;
    final households = ref.watch(householdsProvider).valueOrNull ?? const [];
    final now = ref.watch(accountNowProvider);
    final offline = ref.watch(
      lastSyncResultsProvider.select((r) => r[household.id] is SyncOffline),
    );
    final (:places, :items) = pantryView(
      shown,
      unnamed: AppLocalizations.of(context)!.unnamedProduct,
    );
    return UseSoonScreen(
      places: places,
      items: items,
      now: now,
      thresholdDays: settings?.showcaseThresholdDays ?? defaultThresholdDays,
      onItemTap: (row) => showItemSheet(
        context,
        row,
        onEdit: (sheetContext, row) {
          Navigator.of(sheetContext).pop();
          showEditItemSheet(context, row);
        },
      ),
      onAdd: () => showAddProduct(context),
      onRefresh: onRefresh,
      barActions: [
        if (households.length > 1) const _PickerButton(),
        const _MenuButton(),
      ],
      status: offline ? SyncStatus(householdId: household.id) : null,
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

/// The menu of the title bar: the settings and the way out of the account.
class _MenuButton extends ConsumerWidget {
  const _MenuButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return PopupMenuButton<_MenuAction>(
      tooltip: l10n.menu,
      iconColor: ComeloColors.cream,
      icon: const Icon(Icons.more_vert),
      onSelected: (action) => switch (action) {
        _MenuAction.settings => pushSettingsPage(
          context,
          const SettingsScreen(),
        ),
        _MenuAction.signOut => _confirmSignOut(context, ref),
      },
      itemBuilder: (context) => [
        _menuItem(
          _MenuAction.settings,
          Icons.settings_outlined,
          l10n.settingsTitle,
        ),
        _menuItem(_MenuAction.signOut, Icons.logout, l10n.signOut),
      ],
    );
  }
}

PopupMenuItem<_MenuAction> _menuItem(
  _MenuAction action,
  IconData icon,
  String label,
) => PopupMenuItem(
  value: action,
  child: Row(
    children: [
      Icon(icon, size: 20),
      const SizedBox(width: 12),
      Flexible(child: Text(label)),
    ],
  ),
);

enum _MenuAction { settings, signOut }

/// Asks before signing out, on a sheet of paper: everything on the device
/// is then removed.
Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
  final session = ref.read(sessionProvider.notifier);
  final confirmed = await showPaperSheet<bool>(
    context,
    (context) => const _SignOutSheet(),
  );
  if (confirmed ?? false) await session.signOut();
}

class _SignOutSheet extends StatelessWidget {
  const _SignOutSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context);
    return PaperSheet(
      children: [
        SheetTitle(l10n.signOutQuestion),
        const SizedBox(height: 8),
        Text(l10n.signOutLead, style: bodyStyle()),
        const SizedBox(height: 18),
        SheetPair(
          first: ComeloRaisedButton(
            label: l10n.cancel,
            onPressed: () => navigator.pop(false),
          ),
          second: ComeloRaisedButton(
            label: l10n.signOut,
            primary: true,
            onPressed: () => navigator.pop(true),
          ),
        ),
      ],
    );
  }
}

/// Shown when the households or the pantry could not be read from the
/// device.
class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PinnedNote(
      centered: true,
      children: [
        NoteError(l10n.pantryLoadFailed),
        Center(child: NoteLink(l10n.retry, onTap: onRetry)),
      ],
    );
  }
}

/// Shown while the person belongs to no household: the way to create the
/// first one.
class _NoHouseholds extends ConsumerWidget {
  const _NoHouseholds({required this.onRefresh});

  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return AuthNote(
      centered: true,
      onRefresh: onRefresh,
      children: [
        NoteTitle(l10n.noHouseholds),
        NoteLead(l10n.noHouseholdsLead),
        const SizedBox(height: 8),
        ComeloRaisedButton(
          key: const ValueKey('create-first-household'),
          label: l10n.householdCreateFirst,
          primary: true,
          onPressed: () => showCreateHouseholdSheet(context),
        ),
        const SizedBox(height: 8),
        Center(
          child: NoteLink(
            l10n.signOut,
            onTap: () => _confirmSignOut(context, ref),
          ),
        ),
      ],
    );
  }
}
