import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/pantry_item.dart';
import '../../domain/place.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/item_sheet.dart';
import '../widgets/note_pad.dart';
import '../widgets/showcase_shelf.dart';
import '../widgets/wood_bar.dart';

/// Main phone screen: the shelf of products to use soon above the pad with
/// the whole pantry.
class UseSoonScreen extends StatelessWidget {
  const UseSoonScreen({
    super.key,
    required this.places,
    required this.items,
    required this.now,
    this.thresholdDays = 7,
    this.onRefresh,
    this.barActions = const [],
    this.barStatus,
  });

  final List<Place> places;
  final List<PantryItem> items;
  final DateTime now;
  final int thresholdDays;

  /// Called when the page is pulled down; the spinner shows until it ends.
  final Future<void> Function()? onRefresh;

  /// Buttons at the right end of the title bar.
  final List<Widget> barActions;

  /// A line under the title, such as the sync status.
  final Widget? barStatus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    void open(PantryItem item) => showItemSheet(context, item);
    // With the keyboard up the shelf steps aside and the pad keeps only the
    // search field in its header, so the results have room.
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    final padMin = NotePad.minExtent(
      MediaQuery.textScalerOf(context),
      compact: typing,
    );

    return Scaffold(
      appBar: WoodBar(
        title: l10n.useSoonTitle,
        actions: barActions,
        status: barStatus,
      ),
      body: _refreshable(
        CustomScrollView(
          // Scrollable even when the content fits, so it can be pulled down.
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(
              child: typing
                  ? const SizedBox.shrink()
                  : ShowcaseShelf(
                      items: items,
                      now: now,
                      thresholdDays: thresholdDays,
                      onItemTap: open,
                    ),
            ),
            SliverLayoutBuilder(
              builder: (context, constraints) {
                // The pad fills the space under the shelf. When that is too
                // short (landscape, large text) the pad takes the whole screen
                // and the shelf scrolls away above it, so nothing overflows.
                final viewport = constraints.viewportMainAxisExtent;
                final rest = viewport - constraints.precedingScrollExtent;
                final height = rest >= padMin
                    ? rest
                    : math.max(viewport, padMin);
                return SliverToBoxAdapter(
                  child: SizedBox(
                    height: height,
                    child: NotePad(
                      places: places,
                      items: items,
                      now: now,
                      thresholdDays: thresholdDays,
                      onItemTap: open,
                      compact: typing,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _refreshable(Widget child) {
    final refresh = onRefresh;
    return refresh == null
        ? child
        : RefreshIndicator(onRefresh: refresh, child: child);
  }
}
