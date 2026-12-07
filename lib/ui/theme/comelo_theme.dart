import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';

import 'comelo_palette.dart';

export 'comelo_palette.dart';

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

/// The engraving of [ComeloPalette.inkOnWood]: dark ink into light wood by
/// day, light ink into the veiled wood of the evening.
List<Shadow> engravedOnWood(ComeloPalette palette) =>
    palette.veiled ? engravedOnDark : engravedOnLight;

/// The theme mode for the appearance of the account settings: `system`,
/// `light` or `dark`; anything else follows the system.
ThemeMode themeModeFor(String appearance) => switch (appearance) {
  'light' => ThemeMode.light,
  'dark' => ThemeMode.dark,
  _ => ThemeMode.system,
};

// Without a colour the text styles below take the one of the surrounding
// DefaultTextStyle, which the theme sets to the ink of its palette.

/// Handwriting used on paper labels and post-it notes.
TextStyle handStyle({Color? color, double size = ComeloSizes.labelText}) =>
    TextStyle(
      fontFamily: ComeloFonts.hand,
      package: ComeloAssets.fontPackage,
      fontSize: size,
      height: 1.1,
      color: color,
    );

/// Serif used for titles printed on wood and paper.
TextStyle titleStyle({Color? color, double size = ComeloSizes.title}) =>
    TextStyle(
      fontFamily: ComeloFonts.title,
      package: ComeloAssets.fontPackage,
      fontSize: size,
      fontWeight: FontWeight.w600,
      color: color,
    );

/// Sans serif used for readable body text (the pad, buttons, fields).
TextStyle bodyStyle({
  Color? color,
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
/// [Brightness.dark] is the evening: the [ComeloPalette.evening] colours.
ThemeData comeloTheme([Brightness brightness = Brightness.light]) {
  final evening = brightness == Brightness.dark;
  final palette = evening ? ComeloPalette.evening : ComeloPalette.day;
  var scheme =
      ColorScheme.fromSeed(
        seedColor: ComeloColors.woodDarkTop,
        brightness: brightness,
      ).copyWith(
        primary: ComeloColors.woodDarkTop,
        onPrimary: ComeloColors.cream,
        surface: palette.paper,
        onSurface: palette.ink,
        error: palette.urgent,
      );
  if (evening) {
    // Dialogs, menus and fields are paper in the evening as well: the dark
    // surfaces of the generated scheme would put the dark ink on dark.
    scheme = scheme.copyWith(
      surfaceDim: palette.paper,
      surfaceBright: palette.paper,
      surfaceContainerLowest: palette.paper,
      surfaceContainerLow: palette.paper,
      surfaceContainer: palette.paper,
      surfaceContainerHigh: palette.paper,
      surfaceContainerHighest: palette.label,
      onSurfaceVariant: palette.inkMuted,
      outline: palette.inkMuted,
      outlineVariant: palette.labelBorder,
      onError: ComeloColors.cream,
    );
  }
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    extensions: [palette],
    fontFamily: ComeloFonts.body,
    package: ComeloAssets.fontPackage,
    // Under the textured wall, seen only while it is drawn.
    scaffoldBackgroundColor: Color.alphaBlend(
      palette.wallVeil,
      ComeloColors.wallBottom,
    ),
    // Icons are drawn in ink on paper; on wood they are given their colour.
    iconTheme: IconThemeData(color: palette.ink),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: palette.ink,
      selectionColor: palette.paperLine,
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
