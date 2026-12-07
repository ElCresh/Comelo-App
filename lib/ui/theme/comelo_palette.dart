import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';

/// No colour: the veils and the glow of the day, which lays nothing over
/// the materials.
const Color _none = Color(0x00000000);

/// The colours that change between day and evening.
///
/// Paper, labels and ink take their evening shade without filters; wood
/// and wall keep their colours and get a translucent veil over the texture
/// and under the text ([woodVeil], [wallVeil]), the wall also the glow of a
/// lamp above ([lampGlow]). Colours without an evening shade (packages,
/// wood, wall, brass) are read from [ComeloColors] directly.
@immutable
class ComeloPalette extends ThemeExtension<ComeloPalette> {
  const ComeloPalette({
    required this.paper,
    required this.ink,
    required this.inkOnWood,
    required this.inkMuted,
    required this.paperLine,
    required this.paperMargin,
    required this.padHeaderTop,
    required this.padHeaderBottom,
    required this.label,
    required this.labelBorder,
    required this.urgent,
    required this.soon,
    required this.frostInk,
    required this.woodVeil,
    required this.wallVeil,
    required this.lampGlow,
  });

  final Color paper;
  final Color ink;

  /// Text burnt into light wood.
  final Color inkOnWood;
  final Color inkMuted;
  final Color paperLine;
  final Color paperMargin;
  final Color padHeaderTop;
  final Color padHeaderBottom;
  final Color label;
  final Color labelBorder;
  final Color urgent;
  final Color soon;
  final Color frostInk;

  /// Laid over wood, under what is written on it.
  final Color woodVeil;

  /// Laid over the wall, under what hangs on it.
  final Color wallVeil;

  /// The light of a lamp at the top of the wall, over [wallVeil].
  final Color lampGlow;

  static const day = ComeloPalette(
    paper: ComeloColors.paper,
    ink: ComeloColors.ink,
    inkOnWood: ComeloColors.inkOnWood,
    inkMuted: ComeloColors.inkMuted,
    paperLine: ComeloColors.paperLine,
    paperMargin: ComeloColors.paperMargin,
    padHeaderTop: ComeloColors.padHeaderTop,
    padHeaderBottom: ComeloColors.padHeaderBottom,
    label: ComeloColors.label,
    labelBorder: ComeloColors.labelBorder,
    urgent: ComeloColors.urgent,
    soon: ComeloColors.soon,
    frostInk: ComeloColors.frostInk,
    woodVeil: _none,
    wallVeil: _none,
    lampGlow: _none,
  );

  static const evening = ComeloPalette(
    paper: ComeloEveningColors.paper,
    ink: ComeloEveningColors.ink,
    inkOnWood: ComeloEveningColors.inkOnWood,
    inkMuted: ComeloEveningColors.inkMuted,
    paperLine: ComeloEveningColors.paperLine,
    paperMargin: ComeloEveningColors.paperMargin,
    padHeaderTop: ComeloEveningColors.padHeaderTop,
    padHeaderBottom: ComeloEveningColors.padHeaderBottom,
    label: ComeloEveningColors.label,
    labelBorder: ComeloEveningColors.labelBorder,
    urgent: ComeloEveningColors.urgent,
    soon: ComeloEveningColors.soon,
    frostInk: ComeloEveningColors.frostInk,
    woodVeil: ComeloEveningColors.woodVeil,
    wallVeil: ComeloEveningColors.wallVeil,
    lampGlow: ComeloEveningColors.lampGlow,
  );

  /// Whether wood and wall are veiled, that is whether it is evening.
  bool get veiled => woodVeil.a > 0;

  @override
  ComeloPalette copyWith({
    Color? paper,
    Color? ink,
    Color? inkOnWood,
    Color? inkMuted,
    Color? paperLine,
    Color? paperMargin,
    Color? padHeaderTop,
    Color? padHeaderBottom,
    Color? label,
    Color? labelBorder,
    Color? urgent,
    Color? soon,
    Color? frostInk,
    Color? woodVeil,
    Color? wallVeil,
    Color? lampGlow,
  }) => ComeloPalette(
    paper: paper ?? this.paper,
    ink: ink ?? this.ink,
    inkOnWood: inkOnWood ?? this.inkOnWood,
    inkMuted: inkMuted ?? this.inkMuted,
    paperLine: paperLine ?? this.paperLine,
    paperMargin: paperMargin ?? this.paperMargin,
    padHeaderTop: padHeaderTop ?? this.padHeaderTop,
    padHeaderBottom: padHeaderBottom ?? this.padHeaderBottom,
    label: label ?? this.label,
    labelBorder: labelBorder ?? this.labelBorder,
    urgent: urgent ?? this.urgent,
    soon: soon ?? this.soon,
    frostInk: frostInk ?? this.frostInk,
    woodVeil: woodVeil ?? this.woodVeil,
    wallVeil: wallVeil ?? this.wallVeil,
    lampGlow: lampGlow ?? this.lampGlow,
  );

  @override
  ComeloPalette lerp(ThemeExtension<ComeloPalette>? other, double t) {
    if (other is! ComeloPalette) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return ComeloPalette(
      paper: mix(paper, other.paper),
      ink: mix(ink, other.ink),
      inkOnWood: mix(inkOnWood, other.inkOnWood),
      inkMuted: mix(inkMuted, other.inkMuted),
      paperLine: mix(paperLine, other.paperLine),
      paperMargin: mix(paperMargin, other.paperMargin),
      padHeaderTop: mix(padHeaderTop, other.padHeaderTop),
      padHeaderBottom: mix(padHeaderBottom, other.padHeaderBottom),
      label: mix(label, other.label),
      labelBorder: mix(labelBorder, other.labelBorder),
      urgent: mix(urgent, other.urgent),
      soon: mix(soon, other.soon),
      frostInk: mix(frostInk, other.frostInk),
      woodVeil: mix(woodVeil, other.woodVeil),
      wallVeil: mix(wallVeil, other.wallVeil),
      lampGlow: mix(lampGlow, other.lampGlow),
    );
  }

  List<Color> get _colors => [
    paper,
    ink,
    inkOnWood,
    inkMuted,
    paperLine,
    paperMargin,
    padHeaderTop,
    padHeaderBottom,
    label,
    labelBorder,
    urgent,
    soon,
    frostInk,
    woodVeil,
    wallVeil,
    lampGlow,
  ];

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ComeloPalette) return false;
    final mine = _colors;
    final theirs = other._colors;
    for (var i = 0; i < mine.length; i++) {
      if (mine[i] != theirs[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(_colors);
}

extension ComeloPaletteOf on BuildContext {
  /// The palette of the theme; the day one when the theme has none.
  ComeloPalette get palette =>
      Theme.of(this).extension<ComeloPalette>() ?? ComeloPalette.day;
}
