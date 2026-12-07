import 'dart:io';

import 'package:comelo/ui/theme/comelo_theme.dart';
import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// WCAG contrast ratio of two opaque colours.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final (light, dark) = la > lb ? (la, lb) : (lb, la);
  return (light + 0.05) / (dark + 0.05);
}

/// [veil] laid over [material], as drawn.
Color veiled(Color veil, Color material) => Color.alphaBlend(veil, material);

/// The colours of [ComeloEveningColors] other than veils and glow: each of
/// them has a day counterpart in [ComeloColors] and must be read from the
/// palette.
const eveningNames = [
  'paper',
  'ink',
  'inkOnWood',
  'inkMuted',
  'paperLine',
  'paperMargin',
  'padHeaderTop',
  'padHeaderBottom',
  'label',
  'labelBorder',
  'urgent',
  'soon',
  'frostInk',
];

void main() {
  const aa = 4.5;
  const palettes = {'day': ComeloPalette.day, 'evening': ComeloPalette.evening};

  for (final MapEntry(key: name, value: p) in palettes.entries) {
    group('$name contrast', () {
      final texts = {
        'ink': p.ink,
        'inkMuted': p.inkMuted,
        'urgent': p.urgent,
        'soon': p.soon,
      };
      final grounds = {'paper': p.paper, 'label': p.label};
      for (final text in texts.entries) {
        for (final ground in grounds.entries) {
          test('${text.key} on ${ground.key} is AA', () {
            final ratio = contrast(text.value, ground.value);
            expect(
              ratio,
              greaterThanOrEqualTo(aa),
              reason: '${text.key} on ${ground.key}: $ratio',
            );
          });
        }
      }

      test('frostInk on frost is AA', () {
        expect(
          contrast(p.frostInk, ComeloColors.frost),
          greaterThanOrEqualTo(aa),
        );
      });

      test('ink on the place labels is AA', () {
        final labels = [
          p.label,
          Color.lerp(p.label, p.labelBorder, 0.45)!,
          Color.lerp(ComeloColors.packageBox, p.label, 0.35)!,
          ComeloColors.packageBox,
        ];
        for (final label in labels) {
          expect(contrast(p.ink, label), greaterThanOrEqualTo(aa));
        }
      });

      test('inkOnWood on the light end of the pantry wood is AA', () {
        final lightest = Color.lerp(
          ComeloColors.woodLightTop,
          Colors.white,
          0.12,
        )!;
        for (final wood in [lightest, ComeloColors.woodLightTop]) {
          expect(
            contrast(p.inkOnWood, veiled(p.woodVeil, wood)),
            greaterThanOrEqualTo(aa),
          );
        }
      });
    });
  }

  test('evening inkOnWood on veiled dark wood is AA', () {
    const p = ComeloPalette.evening;
    expect(
      contrast(p.inkOnWood, veiled(p.woodVeil, ComeloColors.woodDarkTop)),
      greaterThanOrEqualTo(aa),
    );
  });

  test('the day lays nothing over wood and wall', () {
    const p = ComeloPalette.day;
    expect(p.woodVeil.a, 0);
    expect(p.wallVeil.a, 0);
    expect(p.lampGlow.a, 0);
    expect(p.veiled, isFalse);
    expect(ComeloPalette.evening.veiled, isTrue);
  });

  test('lerp at 0 and 1 gives the ends', () {
    const day = ComeloPalette.day;
    const evening = ComeloPalette.evening;
    expect(day.lerp(evening, 0), day);
    expect(day.lerp(evening, 1), evening);
    expect(evening.lerp(day, 0), evening);
    expect(evening.lerp(day, 1), day);
    expect(day.lerp(null, 0.5), day);
  });

  test('the themes carry their palette', () {
    expect(
      comeloTheme(Brightness.light).extension<ComeloPalette>(),
      ComeloPalette.day,
    );
    expect(
      comeloTheme(Brightness.dark).extension<ComeloPalette>(),
      ComeloPalette.evening,
    );
    expect(
      comeloTheme(Brightness.dark).colorScheme.onSurface,
      ComeloEveningColors.ink,
    );
  });

  test('appearance maps to a theme mode', () {
    expect(themeModeFor('system'), ThemeMode.system);
    expect(themeModeFor('light'), ThemeMode.light);
    expect(themeModeFor('dark'), ThemeMode.dark);
    expect(themeModeFor('sepia'), ThemeMode.system);
  });

  test('colours with an evening shade are read from the palette', () {
    final pattern = RegExp('ComeloColors\\.(${eveningNames.join('|')})\\b');
    final offenders = <String>[];
    final files = Directory('lib/ui')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .where((f) => !f.path.endsWith('comelo_palette.dart'));
    for (final file in files) {
      final lines = file.readAsLinesSync();
      for (final (i, line) in lines.indexed) {
        if (pattern.hasMatch(line)) offenders.add('${file.path}:${i + 1}');
      }
    }
    expect(offenders, isEmpty);
  });
}
