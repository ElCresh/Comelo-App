import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/pantry_item.dart';
import '../../domain/place.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/note_pad.dart';
import '../widgets/showcase_shelf.dart';
import '../widgets/wood_bar.dart';

/// Main phone screen: the shelf of products to use soon above the pad with
/// the whole pantry. The search field of the pad filters both.
class UseSoonScreen extends StatefulWidget {
  const UseSoonScreen({
    super.key,
    required this.places,
    required this.items,
    required this.now,
    this.thresholdDays = 7,
    this.onRefresh,
    this.barActions = const [],
    this.status,
    this.onItemTap,
    this.onAdd,
  });

  final List<Place> places;
  final List<PantryItem> items;
  final DateTime now;
  final int thresholdDays;

  /// Called when the page is pulled down; the spinner shows until it ends.
  final Future<void> Function()? onRefresh;

  /// Buttons at the right end of the title bar.
  final List<Widget> barActions;

  /// A strip at the top of the page, under the title bar, such as the sync
  /// status.
  final Widget? status;

  /// Called with the row of a package tapped on the shelf or the pad,
  /// to open its sheet.
  final ValueChanged<PantryItem>? onItemTap;

  /// Called by the "Add" button beside the search field of the pad, to add
  /// a product; without it there is no button.
  final VoidCallback? onAdd;

  @override
  State<UseSoonScreen> createState() => _UseSoonScreenState();
}

class _UseSoonScreenState extends State<UseSoonScreen> {
  /// The text of the pad's search field; the only holder of the query,
  /// which filters both the shelf and the pad.
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _search.addListener(_searchChanged);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _searchChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final places = widget.places;
    final items = widget.items;
    final now = widget.now;
    final thresholdDays = widget.thresholdDays;
    void open(PantryItem item) => widget.onItemTap?.call(item);
    // With the keyboard up the shelf steps aside and the pad keeps only the
    // search field in its header, so the results have room.
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    final padMin = NotePad.minExtent(
      MediaQuery.textScalerOf(context),
      compact: typing,
      withAdd: widget.onAdd != null,
    );

    return Scaffold(
      appBar: WoodBar(title: l10n.useSoonTitle, actions: widget.barActions),
      body: _withStatus(
        _refreshable(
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
                        items: [
                          for (final i in items)
                            if (matchesSearch(i, _search.text)) i,
                        ],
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
                        search: _search,
                        onAdd: widget.onAdd,
                        compact: typing,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The page under the status strip. The tree keeps its shape whether the
  /// strip shows or not, so the page below (search text, focus, scroll) is
  /// not rebuilt from scratch when the sync status comes and goes.
  Widget _withStatus(Widget child) {
    final strip = widget.status;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?strip,
        Expanded(key: const ValueKey('page'), child: child),
      ],
    );
  }

  Widget _refreshable(Widget child) {
    final refresh = widget.onRefresh;
    return refresh == null
        ? child
        : RefreshIndicator(onRefresh: refresh, child: child);
  }
}
