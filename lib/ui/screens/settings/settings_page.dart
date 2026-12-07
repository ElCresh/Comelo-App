import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';

import '../../../account/settings_actions.dart';
import '../../../l10n/app_localizations.dart';
import '../../theme/comelo_theme.dart';
import '../../widgets/pinned_note.dart';
import '../../widgets/textured_surface.dart';
import '../../widgets/wood_bar.dart';

/// Opens [page] over the current screen.
Future<void> pushSettingsPage(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

/// The title bar of the settings, with a button back.
class SettingsBar extends StatelessWidget implements PreferredSizeWidget {
  const SettingsBar({super.key, required this.title});

  final String title;

  @override
  Size get preferredSize => const Size.fromHeight(WoodBar.height);

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      // An empty action on the right keeps the title centred.
      WoodBar(title: title, actions: const [SizedBox(width: 48)]),
      Positioned(
        left: 4,
        top: 0,
        bottom: 0,
        child: SafeArea(
          bottom: false,
          child: BackButton(color: ComeloColors.cream),
        ),
      ),
    ],
  );
}

/// The wall of the settings under the bar, with [child] on it.
class SettingsWall extends StatelessWidget {
  const SettingsWall({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: SettingsBar(title: title),
    body: TexturedSurface(
      texture: 'wall',
      top: ComeloColors.wallTop,
      bottom: ComeloColors.wallBottom,
      tint: 0.5,
      child: child,
    ),
  );
}

/// A section of the settings: a tall sheet of paper on the wall, under the
/// bar, reaching the bottom of the screen and scrolling with its content.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    const radius = BorderRadius.vertical(
      top: Radius.circular(ComeloRadii.sheet),
    );
    final bottom = MediaQuery.paddingOf(context).bottom;
    return SettingsWall(
      title: title,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 12),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                borderRadius: radius,
                boxShadow: [
                  BoxShadow(
                    color: ComeloColors.sheetHandle,
                    offset: Offset(0, -2),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: TexturedSurface(
                texture: 'paper',
                top: palette.paper,
                bottom: Color.lerp(palette.paper, palette.labelBorder, 0.25)!,
                tint: 0.75,
                borderRadius: radius,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(18, 20, 18, 24 + bottom),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A part of a section: a printed title, then its content. All but the
/// [first] are parted from the one above by a line.
class SettingsSection extends StatelessWidget {
  const SettingsSection({
    super.key,
    required this.heading,
    required this.children,
    this.first = false,
  });

  final String heading;
  final List<Widget> children;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!first) ...[
          const SizedBox(height: 18),
          Container(height: 1, color: palette.labelBorder),
          const SizedBox(height: 16),
        ],
        Semantics(
          header: true,
          child: Text(
            heading,
            style: titleStyle(
              color: palette.ink,
              size: 20,
            ).copyWith(shadows: engravedOnLight),
          ),
        ),
        for (final child in children) ...[const SizedBox(height: 12), child],
      ],
    );
  }
}

/// A muted paragraph of a section.
class SettingsLead extends StatelessWidget {
  const SettingsLead(this.text, {super.key, this.size = 14});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: bodyStyle(
      color: context.palette.inkMuted,
      size: size,
    ).copyWith(height: 1.4),
  );
}

/// One choice of a group, written on a paper label: the chosen one has a
/// dark edge and a tick, or a filled round mark with [radio].
class SettingsChoice extends StatelessWidget {
  const SettingsChoice({
    super.key,
    required this.text,
    required this.selected,
    required this.onTap,
    this.radio = false,
  });

  final String text;
  final bool selected;
  final VoidCallback? onTap;

  /// With a round mark at the start, for choices that are whole sentences.
  final bool radio;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: palette.label,
            borderRadius: BorderRadius.circular(ComeloRadii.label + 1),
            border: Border.all(
              color: selected ? palette.ink : palette.labelBorder,
              width: selected ? 2 : 1,
            ),
            boxShadow: [ComeloShadows.raised.toBoxShadow()],
          ),
          child: Row(
            children: [
              if (radio) ...[
                _RadioMark(selected: selected),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  text,
                  style: bodyStyle(
                    weight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
              if (selected && !radio)
                Icon(Icons.check, size: 18, color: palette.ink),
            ],
          ),
        ),
      ),
    );
  }
}

class _RadioMark extends StatelessWidget {
  const _RadioMark({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final ink = context.palette.ink;
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ink, width: 1.5),
      ),
      alignment: Alignment.center,
      child: selected
          ? Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(shape: BoxShape.circle, color: ink),
            )
          : null,
    );
  }
}

/// What a save ended with, told under the button: saved, or why not.
class SettingsOutcomeNote extends StatelessWidget {
  const SettingsOutcomeNote(this.outcome, {super.key});

  final SettingsOutcome? outcome;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return switch (outcome) {
      null || SettingsInvalid() => const SizedBox.shrink(),
      SettingsSaved() => Semantics(
        liveRegion: true,
        child: Text(
          l10n.settingsSaved,
          style: bodyStyle(size: 14, weight: FontWeight.w600),
        ),
      ),
      SettingsOffline() => NoteError(l10n.settingsOffline),
      SettingsFailed() => NoteError(l10n.settingsFailed),
    };
  }
}

/// The message of a refused field, from its ARB [key] (see
/// [settingsErrorKey]).
String settingsErrorText(AppLocalizations l10n, String key) => switch (key) {
  'settingsErrorName' => l10n.settingsErrorName,
  'settingsErrorEmail' => l10n.settingsErrorEmail,
  'settingsErrorTimezone' => l10n.settingsErrorTimezone,
  'settingsErrorThreshold' => l10n.settingsErrorThreshold,
  'settingsErrorTime' => l10n.settingsErrorTime,
  _ => l10n.settingsErrorField,
};

/// The message for [field] of [outcome], if it was refused.
String? fieldError(
  AppLocalizations l10n,
  SettingsOutcome? outcome,
  String field,
) => switch (outcome) {
  SettingsInvalid(:final fieldKeys) when fieldKeys.containsKey(field) =>
    settingsErrorText(l10n, fieldKeys[field]!),
  _ => null,
};

/// The message of the refused fields that the page has no place for.
String? otherFieldsError(
  AppLocalizations l10n,
  SettingsOutcome? outcome,
  Set<String> shown,
) => switch (outcome) {
  SettingsInvalid(:final fieldKeys)
      when fieldKeys.keys.any((field) => !shown.contains(field)) =>
    l10n.settingsErrorField,
  _ => null,
};

/// A switch carved into the paper: on, the groove is dark wood and the
/// knob slides right. The whole line toggles it; [hint], if any, is
/// written under it.
class SettingsSwitch extends StatelessWidget {
  const SettingsSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.hint,
  });

  final String label;
  final bool value;

  /// Null disables the switch, for example while a request is in flight.
  final ValueChanged<bool>? onChanged;

  /// Muted text under the label.
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final onChanged = this.onChanged;
    final hint = this.hint;
    final text = Text(label, style: bodyStyle(weight: FontWeight.w600));
    return Semantics(
      toggled: value,
      enabled: onChanged != null,
      label: label,
      hint: hint,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged == null ? null : () => onChanged(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Expanded(
                child: hint == null
                    ? text
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          text,
                          const SizedBox(height: 2),
                          SettingsLead(hint, size: 13),
                        ],
                      ),
              ),
              const SizedBox(width: 12),
              AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: 52,
                height: 32,
                padding: const EdgeInsets.all(3),
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: value
                      ? Color.alphaBlend(
                          palette.woodVeil,
                          ComeloColors.woodDarkTop,
                        )
                      : palette.label,
                  border: Border.all(
                    color: value
                        ? ComeloColors.barEdgeDark
                        : palette.ink.withValues(alpha: 0.45),
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: ComeloColors.padButtonHighlight,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: ComeloColors.sheetButtonBorder),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        ComeloColors.sheetButtonTop,
                        ComeloColors.sheetButtonBottom,
                      ],
                    ),
                    boxShadow: [ComeloShadows.raised.toBoxShadow()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
