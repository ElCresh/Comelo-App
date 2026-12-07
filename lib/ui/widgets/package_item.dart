import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../domain/pantry_item.dart';
import '../../domain/urgency.dart';
import '../theme/comelo_theme.dart';

/// Colour of the packaging material for each shape: muted, warm tones, so
/// that vivid colours stay reserved for urgency.
const Map<PackageShape, Color> packageColors = {
  PackageShape.jar: Color(0xFFA8642E), // amber glass with sauce inside
  PackageShape.bottle: Color(0xFF4F6B3C), // green glass
  PackageShape.can: Color(0xFF51707E), // printed tin band
  PackageShape.box: Color(0xFFC7A26E), // cardboard
  PackageShape.carton: Color(0xFFE4E1D6), // white coated carton
  PackageShape.bag: Color(0xFFA0745C), // printed plastic film (glossy)
  PackageShape.tray: Color(0xFFE8E2D3), // polystyrene tray
  PackageShape.eggCarton: Color(0xFFA99A85), // moulded pulp
  PackageShape.generic: Color(0xFF8C7A63),
};

/// Colour of the expiry text for an urgency.
Color urgencyColor(ComeloPalette palette, Urgency urgency) => switch (urgency) {
  Urgency.expired => ComeloColors.expired,
  Urgency.today || Urgency.tomorrow => palette.urgent,
  Urgency.soon => palette.soon,
  Urgency.later => palette.ink,
  Urgency.none => palette.inkMuted,
};

/// A package standing on the shelf: the drawing of its packaging with a
/// handwritten paper label stuck on it.
class PackageItem extends StatefulWidget {
  const PackageItem({
    super.key,
    required this.item,
    required this.label,
    required this.urgency,
    this.onTap,
  });

  final PantryItem item;

  /// Expiry text written on the label (e.g. "Oggi").
  final String label;
  final Urgency urgency;
  final VoidCallback? onTap;

  /// Size of the drawing at normal text size (viewBox 64×80, scaled 1.375).
  static const Size baseSize = Size(88, 110);

  /// Largest text scale honoured on labels; the package grows with it.
  static const double maxLabelScale = 1.35;

  /// Package size for the current text scale.
  static Size sizeFor(TextScaler scaler) {
    final factor = scaler.scale(1).clamp(1.0, maxLabelScale);
    return baseSize * factor;
  }

  @override
  State<PackageItem> createState() => _PackageItemState();
}

class _PackageItemState extends State<PackageItem> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final size = PackageItem.sizeFor(MediaQuery.textScalerOf(context));
    final scale = size.width / 64;
    final rect = ComeloShapeLabels.rects[item.shape.assetName]!;
    // Wide enough for "tra 7 giorni" in handwriting, even on narrow shapes.
    final minLabel = 70 * size.width / PackageItem.baseSize.width;
    final labelWidth = (rect.width * scale + 6).clamp(minLabel, size.width - 2);

    return Semantics(
      button: true,
      label: '${item.name}, ${widget.label}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        child: AnimatedSlide(
          // Picked up slightly when touched.
          offset: _pressed ? const Offset(0, -0.025) : Offset.zero,
          duration: const Duration(milliseconds: 90),
          child: SizedBox.fromSize(
            size: size,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Contact shadow on the shelf.
                Positioned(
                  left: size.width * 0.16,
                  right: size.width * 0.16,
                  bottom: -1,
                  height: 5,
                  child: const DecoratedBox(
                    decoration: ShapeDecoration(
                      shape: OvalBorder(),
                      shadows: [
                        BoxShadow(color: Color(0x8C000000), blurRadius: 4),
                      ],
                    ),
                  ),
                ),
                Positioned.fill(
                  child: SvgPicture.asset(
                    ComeloAssets.shape(item.shape.assetName),
                    fit: BoxFit.fill,
                    theme: SvgTheme(currentColor: packageColors[item.shape]!),
                  ),
                ),
                Positioned.fill(
                  child: CustomSingleChildLayout(
                    delegate: _LabelLayout(
                      center: rect.center * scale,
                      width: labelWidth,
                    ),
                    child: Transform.rotate(
                      angle: _tilt(item.id),
                      child: MediaQuery.withClampedTextScaling(
                        maxScaleFactor: PackageItem.maxLabelScale,
                        child: _PaperLabel(
                          name: item.name,
                          due: widget.label,
                          urgency: widget.urgency,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// A small, stable tilt per item: labels are stuck on by hand.
  static double _tilt(String id) {
    final sum = id.codeUnits.fold<int>(0, (a, b) => a * 31 + b) & 0x7fffffff;
    return ((sum % 7) - 3) * 0.011;
  }
}

/// Centres the label on the label zone of the shape, keeping it inside the
/// package vertically.
class _LabelLayout extends SingleChildLayoutDelegate {
  _LabelLayout({required this.center, required this.width});

  final Offset center;
  final double width;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.tightFor(width: width);

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final left = center.dx - childSize.width / 2;
    var top = center.dy - childSize.height / 2;
    final maxTop = size.height - childSize.height - 3;
    if (top > maxTop) top = maxTop;
    return Offset(left, top);
  }

  @override
  bool shouldRelayout(_LabelLayout old) =>
      old.center != center || old.width != width;
}

class _PaperLabel extends StatelessWidget {
  const _PaperLabel({
    required this.name,
    required this.due,
    required this.urgency,
  });

  final String name;
  final String due;
  final Urgency urgency;

  @override
  Widget build(BuildContext context) {
    final expired = urgency == Urgency.expired;
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.label,
        borderRadius: BorderRadius.circular(ComeloRadii.label),
        border: Border.all(
          color: expired ? ComeloColors.expired : palette.labelBorder,
          width: expired ? 1.2 : 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            offset: Offset(0, 1),
            blurRadius: 1.5,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(3, 2, 3, 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: handStyle(color: palette.ink, size: 13),
            ),
            Text(
              due,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: handStyle(color: urgencyColor(palette, urgency), size: 13),
            ),
          ],
        ),
      ),
    );
  }
}
