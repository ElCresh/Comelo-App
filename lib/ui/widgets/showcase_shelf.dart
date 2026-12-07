import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';

import '../../domain/pantry_item.dart';
import '../../domain/urgency.dart';
import '../../l10n/app_localizations.dart';
import '../format/due_label.dart';
import '../format/numeric_dates.dart';
import '../theme/comelo_theme.dart';
import 'package_item.dart';
import 'textured_surface.dart';

/// The showcase: a light wooden shelf on the wall holding the packages that
/// must be used within the threshold. Scrolls sideways when they do not fit.
class ShowcaseShelf extends StatelessWidget {
  const ShowcaseShelf({
    super.key,
    required this.items,
    required this.now,
    required this.thresholdDays,
    required this.onItemTap,
  });

  /// The whole pantry; the shelf picks the showcase items itself.
  final List<PantryItem> items;
  final DateTime now;
  final int thresholdDays;
  final ValueChanged<PantryItem> onItemTap;

  static const double _plankTop = 7;
  static const double _plankFront = 15;
  static const double _below = 12;
  static const double _above = 14;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = writtenDateLocaleOf(context);
    final shown = showcaseItems(items, now: now, thresholdDays: thresholdDays);
    final itemSize = PackageItem.sizeFor(MediaQuery.textScalerOf(context));
    final standLine = _below + _plankFront + _plankTop / 2;

    return TexturedSurface(
      texture: 'wall',
      top: ComeloColors.wallTop,
      bottom: ComeloColors.wallBottom,
      tint: 0.5,
      child: SizedBox(
        height: _above + itemSize.height + standLine,
        child: Stack(
          children: [
            const Positioned(
              left: 0,
              right: 0,
              bottom: _below,
              child: _Plank(top: _plankTop, front: _plankFront),
            ),
            if (shown.isEmpty)
              Positioned(
                left: 0,
                right: 0,
                top: _above / 2,
                bottom: standLine,
                child: Center(child: _PostIt(text: l10n.showcaseEmpty)),
              )
            else
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                bottom: standLine,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(12, _above, 12, 0),
                  clipBehavior: Clip.none,
                  itemCount: shown.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 4),
                  itemBuilder: (context, index) {
                    final item = shown[index];
                    return Align(
                      alignment: Alignment.bottomCenter,
                      child: PackageItem(
                        item: item,
                        urgency: urgencyOf(
                          item.expiry,
                          now: now,
                          thresholdDays: thresholdDays,
                        ),
                        label: dueLabel(
                          l10n,
                          locale,
                          item.expiry,
                          now: now,
                          thresholdDays: thresholdDays,
                        ),
                        onTap: () => onItemTap(item),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The shelf board: a thin top face the packages stand on and the front
/// edge, lit from above, casting its shadow on the wall.
class _Plank extends StatelessWidget {
  const _Plank({required this.top, required this.front});

  final double top;
  final double front;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(boxShadow: [ComeloShadows.shelf.toBoxShadow()]),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top face, seen from slightly above: lighter, catches the light.
          SizedBox(
            height: top,
            child: TexturedSurface(
              texture: 'wood-light',
              top: Color.lerp(ComeloColors.woodLightTop, Colors.white, 0.12)!,
              bottom: ComeloColors.woodLightTop,
              tint: 0.6,
              turnGrain: true,
            ),
          ),
          // Front edge.
          SizedBox(
            height: front,
            child: TexturedSurface(
              texture: 'wood-light',
              top: ComeloColors.woodLightTop,
              bottom: ComeloColors.woodLightBottom,
              tint: 0.6,
              turnGrain: true,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Color(0x80FFFFFF)),
                    bottom: BorderSide(color: Color(0x99000000)),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A yellow sticky note pinned on the wall, slightly rotated.
class _PostIt extends StatelessWidget {
  const _PostIt({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: PackageItem.maxLabelScale,
      child: Transform.rotate(
        angle: -0.035,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Container(
              width: 190,
              padding: const EdgeInsets.fromLTRB(14, 18, 14, 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    ComeloColors.postit,
                    Color.lerp(
                      ComeloColors.postit,
                      const Color(0xFFC9A93A),
                      0.25,
                    )!,
                  ],
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x59000000),
                    offset: Offset(1, 3),
                    blurRadius: 5,
                  ),
                ],
              ),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: handStyle(color: context.palette.ink, size: 18),
              ),
            ),
            // A strip of tape holding the note to the wall.
            Positioned(
              top: -7,
              child: Transform.rotate(
                angle: 0.06,
                child: Container(
                  width: 58,
                  height: 16,
                  decoration: BoxDecoration(
                    color: const Color(0x8CF4F1E4),
                    border: Border.all(
                      color: const Color(0x26000000),
                      width: 0.5,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
