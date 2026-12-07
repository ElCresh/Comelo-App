import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';

import '../theme/comelo_theme.dart';
import 'textured_surface.dart';

/// Brings a sheet of paper to the front, from the bottom of the screen.
Future<T?> showPaperSheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: ComeloColors.sheetBarrier,
      elevation: 0,
      sheetAnimationStyle: const AnimationStyle(
        duration: Duration(milliseconds: 200),
        reverseDuration: Duration(milliseconds: 150),
      ),
      builder: builder,
    );

/// A sheet of paper with a column of [children], scrolling when they do
/// not fit (large text, landscape, keyboard up).
///
/// The sheet rests on top of the keyboard: a modal bottom sheet does not
/// lift its content by itself, so the bottom inset is added here and the
/// column scrolls within the space left above the keyboard.
class PaperSheet extends StatelessWidget {
  const PaperSheet({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(ComeloRadii.sheet);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(8, 0, 8, 8 + keyboard),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: const [
            BoxShadow(
              color: Color(0x80000000),
              offset: Offset(0, 6),
              blurRadius: 18,
            ),
          ],
        ),
        child: TexturedSurface(
          texture: 'paper',
          top: ComeloColors.paper,
          bottom: Color.lerp(
            ComeloColors.paper,
            ComeloColors.labelBorder,
            0.25,
          )!,
          tint: 0.75,
          borderRadius: radius,
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The title printed at the top of a sheet.
class SheetTitle extends StatelessWidget {
  const SheetTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: titleStyle(
      color: ComeloColors.ink,
      size: 21,
    ).copyWith(shadows: engravedOnLight),
  );
}

/// Secondary text of a sheet, such as a hint under a control.
class SheetHint extends StatelessWidget {
  const SheetHint(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: bodyStyle(color: ComeloColors.inkMuted, size: 13));
}

/// The label of a control of a sheet.
class SheetLabel extends StatelessWidget {
  const SheetLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: bodyStyle(size: 14, weight: FontWeight.w600));
}

/// Whether the text is large enough that controls side by side would be
/// squeezed, so they are stacked instead.
bool largeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) > 1.4;

/// Two controls side by side, stacked when large text would squeeze them.
/// Buttons are stretched to the same height; fields ([stretch] false) are
/// aligned at the top, their labels first.
class SheetPair extends StatelessWidget {
  const SheetPair({
    super.key,
    required this.first,
    required this.second,
    this.stretch = true,
  });

  final Widget first;
  final Widget second;
  final bool stretch;

  @override
  Widget build(BuildContext context) {
    if (largeText(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          first,
          SizedBox(height: stretch ? 10 : 12),
          second,
        ],
      );
    }
    final row = Row(
      crossAxisAlignment: stretch
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.start,
      children: [
        Expanded(child: first),
        const SizedBox(width: 10),
        Expanded(child: second),
      ],
    );
    return stretch ? IntrinsicHeight(child: row) : row;
  }
}
