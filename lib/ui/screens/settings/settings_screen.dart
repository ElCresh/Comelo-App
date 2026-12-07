import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../account/session.dart';
import '../../../data/account_models.dart';
import '../../../l10n/app_localizations.dart';
import '../../../pantry/pantry_view.dart';
import '../../../providers.dart';
import '../../theme/comelo_theme.dart';
import '../../widgets/paper_sheet.dart';
import '../../widgets/textured_surface.dart';
import 'account_section.dart';
import 'appearance_section.dart';
import 'preferences_section.dart';
import 'security_section.dart';
import 'settings_page.dart';

/// About 1.2 degrees: the turn of the notes, one way and the other.
const _tilt = 0.021;

/// The settings: a note pinned on the wall for each section, with the
/// value it holds now; the households across the whole width. With large
/// text the notes hang straight, one under the other.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final session = ref.watch(sessionProvider);
    final account = session is SignedInState ? session.account : null;
    final settings = ref.watch(settingsProvider).valueOrNull;
    final households = ref.watch(householdsProvider).valueOrNull ?? const [];

    final notes = [
      _NoteData(
        section: 'account',
        icon: Icons.person_outline,
        name: l10n.settingsAccount,
        value: account?.name,
        open: () => pushSettingsPage(context, const AccountSection()),
      ),
      _NoteData(
        section: 'security',
        icon: Icons.lock_outline,
        name: l10n.settingsSecurity,
        value: l10n.settingsSecuritySummary,
        open: () => pushSettingsPage(context, const SecuritySection()),
      ),
      _NoteData(
        section: 'appearance',
        icon: Icons.contrast,
        name: l10n.settingsAppearance,
        value: settings == null ? null : appearanceName(l10n, settings),
        open: () => pushSettingsPage(context, const AppearanceSection()),
      ),
      _NoteData(
        section: 'preferences',
        icon: Icons.tune,
        name: l10n.settingsPreferences,
        value: settings == null ? null : preferencesSummary(l10n, settings),
        open: () => pushSettingsPage(context, const PreferencesSection()),
      ),
      _NoteData(
        section: 'households',
        icon: Icons.house_outlined,
        name: l10n.settingsHouseholds,
        value: l10n.settingsHouseholdsSummary(
          households.length,
          [for (final h in households) h.name].join(', '),
        ),
        open: () => openHouseholdsSection(context),
      ),
    ];

    final large = largeText(context);
    final Widget board;
    if (large) {
      board = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, note) in notes.indexed) ...[
            if (i > 0) const SizedBox(height: 22),
            _PinnedNote(note, wide: true),
          ],
        ],
      );
    } else {
      Widget pair(_NoteData a, _NoteData b, double tilt) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _PinnedNote(a, tilt: -tilt)),
            const SizedBox(width: 16),
            Expanded(child: _PinnedNote(b, tilt: tilt)),
          ],
        ),
      );
      board = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          pair(notes[0], notes[1], _tilt),
          const SizedBox(height: 26),
          pair(notes[2], notes[3], -_tilt),
          const SizedBox(height: 26),
          _PinnedNote(notes[4], tilt: -_tilt / 2, wide: true),
        ],
      );
    }

    return SettingsWall(
      title: l10n.settingsTitle,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          24,
          16,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          if (account != null) ...[
            _Plaque(l10n.settingsSignedInAs(account.name, account.email)),
            const SizedBox(height: 26),
          ],
          board,
        ],
      ),
    );
  }
}

/// Opens the households of the person. For now a page with only the title.
void openHouseholdsSection(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  pushSettingsPage(
    context,
    SettingsPage(title: l10n.settingsHouseholds, children: const []),
  );
}

/// The name of the appearance of [settings].
String appearanceName(AppLocalizations l10n, AppSettings settings) =>
    switch (settings.appearance) {
      'light' => l10n.settingsDay,
      'dark' => l10n.settingsEvening,
      _ => l10n.settingsAutomatic,
    };

/// The language and the time of the notification, or that they are off.
String preferencesSummary(AppLocalizations l10n, AppSettings settings) {
  final language = settings.locale == 'it'
      ? l10n.settingsLanguageItalian
      : l10n.settingsLanguageEnglish;
  return settings.notificationsEnabled
      ? l10n.settingsPreferencesSummary(language, settings.notificationTime)
      : l10n.settingsPreferencesSummaryOff(language);
}

class _NoteData {
  const _NoteData({
    required this.section,
    required this.icon,
    required this.name,
    required this.value,
    required this.open,
  });

  final String section;
  final IconData icon;
  final String name;

  /// What the section holds now; null while it is not known.
  final String? value;
  final VoidCallback open;
}

/// Who is signed in, engraved on a small plate of dark wood screwed to the
/// wall: cream on the wall itself would not be read well.
class _Plaque extends StatelessWidget {
  const _Plaque(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(ComeloRadii.label),
        boxShadow: [ComeloShadows.raised.toBoxShadow()],
      ),
      child: TexturedSurface(
        texture: 'wood-dark',
        top: ComeloColors.woodDarkTop,
        bottom: ComeloColors.woodDarkBottom,
        tint: 0.42,
        turnGrain: true,
        borderRadius: BorderRadius.circular(ComeloRadii.label),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: bodyStyle(
              color: ComeloColors.cream,
              size: 13,
              weight: FontWeight.w600,
            ).copyWith(shadows: engravedOnDark),
          ),
        ),
      ),
    ),
  );
}

/// A note of the settings pinned to the wall with a red push pin: the sign
/// and the name of the section and, muted, what it holds now. A [wide]
/// note lays them in a row, with an arrow at the end.
class _PinnedNote extends StatelessWidget {
  const _PinnedNote(this.data, {this.tilt = 0, this.wide = false});

  final _NoteData data;
  final double tilt;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final value = data.value;
    final align = wide ? CrossAxisAlignment.start : CrossAxisAlignment.center;
    final text = Column(
      crossAxisAlignment: align,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          data.name,
          textAlign: wide ? TextAlign.start : TextAlign.center,
          style: titleStyle(
            color: palette.ink,
            size: 19,
          ).copyWith(shadows: engravedOnLight),
        ),
        if (value != null) ...[
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: wide ? null : 3,
            overflow: wide ? null : TextOverflow.ellipsis,
            textAlign: wide ? TextAlign.start : TextAlign.center,
            style: bodyStyle(
              color: palette.inkMuted,
              size: 13,
            ).copyWith(height: 1.3),
          ),
        ],
      ],
    );
    final icon = Icon(data.icon, size: 26, color: palette.ink);
    final content = wide
        ? Row(
            children: [
              icon,
              const SizedBox(width: 12),
              Expanded(child: text),
              Icon(Icons.chevron_right, size: 22, color: palette.inkMuted),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [icon, const SizedBox(height: 6), text],
          );
    final note = Semantics(
      key: ValueKey('settings-note-${data.section}'),
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: data.open,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: const [
                    BoxShadow(
                      color: ComeloColors.packageShadow,
                      offset: Offset(1, 3),
                      blurRadius: 5,
                    ),
                  ],
                ),
                child: TexturedSurface(
                  texture: 'paper',
                  top: palette.paper,
                  bottom: Color.lerp(palette.paper, palette.labelBorder, 0.2)!,
                  tint: 0.75,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Container(
              constraints: BoxConstraints(minHeight: wide ? 72 : 120),
              padding: const EdgeInsets.fromLTRB(12, 24, 12, 14),
              alignment: wide ? Alignment.center : Alignment.topCenter,
              child: content,
            ),
            const Positioned(
              top: -8,
              left: 0,
              right: 0,
              child: Center(child: _Pin()),
            ),
          ],
        ),
      ),
    );
    return tilt == 0 ? note : Transform.rotate(angle: tilt, child: note);
  }
}

/// The red push pin of a note.
class _Pin extends StatelessWidget {
  const _Pin();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: 20,
      height: 20,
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
