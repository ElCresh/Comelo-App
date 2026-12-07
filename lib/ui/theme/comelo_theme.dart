import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';

/// Converts a non-inset design shadow into a text shadow.
Shadow textShadow(ComeloShadowSpec spec) => Shadow(
  color: spec.color,
  offset: Offset(spec.x, spec.y),
  blurRadius: spec.blur,
);

/// Light text engraved into a dark material (shadow above the glyphs).
final List<Shadow> engravedOnDark = [textShadow(ComeloShadows.engraveOnDark)];

/// Dark text engraved into a light material (highlight below the glyphs).
final List<Shadow> engravedOnLight = [textShadow(ComeloShadows.engraveOnLight)];

/// Handwriting used on paper labels and post-it notes.
TextStyle handStyle({
  required Color color,
  double size = ComeloSizes.labelText,
}) => TextStyle(
  fontFamily: ComeloFonts.hand,
  package: ComeloAssets.fontPackage,
  fontSize: size,
  height: 1.1,
  color: color,
);

/// Serif used for titles printed on wood and paper.
TextStyle titleStyle({required Color color, double size = ComeloSizes.title}) =>
    TextStyle(
      fontFamily: ComeloFonts.title,
      package: ComeloAssets.fontPackage,
      fontSize: size,
      fontWeight: FontWeight.w600,
      color: color,
    );

/// Sans serif used for readable body text (the pad, buttons, fields).
TextStyle bodyStyle({
  Color color = ComeloColors.ink,
  double size = ComeloSizes.body,
  FontWeight weight = FontWeight.w400,
}) => TextStyle(
  fontFamily: ComeloFonts.body,
  package: ComeloAssets.fontPackage,
  fontSize: size,
  fontWeight: weight,
  color: color,
);

/// App theme: Material is only the plumbing, the look comes from the
/// skeuomorphic widgets, so ripples and tinted surfaces are turned off.
ThemeData comeloTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: ComeloColors.woodDarkTop)
      .copyWith(
        primary: ComeloColors.woodDarkTop,
        onPrimary: ComeloColors.cream,
        surface: ComeloColors.paper,
        onSurface: ComeloColors.ink,
        error: ComeloColors.urgent,
      );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: ComeloFonts.body,
    package: ComeloAssets.fontPackage,
    scaffoldBackgroundColor: ComeloColors.wallBottom,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: ComeloColors.ink,
      selectionColor: ComeloColors.paperLine,
      selectionHandleColor: ComeloColors.woodDarkTop,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}
