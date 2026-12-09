import 'dart:math' as math;

import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';

import '../../domain/pantry_item.dart';
import '../../domain/place.dart';
import '../../domain/urgency.dart';
import '../../l10n/app_localizations.dart';
import '../format/due_label.dart';
import '../format/numeric_dates.dart';
import '../screens/places_sheet.dart';
import '../theme/comelo_theme.dart';
import 'item_sheet.dart';
import 'package_item.dart';
import 'paper_sheet.dart';
import 'place_tag.dart';
import 'textured_surface.dart';

/// The pad: the whole pantry written on ruled paper, divided by place, with
/// a red header and a search field always at hand.
class NotePad extends StatefulWidget {
  const NotePad({
    super.key,
    required this.places,
    required this.items,
    required this.now,
    required this.thresholdDays,
    required this.onItemTap,
    this.search,
    this.onAdd,
    this.compact = false,
  });

  final List<Place> places;
  final List<PantryItem> items;
  final DateTime now;
  final int thresholdDays;
  final ValueChanged<PantryItem> onItemTap;

  /// The text of the search field, held by the screen when the query also
  /// filters something outside the pad; without it the pad holds its own.
  final TextEditingController? search;

  /// Called by the "Add" button beside the search field; without it there
  /// is no button.
  final VoidCallback? onAdd;

  /// Leaves out the header title (e.g. while the keyboard is up), keeping
  /// only the search field above the list.
  final bool compact;

  /// A generous estimate of the smallest height that still shows the whole
  /// header and two ruled lines; below it the screen lets the pad scroll.
  static double minExtent(
    TextScaler scaler, {
    bool compact = false,
    bool withAdd = false,
  }) {
    final title = compact
        ? 0.0
        : 2 *
                  scaler
                      .clamp(maxScaleFactor: _titleMaxScale)
                      .scale(_titleSize) *
                  1.4 +
              8;
    final search = math.max(
      _searchMinHeight,
      scaler.scale(ComeloSizes.body) * 1.4,
    );
    final add = withAdd
        ? math.max(_searchMinHeight, scaler.scale(ComeloSizes.body) * 1.4 + 22)
        : 0.0;
    return 8 +
        title +
        math.max(search, add) +
        2 +
        10 +
        2 +
        2 * ComeloSizes.padLine;
  }

  @override
  State<NotePad> createState() => _NotePadState();
}

/// Whether [item] is found by the text [query] of the search field: its
/// name or its brand holds the query, whatever the case. An empty query
/// finds all.
bool matchesSearch(PantryItem item, String query) {
  final q = query.trim().toLowerCase();
  return q.isEmpty ||
      item.name.toLowerCase().contains(q) ||
      (item.brand?.toLowerCase().contains(q) ?? false);
}

const double _titleSize = 17;

/// Line height of the text written on pad rows.
const double _rowTextHeight = 1.2;
const double _titleMaxScale = 1.5;

/// Smallest height of the search field, so it and its clear button are
/// comfortable touch targets.
const double _searchMinHeight = 40;

/// Horizontal position of the red margin line of ruled paper.
const double padMarginX = 38;

class _NotePadState extends State<NotePad> {
  final _scroll = ScrollController();
  TextEditingController? _ownSearch;

  TextEditingController get _search =>
      widget.search ?? (_ownSearch ??= TextEditingController());

  String get _query => _search.text;

  @override
  void dispose() {
    _scroll.dispose();
    _ownSearch?.dispose();
    super.dispose();
  }

  /// Entries of the pad: one divider per place followed by its items.
  /// While searching, places without matches are left out.
  List<_Entry> _entries() {
    final places = [...widget.places]
      ..sort((a, b) => a.position.compareTo(b.position));
    final entries = <_Entry>[];
    for (final place in places) {
      final items =
          widget.items
              .where((i) => i.placeId == place.id)
              .where((i) => matchesSearch(i, _query))
              .toList()
            ..sort(compareByExpiryThenName);
      if (_query.trim().isNotEmpty && items.isEmpty) continue;
      entries.add(_Entry.place(place, items.length));
      entries.addAll(items.map(_Entry.item));
    }
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final entries = _entries();
    final scaler = MediaQuery.textScalerOf(context);
    // Every entry spans whole ruled lines, so the rules stay aligned. Line
    // heights are measured with the real fonts at the current text scale.
    // Text widgets inherit the ambient style (e.g. its line height), so the
    // measurement does too.
    final ambient = DefaultTextStyle.of(context).style;
    double lineHeight(TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: 'Ág', style: ambient.merge(style)),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final height = painter.height;
      painter.dispose();
      return height;
    }

    int linesFor(double needed, {int min = 1}) {
      final lines = (needed / ComeloSizes.padLine).ceil();
      return lines < min ? min : lines;
    }

    final nameHeight = lineHeight(
      bodyStyle(size: ComeloSizes.padText).copyWith(height: _rowTextHeight),
    );
    final detailsHeight = lineHeight(
      bodyStyle(
        size: 13,
        weight: FontWeight.w600,
      ).copyWith(height: _rowTextHeight),
    );
    final stacked = scaler.scale(1) > 1.3;
    // Rows keep 4 px under the text (the baseline sits on the rule) and a
    // little air above.
    final rowLines = stacked
        ? linesFor(nameHeight + detailsHeight + 8)
        : linesFor(math.max(nameHeight, detailsHeight) + 6);
    final dividerLines = linesFor(
      lineHeight(titleStyle(size: ComeloSizes.padText + 1)) +
          28, // padding 22, border 2, a little air
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PadHeader(
          title: widget.compact ? null : l10n.wholePantry,
          search: PadSearchField(
            controller: _search,
            hint: l10n.searchHint,
            onChanged: (_) => setState(() {}),
          ),
          trailing: widget.onAdd == null
              ? null
              : ComeloRaisedButton(
                  key: const ValueKey('pad-add'),
                  // With large text only the sign, so the field keeps room.
                  label: largeText(context) ? '+' : l10n.addButton,
                  semanticLabel: l10n.addProductTitle,
                  minHeight: _searchMinHeight,
                  onPressed: widget.onAdd,
                ),
        ),
        Expanded(
          child: TexturedSurface(
            texture: 'paper',
            top: context.palette.paper,
            bottom: context.palette.paper,
            tint: 0.72,
            child: CustomPaint(
              painter: PadRulesPainter(_scroll, context.palette),
              child: entries.isEmpty
                  ? _EmptyResult(text: l10n.searchNoResults)
                  : ListView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: entries.length,
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        final place = entry.place;
                        if (place != null) {
                          return _PlaceDivider(
                            key: ValueKey('pad-place-${place.id}'),
                            place: place,
                            count: entry.count,
                            height: dividerLines * ComeloSizes.padLine,
                          );
                        }
                        final item = entry.item!;
                        return _PadRow(
                          key: ValueKey('pad-row-${item.id}'),
                          item: item,
                          height: rowLines * ComeloSizes.padLine,
                          stacked: stacked,
                          urgency: urgencyOf(
                            item.expiry,
                            now: widget.now,
                            thresholdDays: widget.thresholdDays,
                          ),
                          due: dueLabel(
                            l10n,
                            writtenDateLocaleOf(context),
                            item.expiry,
                            now: widget.now,
                            thresholdDays: widget.thresholdDays,
                          ),
                          onTap: () => widget.onItemTap(item),
                        );
                      },
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Entry {
  _Entry.place(Place this.place, this.count) : item = null;
  _Entry.item(PantryItem this.item) : place = null, count = 0;

  final Place? place;
  final PantryItem? item;
  final int count;
}

/// Blue rules every pad line, scrolling with the content, and the red
/// margin line.
class PadRulesPainter extends CustomPainter {
  PadRulesPainter(this.scroll, this.palette) : super(repaint: scroll);

  final ScrollController scroll;

  /// Gives the colours of the rules and of the margin.
  final ComeloPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    const step = ComeloSizes.padLine;
    final offset = scroll.hasClients ? scroll.offset : 0.0;
    final rule = Paint()
      ..color = palette.paperLine
      ..strokeWidth = 1;
    var y = step - (offset % step) - 0.5;
    while (y < size.height) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), rule);
      y += step;
    }
    final margin = Paint()
      ..color = palette.paperMargin
      ..strokeWidth = 1;
    canvas.drawLine(
      const Offset(padMarginX, 0),
      Offset(padMarginX, size.height),
      margin,
    );
    canvas.drawLine(
      const Offset(padMarginX + 3, 0),
      Offset(padMarginX + 3, size.height),
      margin,
    );
  }

  @override
  bool shouldRepaint(PadRulesPainter old) =>
      old.scroll != scroll || old.palette != palette;
}

/// The red binding strip at the top of the pad: a title, the search field
/// and, beside it, a [trailing] button.
class PadHeader extends StatelessWidget {
  const PadHeader({
    super.key,
    required this.title,
    required this.search,
    this.trailing,
  });

  final String? title;
  final Widget search;
  final Widget? trailing;

  Widget _controls() {
    final trailing = this.trailing;
    if (trailing == null) return search;
    return Row(
      children: [
        Expanded(child: search),
        const SizedBox(width: 8),
        trailing,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        boxShadow: [ComeloShadows.raised.toBoxShadow()],
      ),
      child: TexturedSurface(
        texture: 'paper',
        top: palette.padHeaderTop,
        bottom: palette.padHeaderBottom,
        tint: 0.9,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: Color(0x4DFFFFFF)),
              bottom: BorderSide(color: Color(0xB3511710)),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title case final title?) ...[
                  MediaQuery.withClampedTextScaling(
                    maxScaleFactor: _titleMaxScale,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: titleStyle(
                        color: ComeloColors.cream,
                        size: _titleSize,
                      ).copyWith(shadows: engravedOnDark, letterSpacing: 0.2),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                _controls(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Search field carved into the header: the inset shadow is painted as an
/// inner gradient falling from the top edge.
class PadSearchField extends StatefulWidget {
  const PadSearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final bool autofocus;

  @override
  State<PadSearchField> createState() => _PadSearchFieldState();
}

class _PadSearchFieldState extends State<PadSearchField> {
  void _clear() {
    widget.controller.clear();
    widget.onChanged('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    const inset = ComeloShadows.field;
    final radius = BorderRadius.circular(ComeloRadii.field);
    final hasText = widget.controller.text.isNotEmpty;
    final palette = context.palette;
    return DecoratedBox(
      // Light catches the lower lip of the cut (engraved edge).
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(color: Color(0x40FFFFFF), offset: Offset(0, 1)),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: palette.paper,
            borderRadius: radius,
            border: Border.all(color: const Color(0x66000000)),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: inset.y + inset.blur * 2,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [inset.color, inset.color.withValues(alpha: 0)],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 10),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: _searchMinHeight,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search, size: 18, color: palette.inkMuted),
                      const SizedBox(width: 6),
                      Expanded(
                        child: TextField(
                          controller: widget.controller,
                          autofocus: widget.autofocus,
                          onChanged: (value) {
                            widget.onChanged(value);
                            setState(() {});
                          },
                          textInputAction: TextInputAction.search,
                          style: bodyStyle(),
                          decoration: InputDecoration.collapsed(
                            hintText: widget.hint,
                            hintStyle: bodyStyle(color: palette.inkMuted),
                          ),
                        ),
                      ),
                      if (hasText)
                        Semantics(
                          button: true,
                          label: MaterialLocalizations.of(
                            context,
                          ).clearButtonTooltip,
                          // The icon stays small, the touch target is 40×40.
                          child: GestureDetector(
                            key: const ValueKey('search-clear'),
                            onTap: _clear,
                            behavior: HitTestBehavior.opaque,
                            child: SizedBox(
                              width: _searchMinHeight,
                              height: _searchMinHeight,
                              child: Icon(
                                Icons.cancel,
                                size: 18,
                                color: palette.inkMuted,
                              ),
                            ),
                          ),
                        )
                      else
                        const SizedBox(width: 6),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A divider glued across the pad; its material depends on the place type.
/// A tap opens the places.
class _PlaceDivider extends StatelessWidget {
  const _PlaceDivider({
    super.key,
    required this.place,
    required this.count,
    required this.height,
  });

  final Place place;
  final int count;
  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final radius = BorderRadius.circular(ComeloRadii.label + 1);
    final Color text;
    final List<Shadow> shadows;
    final Widget Function(Widget child) surface;

    switch (place.type) {
      case PlaceType.freezer:
        text = palette.frostInk;
        shadows = engravedOnLight;
        surface = (child) => TexturedSurface(
          texture: 'frost',
          top: Color.lerp(ComeloColors.frost, Colors.white, 0.5)!,
          bottom: ComeloColors.frost,
          tint: 0.6,
          borderRadius: radius,
          child: _edge(child, ComeloColors.padFrostEdge, radius),
        );
      case PlaceType.pantry:
        // Ink burnt into light wood: the gradient stays on the light end of
        // the plank so the text keeps AA contrast over the grain; in the
        // evening the veil dims the wood and the ink turns light.
        text = palette.inkOnWood;
        shadows = engravedOnWood(palette);
        surface = (child) => TexturedSurface(
          texture: 'wood-light',
          top: Color.lerp(ComeloColors.woodLightTop, Colors.white, 0.12)!,
          bottom: ComeloColors.woodLightTop,
          tint: 0.75,
          turnGrain: true,
          borderRadius: radius,
          child: _edge(child, ComeloColors.padWoodEdge, radius),
        );
      case PlaceType.fridge:
      case PlaceType.other:
        text = placeTextColor(palette, place.type);
        shadows = placeTextShadows(palette, place.type);
        surface = (child) => placeSurface(
          palette,
          place.type,
          radius,
          _edge(child, placeEdge(palette, place.type), radius),
        );
    }

    return SizedBox(
      height: height,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
        child: Semantics(
          header: true,
          button: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showPlacesSheet(context),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: [ComeloShadows.raised.toBoxShadow()],
              ),
              child: surface(
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          place.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: titleStyle(
                            color: text,
                            size: ComeloSizes.padText + 1,
                          ).copyWith(shadows: shadows),
                        ),
                      ),
                      Text(
                        '$count',
                        style: bodyStyle(
                          color: text,
                          size: 13,
                          weight: FontWeight.w600,
                        ).copyWith(shadows: shadows),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Widget _edge(Widget child, Color border, BorderRadius radius) =>
      Container(
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: border),
        ),
        child: child,
      );
}

/// One product written on the pad.
class _PadRow extends StatelessWidget {
  const _PadRow({
    super.key,
    required this.item,
    required this.height,
    required this.stacked,
    required this.urgency,
    required this.due,
    required this.onTap,
  });

  final PantryItem item;
  final double height;

  /// With large text the details move under the name instead of beside it.
  final bool stacked;
  final Urgency urgency;
  final String due;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final quantity =
        item.quantity ?? countLabel(context, item, withQuantity: false);
    // The brand follows the name in the same line, so a long name cuts the
    // brand first.
    final name = Text.rich(
      TextSpan(
        text: item.name,
        children: [
          if (item.brand != null)
            TextSpan(
              text: '  ${item.brand}',
              style: bodyStyle(color: palette.inkMuted, size: 13),
            ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: bodyStyle(
        size: ComeloSizes.padText,
      ).copyWith(height: _rowTextHeight),
    );
    final details = Text.rich(
      TextSpan(
        children: [
          if (quantity != null)
            TextSpan(
              text: '$quantity   ',
              style: bodyStyle(color: palette.inkMuted, size: 13),
            ),
          TextSpan(
            text: due,
            style: bodyStyle(
              color: urgencyColor(palette, urgency),
              size: 13,
              weight: urgency == Urgency.later || urgency == Urgency.none
                  ? FontWeight.w400
                  : FontWeight.w600,
            ),
          ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.right,
      style: const TextStyle(height: _rowTextHeight),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(padMarginX + 10, 0, 12, 4),
          child: stacked
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [name, details],
                )
              : LayoutBuilder(
                  builder: (context, constraints) => Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(child: name),
                      const SizedBox(width: 8),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: constraints.maxWidth * 0.55,
                        ),
                        child: details,
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _EmptyResult extends StatelessWidget {
  const _EmptyResult({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(padMarginX + 10, 4, 12, 0),
      child: Text(
        text,
        style: bodyStyle(
          color: context.palette.inkMuted,
          size: ComeloSizes.padText,
        ),
      ),
    );
  }
}
