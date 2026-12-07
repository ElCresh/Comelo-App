import 'dart:ui' as ui;

import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../domain/pantry_item.dart';
import '../theme/comelo_theme.dart';
import 'package_item.dart';
import 'textured_surface.dart';

/// A page made of the pantry wall with one shelf of blurred packages and a
/// paper note pinned under it. The note fills the rest of the screen and
/// scrolls with the page when its content is taller (large text, keyboard).
class PinnedNote extends StatelessWidget {
  const PinnedNote({
    super.key,
    required this.children,
    this.footer,
    this.centered = false,
    this.onRefresh,
  });

  /// The content of the note, spaced evenly from the top.
  final List<Widget> children;

  /// Kept at the bottom of the note.
  final Widget? footer;

  /// Centres [children] vertically on the note.
  final bool centered;

  /// Called when the page is pulled down; the spinner shows until it ends.
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return Scaffold(
      body: TexturedSurface(
        texture: 'wall',
        top: ComeloColors.wallTop,
        bottom: ComeloColors.wallBottom,
        tint: 0.5,
        child: LayoutBuilder(
          builder: (context, constraints) => _refreshable(
            SingleChildScrollView(
              // Scrollable even when the note fits, so it can be pulled.
              physics: onRefresh == null
                  ? null
                  : const AlwaysScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: padding.top),
                        child: const _Shelf(),
                      ),
                      Expanded(child: _note(context, padding)),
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

  Widget _refreshable(Widget child) {
    final refresh = onRefresh;
    return refresh == null
        ? child
        : RefreshIndicator(onRefresh: refresh, child: child);
  }

  Widget _note(BuildContext context, EdgeInsets padding) {
    final palette = context.palette;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: ComeloColors.sheetHandle,
                  offset: Offset(0, -4),
                  blurRadius: 12,
                ),
              ],
            ),
            child: TexturedSurface(
              texture: 'paper',
              top: palette.paper,
              bottom: palette.paper,
              tint: 0.75,
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 32, 20, 24 + padding.bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (centered) const Spacer(),
              for (final (i, child) in children.indexed) ...[
                if (i > 0) const SizedBox(height: 14),
                child,
              ],
              const Spacer(),
              if (footer != null) ...[const SizedBox(height: 24), footer!],
            ],
          ),
        ),
        const Positioned(
          top: -10,
          left: 0,
          right: 0,
          child: Center(child: _Pin()),
        ),
      ],
    );
  }
}

/// The title printed on the note.
class NoteTitle extends StatelessWidget {
  const NoteTitle(this.text, {super.key, this.size = 24});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: titleStyle(
        color: context.palette.ink,
        size: size,
      ).copyWith(fontWeight: FontWeight.w500, height: 1.2),
    ),
  );
}

/// A muted sentence under the title of the note.
class NoteLead extends StatelessWidget {
  const NoteLead(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: bodyStyle(color: context.palette.inkMuted).copyWith(height: 1.45),
  );
}

/// Underlined text that acts as a link.
class NoteLink extends StatelessWidget {
  const NoteLink(this.text, {super.key, required this.onTap, this.size = 14});

  final String text;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    link: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        // A comfortable touch target around a short line of text.
        constraints: const BoxConstraints(minHeight: 32),
        child: Center(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: bodyStyle(size: size, weight: FontWeight.w600).copyWith(
              decoration: TextDecoration.underline,
              decorationColor: context.palette.ink,
            ),
          ),
        ),
      ),
    ),
  );
}

/// An error written in red on the note, with its icon.
class NoteError extends StatelessWidget {
  const NoteError(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final urgent = context.palette.urgent;
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1, right: 4),
            child: Icon(
              Icons.error_outline,
              size: MediaQuery.textScalerOf(context).scale(16),
              color: urgent,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: bodyStyle(
                color: urgent,
                size: 13,
                weight: FontWeight.w600,
              ).copyWith(height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}

const _stock = [
  PackageShape.jar,
  PackageShape.bottle,
  PackageShape.box,
  PackageShape.can,
  PackageShape.carton,
  PackageShape.bag,
  PackageShape.jar,
];

/// A light wooden shelf seen from the front: the top face and the edge.
class ShelfPlank extends StatelessWidget {
  const ShelfPlank({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(boxShadow: [ComeloShadows.shelf.toBoxShadow()]),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 7,
            child: TexturedSurface(
              texture: 'wood-light',
              top: Color.lerp(ComeloColors.woodLightTop, Colors.white, 0.12)!,
              bottom: ComeloColors.woodLightTop,
              tint: 0.6,
              turnGrain: true,
            ),
          ),
          const SizedBox(
            height: 15,
            child: TexturedSurface(
              texture: 'wood-light',
              top: ComeloColors.woodLightTop,
              bottom: ComeloColors.woodLightBottom,
              tint: 0.6,
              turnGrain: true,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: ComeloColors.shelfEdgeLight),
                    bottom: BorderSide(color: ComeloColors.shelfEdgeDark),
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

/// One shelf of out-of-focus packages on the wall.
class _Shelf extends StatelessWidget {
  const _Shelf();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: SizedBox(
          height: 70 + 22 + 12,
          child: Stack(
            children: [
              const Positioned(
                left: 0,
                right: 0,
                bottom: 12,
                child: ShelfPlank(),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 12 + 22 - 4,
                child: _dimmed(
                  context,
                  ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (final shape in _stock)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: SizedBox(
                              width: 46,
                              height: 70,
                              child: SvgPicture.asset(
                                ComeloAssets.shape(shape.assetName),
                                fit: BoxFit.fill,
                                theme: SvgTheme(
                                  currentColor: packageColors[shape]!,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The packages fade into the dim of the evening.
  static Widget _dimmed(BuildContext context, Widget child) =>
      context.palette.veiled ? Opacity(opacity: 0.6, child: child) : child;
}

/// The red push pin holding the note to the shelf.
class _Pin extends StatelessWidget {
  const _Pin();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.3, -0.4),
          colors: [
            ComeloColors.padButtonHighlight,
            palette.urgent,
            Color.lerp(palette.urgent, palette.ink, 0.4)!,
          ],
          stops: const [0, 0.38, 1],
        ),
        boxShadow: const [
          BoxShadow(
            color: ComeloColors.packageShadow,
            offset: Offset(2, 4),
            blurRadius: 6,
          ),
        ],
      ),
    );
  }
}
