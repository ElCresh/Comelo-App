import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';

import '../../domain/place.dart';
import '../theme/comelo_theme.dart';
import 'paper_sheet.dart';
import 'textured_surface.dart';

/// The top and bottom colours of a place drawn as a label: the white
/// enamelled card of a fridge, the plain cardboard of any other place.
/// Null for the places drawn with a texture (freezer, pantry).
List<Color>? placeLabelGradient(PlaceType type) => switch (type) {
  PlaceType.fridge => [
    ComeloColors.label,
    Color.lerp(ComeloColors.label, ComeloColors.labelBorder, 0.45)!,
  ],
  PlaceType.other => [
    Color.lerp(ComeloColors.packageBox, ComeloColors.label, 0.35)!,
    ComeloColors.packageBox,
  ],
  PlaceType.freezer || PlaceType.pantry => null,
};

/// The edge of a place drawn as a tag.
Color placeEdge(PlaceType type) => switch (type) {
  PlaceType.freezer => ComeloColors.padFrostEdge,
  PlaceType.pantry => ComeloColors.padWoodEdge,
  PlaceType.fridge => ComeloColors.labelBorder,
  PlaceType.other => Color.lerp(
    ComeloColors.packageBox,
    ComeloColors.shelfEdgeDark,
    0.3,
  )!,
};

/// The text written on a place.
Color placeTextColor(PlaceType type) =>
    type == PlaceType.freezer ? ComeloColors.frostInk : ComeloColors.ink;

/// [child] laid on the material of a place of [type]: frost for a freezer,
/// light wood for a pantry, a label for the others.
Widget placeSurface(PlaceType type, BorderRadius radius, Widget child) {
  if (placeLabelGradient(type) case final colors?) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ),
      ),
      child: child,
    );
  }
  return type == PlaceType.freezer
      ? TexturedSurface(
          texture: 'frost',
          top: Color.lerp(ComeloColors.frost, Colors.white, 0.5)!,
          bottom: ComeloColors.frost,
          tint: 0.6,
          borderRadius: radius,
          child: child,
        )
      // Ink burnt into light wood: the gradient stays on the light end of
      // the plank so the text keeps AA contrast over the grain.
      : TexturedSurface(
          texture: 'wood-light',
          top: Color.lerp(ComeloColors.woodLightTop, Colors.white, 0.12)!,
          bottom: ComeloColors.woodLightTop,
          tint: 0.75,
          turnGrain: true,
          borderRadius: radius,
          child: child,
        );
}

/// A place to tap, made of the material of its divider on the pad. A
/// [selected] place has a dark edge and a check mark; [trailing] is written
/// at the end, such as how many products it holds.
class PlaceTag extends StatelessWidget {
  const PlaceTag({
    super.key,
    required this.place,
    required this.onTap,
    this.selected = false,
    this.textSize = 18,
    this.minHeight = 52,
    this.trailing,
  });

  final Place place;
  final VoidCallback? onTap;
  final bool selected;
  final double textSize;
  final double minHeight;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(ComeloRadii.label + 1);
    final type = place.type;
    final text = placeTextColor(type);
    final trailing = this.trailing;
    final name = Text(
      place.name,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: titleStyle(
        color: text,
        size: textSize,
      ).copyWith(shadows: engravedOnLight),
    );
    final count = trailing == null
        ? null
        : Text(
            trailing,
            style: bodyStyle(
              color: text,
              size: 13,
              weight: FontWeight.w600,
            ).copyWith(shadows: engravedOnLight),
          );
    final content = Container(
      constraints: BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      alignment: AlignmentDirectional.centerStart,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: selected ? ComeloColors.ink : placeEdge(type),
          width: selected ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            // With large text the count goes under the name, which then
            // keeps the whole width.
            child: trailing != null && largeText(context)
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [name, count!],
                  )
                : name,
          ),
          if (trailing != null && !largeText(context)) ...[
            const SizedBox(width: 6),
            count!,
          ],
          if (selected) ...[
            const SizedBox(width: 4),
            Icon(Icons.check, size: 18, color: text),
          ],
        ],
      ),
    );
    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [ComeloShadows.raised.toBoxShadow()],
          ),
          child: placeSurface(type, radius, content),
        ),
      ),
    );
  }
}
