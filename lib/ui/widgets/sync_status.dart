import 'dart:async';

import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../theme/comelo_theme.dart';

/// How long ago something happened: minutes under an hour (at least one),
/// then hours under a day, then days.
String syncAge(AppLocalizations l10n, Duration age) {
  final minutes = age.inMinutes;
  if (minutes < 60) return l10n.syncAgeMinutes(minutes < 1 ? 1 : minutes);
  if (age.inHours < 24) return l10n.syncAgeHours(age.inHours);
  return l10n.syncAgeDays(age.inDays);
}

/// The time of the last sync stored for a household; null if there was
/// none.
final lastSyncedAtProvider = StreamProvider.autoDispose
    .family<DateTime?, String>(
      (ref, householdId) =>
          ref.watch(pantryStoreProvider).watchLastSyncedAt(householdId),
    );

/// Tells that the household could not be synced, and since when; a tap
/// tries again.
class SyncStatus extends ConsumerStatefulWidget {
  const SyncStatus({super.key, required this.householdId});

  final String householdId;

  @override
  ConsumerState<SyncStatus> createState() => _SyncStatusState();
}

class _SyncStatusState extends ConsumerState<SyncStatus> {
  /// Redraws the age as time goes by.
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final at = ref.watch(lastSyncedAtProvider(widget.householdId)).valueOrNull;
    final now = ref.watch(clockProvider)();
    final text = at == null
        ? l10n.notSynced
        : l10n.notSyncedFor(syncAge(l10n, now.difference(at)));
    final color = ComeloColors.cream.withValues(alpha: 0.8);
    return Tooltip(
      message: l10n.syncNow,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        hint: l10n.syncNow,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => unawaited(ref.read(syncSchedulerProvider).syncAll()),
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.cloud_off_outlined, size: 14, color: color),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: bodyStyle(
                      color: color,
                      size: 12,
                    ).copyWith(shadows: engravedOnDark, height: 1.2),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
