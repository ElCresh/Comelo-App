import 'dart:developer' as developer;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../pantry/actions.dart';
import '../../pantry/pantry_view.dart';

/// How an action run by a sheet ended.
enum SheetActionOutcome {
  /// The operations are queued.
  done,

  /// The pantry changed meanwhile (a sync, another device, the household
  /// gone) and can no longer take the action; nothing is queued.
  invalid,

  /// Something else went wrong and was logged; nothing is queued and the
  /// sheet stays usable.
  failed,

  /// The sheet was already running an action, or is closed.
  skipped,
}

/// Writes an unexpected failure of a sheet action to the log of the app.
void _developerLog(Object error, StackTrace stack) => developer.log(
  'A sheet action failed',
  name: 'comelo.sheet',
  error: error,
  stackTrace: stack,
);

/// A sheet of paper that acts on the pantry of the active household.
///
/// It runs its actions through [runAction], which keeps [busy] while one
/// runs and always clears it, and closes itself when the active household
/// goes away or changes while it is open (call [watchHouseholdId] in
/// `build`).
mixin SheetState<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool _busy = false;
  bool _closed = false;
  ModalRoute<Object?>? _route;
  NavigatorState? _navigator;
  String? _household;

  /// Whether an action is running; the controls are disabled meanwhile.
  bool get busy => _busy;

  /// Whether the sheet was closed.
  bool get closed => _closed;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
    _navigator = Navigator.maybeOf(context);
  }

  /// The navigator of the sheet, to open what comes after it.
  NavigatorState get navigator => _navigator!;

  /// Closes the sheet, and any dialog or sheet open on it, answering
  /// [result]; once only.
  void closeSheet([Object? result]) {
    final route = _route;
    final navigator = _navigator;
    if (_closed || route == null || navigator == null || !route.isActive) {
      return;
    }
    _closed = true;
    navigator.popUntil((r) => r == route);
    navigator.pop(result);
  }

  /// The id of the active household, watched. The sheet belongs to the
  /// household active when it opened: it closes once that one is no longer
  /// active, as when it was removed.
  String? watchHouseholdId() {
    final id = ref.watch(activeHouseholdProvider).valueOrNull?.id;
    final opened = _household ??= id;
    if (opened != null && id != opened) {
      WidgetsBinding.instance.addPostFrameCallback((_) => closeSheet());
    }
    return id;
  }

  /// Runs [action] with the pantry actions of the active household.
  ///
  /// A [StateError], from the actions or because there is no active
  /// household any more, means the pantry can no longer take the action;
  /// any other error is logged. Either way nothing is queued, and [busy]
  /// is cleared whatever happens.
  Future<SheetActionOutcome> runAction(
    Future<void> Function(PantryActions a) action,
  ) async {
    if (_busy || _closed) return SheetActionOutcome.skipped;
    setState(() => _busy = true);
    try {
      await action(ref.read(pantryActionsProvider));
      return SheetActionOutcome.done;
    } on StateError {
      return SheetActionOutcome.invalid;
    } on Object catch (error, stack) {
      _developerLog(error, stack);
      return SheetActionOutcome.failed;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
