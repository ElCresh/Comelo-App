import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../domain/pantry_item.dart';
import '../../l10n/app_localizations.dart';
import '../theme/comelo_theme.dart';
import 'package_item.dart' show packageColors;
import 'paper_sheet.dart';

/// The name of [shape] in the language of the app.
String shapeName(AppLocalizations l10n, PackageShape shape) => switch (shape) {
  PackageShape.jar => l10n.shapeJar,
  PackageShape.bottle => l10n.shapeBottle,
  PackageShape.can => l10n.shapeCan,
  PackageShape.box => l10n.shapeBox,
  PackageShape.carton => l10n.shapeCarton,
  PackageShape.bag => l10n.shapeBag,
  PackageShape.tray => l10n.shapeTray,
  PackageShape.eggCarton => l10n.shapeEggCarton,
  PackageShape.generic => l10n.shapeGeneric,
};

/// The drawing of a package of [shape], in the colour of its material.
class ShapeDrawing extends StatelessWidget {
  const ShapeDrawing(
    this.shape, {
    super.key,
    required this.width,
    required this.height,
  });

  final PackageShape shape;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child: SvgPicture.asset(
      ComeloAssets.shape(shape.assetName),
      fit: BoxFit.fill,
      theme: SvgTheme(currentColor: packageColors[shape]!),
    ),
  );
}

/// The shapes of a package, each a label with its drawing; [selected] is
/// marked, and a tap picks another.
class ShapePicker extends StatelessWidget {
  const ShapePicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final PackageShape selected;
  final ValueChanged<PackageShape> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final large = largeText(context);
    return Wrap(
      spacing: 7,
      runSpacing: 8,
      children: [
        for (final shape in PackageShape.values)
          _ShapeTile(
            key: ValueKey('shape-${shape.assetName}'),
            shape: shape,
            name: shapeName(l10n, shape),
            selected: shape == selected,
            width: large ? 100 : 64,
            onTap: () => onChanged(shape),
          ),
      ],
    );
  }
}

class _ShapeTile extends StatelessWidget {
  const _ShapeTile({
    super.key,
    required this.shape,
    required this.name,
    required this.selected,
    required this.width,
    required this.onTap,
  });

  final PackageShape shape;
  final String name;
  final bool selected;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: name,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: width,
        padding: const EdgeInsets.fromLTRB(2, 6, 2, 4),
        decoration: BoxDecoration(
          color: selected ? ComeloColors.postit : context.palette.label,
          borderRadius: BorderRadius.circular(ComeloRadii.label + 1),
          border: Border.all(
            color: selected
                ? ComeloColors.shelfBrass
                : context.palette.labelBorder,
            width: selected ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0x40000000),
              offset: Offset(selected ? 1 : 0, selected ? 2 : 1),
              blurRadius: selected ? 3 : 1.5,
            ),
          ],
        ),
        child: Column(
          children: [
            ShapeDrawing(shape, width: 30, height: 38),
            const SizedBox(height: 3),
            Text(
              name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: bodyStyle(
                size: 11.5,
                weight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
