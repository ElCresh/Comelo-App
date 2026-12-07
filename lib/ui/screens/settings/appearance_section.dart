import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../account/settings_actions.dart';
import '../../../data/account_models.dart';
import '../../../l10n/app_localizations.dart';
import '../../../pantry/pantry_view.dart';
import '../../theme/comelo_theme.dart';
import '../../widgets/paper_sheet.dart';
import 'settings_page.dart';

/// Day, evening or the light of the phone. The choice is saved at the tap,
/// as on the website; the app changes when the server has stored it.
class AppearanceSection extends ConsumerStatefulWidget {
  const AppearanceSection({super.key});

  @override
  ConsumerState<AppearanceSection> createState() => _AppearanceSectionState();
}

class _AppearanceSectionState extends ConsumerState<AppearanceSection> {
  /// The choice being saved.
  String? _pending;
  SettingsOutcome? _outcome;

  Future<void> _choose(AppSettings settings, String appearance) async {
    if (_pending != null || appearance == settings.appearance) return;
    setState(() {
      _pending = appearance;
      _outcome = null;
    });
    SettingsOutcome outcome = const SettingsFailed();
    try {
      outcome = await ref
          .read(settingsActionsProvider)
          .saveSettings(settings.copyWith(appearance: appearance));
    } finally {
      if (mounted) {
        setState(() {
          _pending = null;
          // The theme tells that it was saved.
          _outcome = outcome is SettingsSaved ? null : outcome;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider).valueOrNull;
    if (settings == null) {
      return SettingsPage(
        title: l10n.settingsAppearance,
        children: [SettingsLead(l10n.settingsNotLoaded)],
      );
    }
    final current = _pending ?? settings.appearance;
    Widget card(String value, String label, IconData icon, _Look look) =>
        _AppearanceCard(
          key: ValueKey('appearance-$value'),
          label: label,
          icon: icon,
          look: look,
          selected: current == value,
          onTap: () => _choose(settings, value),
        );
    final cards = [
      card('light', l10n.settingsDay, Icons.wb_sunny_outlined, _Look.day),
      card('dark', l10n.settingsEvening, Icons.bedtime_outlined, _Look.evening),
      card(
        'system',
        l10n.settingsAutomatic,
        Icons.brightness_auto_outlined,
        _Look.both,
      ),
    ];
    return SettingsPage(
      title: l10n.settingsAppearance,
      children: [
        SettingsSection(
          heading: l10n.settingsDayOrEvening,
          first: true,
          children: [
            if (largeText(context))
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, card) in cards.indexed) ...[
                    if (i > 0) const SizedBox(height: 10),
                    card,
                  ],
                ],
              )
            else
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, card) in cards.indexed) ...[
                      if (i > 0) const SizedBox(width: 10),
                      Expanded(child: card),
                    ],
                  ],
                ),
              ),
            SettingsOutcomeNote(_outcome),
            SettingsLead(l10n.settingsAppearanceLead, size: 13),
          ],
        ),
      ],
    );
  }
}

enum _Look { day, evening, both }

/// A choice of light: a small picture of the bar and the paper in that
/// light, its sign and its name; the chosen one has a dark edge and a tick.
class _AppearanceCard extends StatelessWidget {
  const _AppearanceCard({
    super.key,
    required this.label,
    required this.icon,
    required this.look,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final _Look look;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final picture = switch (look) {
      _Look.day => const _Swatch(ComeloPalette.day),
      _Look.evening => const _Swatch(ComeloPalette.evening),
      _Look.both => const Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _Swatch(ComeloPalette.day)),
          Expanded(child: _Swatch(ComeloPalette.evening)),
        ],
      ),
    };
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: palette.label,
            borderRadius: BorderRadius.circular(ComeloRadii.label + 1),
            border: Border.all(
              color: selected ? palette.ink : palette.labelBorder,
              width: selected ? 2 : 1,
            ),
            boxShadow: [ComeloShadows.raised.toBoxShadow()],
          ),
          child: Column(
            children: [
              SizedBox(
                height: 64,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: DecoratedBox(
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(
                      border: Border.all(color: palette.labelBorder),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: picture,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Icon(icon, size: 22, color: palette.ink),
              const SizedBox(height: 2),
              Text(
                label,
                textAlign: TextAlign.center,
                style: bodyStyle(
                  weight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              SizedBox(
                height: 18,
                child: selected
                    ? Icon(Icons.check, size: 18, color: palette.ink)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The bar and a ruled sheet in the colours of [palette].
class _Swatch extends StatelessWidget {
  const _Swatch(this.palette);

  final ComeloPalette palette;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(
        height: 16,
        child: ColoredBox(
          color: Color.alphaBlend(palette.woodVeil, ComeloColors.woodDarkTop),
        ),
      ),
      Expanded(
        child: ColoredBox(
          color: palette.paper,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < 3; i++) ...[
                const Spacer(),
                Container(height: 1, color: palette.paperLine),
              ],
              const Spacer(),
            ],
          ),
        ),
      ),
    ],
  );
}
