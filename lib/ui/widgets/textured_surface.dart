import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';

import '../theme/comelo_palette.dart';

/// A real material: a tiled texture tinted by a vertical gradient, lit
/// from the top.
///
/// The texture gives the grain; the translucent gradient on top gives the
/// colour of the design tokens and the light falloff. In the evening wood
/// and wall are dimmed by the veil of the palette, laid over the gradient
/// and under [child]; the wall is also lit by a lamp above. Paper and frost
/// are never veiled: their evening look is in their colours.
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
    final palette = context.palette;
    final (veil, glow) = switch (texture) {
      'wood-dark' || 'wood-light' => (palette.woodVeil, null),
      'wall' => (palette.wallVeil, palette.lampGlow),
      _ => (null, null),
    };
    var content = child;
    if (glow != null && glow.a > 0) {
      content = CustomPaint(
        painter: _LampGlow(glow, borderRadius),
        child: content,
      );
    }
    if (veil != null && veil.a > 0) {
      content = DecoratedBox(
        decoration: BoxDecoration(color: veil, borderRadius: borderRadius),
        child: content,
      );
    }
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
          child: content,
        ),
      ],
    );
  }
}

/// The light of a lamp hanging above the middle of the top edge: an
/// ellipse fading out at 65% of the way to the farthest corner.
class _LampGlow extends CustomPainter {
  const _LampGlow(this.color, this.borderRadius);

  final Color color;
  final BorderRadius? borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final bounds = Offset.zero & size;
    canvas.save();
    if (borderRadius != null) {
      canvas.clipRRect(borderRadius!.toRRect(bounds));
    } else {
      canvas.clipRect(bounds);
    }
    // The ellipse through the farthest corner, with the proportions of the
    // distances from the centre to the sides.
    final rx = size.width / 2 * 1.4142;
    final ry = size.height * 1.4142;
    canvas.translate(size.width / 2, 0);
    canvas.scale(rx, ry);
    canvas.drawRect(
      const Rect.fromLTRB(-1, 0, 1, 1),
      Paint()
        ..shader = RadialGradient(
          radius: 0.5, // of the 2 x 2 square: a unit circle
          colors: [color, color.withValues(alpha: 0)],
          stops: const [0, 0.65],
        ).createShader(const Rect.fromLTRB(-1, -1, 1, 1)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LampGlow old) =>
      old.color != color || old.borderRadius != borderRadius;
}
