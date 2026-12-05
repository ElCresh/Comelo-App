import 'package:entro_design/entro_design.dart';
import 'package:flutter/material.dart';

/// Converts a non-inset design shadow into a text shadow.
Shadow textShadow(EntroShadowSpec spec) => Shadow(
  color: spec.color,
  offset: Offset(spec.x, spec.y),
  blurRadius: spec.blur,
);

/// Light text engraved into a dark material (shadow above the glyphs).
final List<Shadow> engravedOnDark = [textShadow(EntroShadows.engraveOnDark)];

/// Dark text engraved into a light material (highlight below the glyphs).
final List<Shadow> engravedOnLight = [textShadow(EntroShadows.engraveOnLight)];

/// Handwriting used on paper labels and post-it notes.
TextStyle handStyle({
  required Color color,
  double size = EntroSizes.labelText,
}) => TextStyle(
  fontFamily: EntroFonts.hand,
  package: EntroAssets.fontPackage,
  fontSize: size,
  height: 1.1,
  color: color,
);

/// Serif used for titles printed on wood and paper.
TextStyle titleStyle({required Color color, double size = EntroSizes.title}) =>
    TextStyle(
      fontFamily: EntroFonts.title,
      package: EntroAssets.fontPackage,
      fontSize: size,
      fontWeight: FontWeight.w600,
      color: color,
    );

/// Sans serif used for readable body text (the pad, buttons, fields).
TextStyle bodyStyle({
  Color color = EntroColors.ink,
  double size = EntroSizes.body,
  FontWeight weight = FontWeight.w400,
}) => TextStyle(
  fontFamily: EntroFonts.body,
  package: EntroAssets.fontPackage,
  fontSize: size,
  fontWeight: weight,
  color: color,
);

/// App theme: Material is only the plumbing, the look comes from the
/// skeuomorphic widgets, so ripples and tinted surfaces are turned off.
ThemeData entroTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: EntroColors.woodDarkTop)
      .copyWith(
        primary: EntroColors.woodDarkTop,
        onPrimary: EntroColors.cream,
        surface: EntroColors.paper,
        onSurface: EntroColors.ink,
        error: EntroColors.urgent,
      );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: EntroFonts.body,
    package: EntroAssets.fontPackage,
    scaffoldBackgroundColor: EntroColors.wallBottom,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: EntroColors.ink,
      selectionColor: EntroColors.paperLine,
      selectionHandleColor: EntroColors.woodDarkTop,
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
