import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';

/// A real material: a tiled texture tinted by a vertical gradient, lit
/// from the top.
///
/// The texture gives the grain; the translucent gradient on top gives the
/// colour of the design tokens and the light falloff.
class TexturedSurface extends StatelessWidget {
  const TexturedSurface({
    super.key,
    required this.texture,
    required this.top,
    required this.bottom,
    this.tint = 0.7,
    this.tileSize = 256,
    this.borderRadius,
    this.turnGrain = false,
    this.child,
  });

  /// Texture name, see [ComeloAssets.texture].
  final String texture;
  final Color top;
  final Color bottom;

  /// Opacity of the colour gradient over the texture (0 shows only grain).
  final double tint;

  /// Logical size of one texture tile.
  final double tileSize;
  final BorderRadius? borderRadius;

  /// Rotates the texture by a quarter turn, to run the grain horizontally.
  final bool turnGrain;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    Widget grain = DecoratedBox(
      decoration: BoxDecoration(
        color: bottom,
        image: DecorationImage(
          image: AssetImage(ComeloAssets.texture(texture)),
          repeat: ImageRepeat.repeat,
          alignment: Alignment.topLeft,
          scale: 512 / tileSize,
          filterQuality: FilterQuality.medium,
        ),
      ),
    );
    if (turnGrain) grain = RotatedBox(quarterTurns: 1, child: grain);
    Widget layer = Positioned.fill(child: grain);
    if (borderRadius != null) {
      layer = Positioned.fill(
        child: ClipRRect(borderRadius: borderRadius!, child: grain),
      );
    }
    return Stack(
      fit: StackFit.passthrough,
      children: [
        layer,
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                top.withValues(alpha: tint),
                bottom.withValues(alpha: tint),
              ],
            ),
          ),
          child: child,
        ),
      ],
    );
  }
}
