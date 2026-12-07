import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../account/settings_actions.dart';
import '../../../data/account_models.dart';
import '../../../l10n/app_localizations.dart';
import '../../../pantry/pantry_view.dart';
import '../../theme/comelo_theme.dart';
import '../../widgets/item_sheet.dart';
import '../../widgets/note_field.dart';
import '../../widgets/paper_sheet.dart';
import '../../widgets/pinned_note.dart';
import 'settings_page.dart';

/// The fewest and the most days of the showcase, as in the contract.
const minThresholdDays = 1;
const maxThresholdDays = 30;

/// Language, time zone, showcase and notifications, saved together with
/// "Save". Offline the form keeps what was written.
class PreferencesSection extends ConsumerStatefulWidget {
  const PreferencesSection({super.key});

  @override
  ConsumerState<PreferencesSection> createState() => _PreferencesSectionState();
}

class _PreferencesSectionState extends ConsumerState<PreferencesSection> {
  final _days = TextEditingController();

  /// The values of the form; null until the settings are read.
  AppSettings? _form;
  SettingsOutcome? _outcome;

  /// The days written are not a whole number from 1 to 30.
  bool _daysInvalid = false;
  bool _saving = false;

  @override
  void dispose() {
    _days.dispose();
    super.dispose();
  }

  void _start(AppSettings settings) {
    _form = settings;
    _days.text = '${settings.showcaseThresholdDays}';
  }

  void _change(AppSettings Function(AppSettings form) change) =>
      setState(() => _form = change(_form!));

  int? _writtenDays() {
    final days = int.tryParse(_days.text.trim());
    return days == null || days < minThresholdDays || days > maxThresholdDays
        ? null
        : days;
  }

  void _step(int by) {
    final days = (_writtenDays() ?? _form!.showcaseThresholdDays) + by;
    setState(() {
      _days.text = '${days.clamp(minThresholdDays, maxThresholdDays)}';
      _daysInvalid = false;
    });
  }

  Future<void> _save() async {
    final days = _writtenDays();
    if (days == null) {
      setState(() {
        _daysInvalid = true;
        _outcome = null;
      });
      return;
    }
    // The appearance is saved on its own page: the stored one is kept.
    final stored = ref.read(settingsProvider).valueOrNull;
    final settings = _form!.copyWith(
      showcaseThresholdDays: days,
      appearance: stored?.appearance,
    );
    setState(() {
      _daysInvalid = false;
      _saving = true;
      _outcome = null;
    });
    SettingsOutcome outcome = const SettingsFailed();
    try {
      outcome = await ref.read(settingsActionsProvider).saveSettings(settings);
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
          _outcome = outcome;
        });
      }
    }
  }

  Future<void> _pickTimezone() async {
    final zone = await showPaperSheet<String>(
      context,
      (context) => _TimezoneSheet(current: _form!.timezone),
    );
    if (zone != null && mounted) _change((f) => f.copyWith(timezone: zone));
  }

  Future<void> _pickTime() async {
    final parts = _form!.notificationTime.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts.first) ?? 8,
      minute: parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0,
    );
    final time = await showTimePicker(
      context: context,
      initialTime: initial,
      initialEntryMode: TimePickerEntryMode.input,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (time == null || !mounted) return;
    String two(int n) => n.toString().padLeft(2, '0');
    _change(
      (f) =>
          f.copyWith(notificationTime: '${two(time.hour)}:${two(time.minute)}'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider).valueOrNull;
    if (_form == null && settings != null) _start(settings);
    final form = _form;
    if (form == null) {
      return SettingsPage(
        title: l10n.settingsPreferences,
        children: [SettingsLead(l10n.settingsNotLoaded)],
      );
    }
    String? error(String field) => fieldError(l10n, _outcome, field);
    final other = otherFieldsError(l10n, _outcome, const {
      'timezone',
      'showcase_threshold_days',
      'notification_time',
    });
    return SettingsPage(
      title: l10n.settingsPreferences,
      children: [
        SettingsSection(
          heading: l10n.settingsLanguageAndTime,
          first: true,
          children: [
            SheetLabel(l10n.settingsLanguage),
            SheetPair(
              first: SettingsChoice(
                text: l10n.settingsLanguageEnglish,
                selected: form.locale == 'en',
                onTap: () => _change((f) => f.copyWith(locale: 'en')),
              ),
              second: SettingsChoice(
                text: l10n.settingsLanguageItalian,
                selected: form.locale == 'it',
                onTap: () => _change((f) => f.copyWith(locale: 'it')),
              ),
            ),
            _PickerField(
              label: l10n.settingsTimezone,
              value: form.timezone,
              leading: Icons.search,
              trailing: Icons.chevron_right,
              hint: l10n.settingsTimezoneHint,
              error: error('timezone'),
              onTap: _pickTimezone,
            ),
          ],
        ),
        SettingsSection(
          heading: l10n.settingsShowcase,
          children: [
            _DaysStepper(
              controller: _days,
              onStep: _step,
              error: _daysInvalid
                  ? l10n.settingsErrorThreshold
                  : error('showcase_threshold_days'),
            ),
          ],
        ),
        SettingsSection(
          heading: l10n.settingsNotifications,
          children: [
            SettingsLead(l10n.settingsNotificationsLead),
            _PaperSwitch(
              label: l10n.settingsDailyNotification,
              value: form.notificationsEnabled,
              onChanged: (on) =>
                  _change((f) => f.copyWith(notificationsEnabled: on)),
            ),
            _PickerField(
              label: l10n.settingsNotificationTime,
              value: form.notificationTime,
              leading: Icons.schedule,
              hint: l10n.settingsNotificationTimeHint,
              error: error('notification_time'),
              onTap: _pickTime,
            ),
            SheetLabel(l10n.settingsNotificationScope),
            SettingsChoice(
              text: l10n.settingsScopeDueSoon,
              radio: true,
              selected: form.notificationScope == 'due_soon',
              onTap: () =>
                  _change((f) => f.copyWith(notificationScope: 'due_soon')),
            ),
            SettingsChoice(
              text: l10n.settingsScopeThreshold,
              radio: true,
              selected: form.notificationScope == 'threshold',
              onTap: () =>
                  _change((f) => f.copyWith(notificationScope: 'threshold')),
            ),
          ],
        ),
        const SizedBox(height: 22),
        ComeloRaisedButton(
          label: l10n.save,
          primary: true,
          onPressed: _saving ? null : _save,
        ),
        if (other != null) ...[const SizedBox(height: 10), NoteError(other)],
        const SizedBox(height: 10),
        SettingsOutcomeNote(_outcome),
      ],
    );
  }
}

/// A field carved into the paper that opens a picker when tapped: label
/// above, hint and error below.
class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.value,
    required this.leading,
    required this.onTap,
    this.trailing,
    this.hint,
    this.error,
  });

  final String label;
  final String value;
  final IconData leading;
  final IconData? trailing;
  final String? hint;
  final String? error;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final error = this.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          label: label,
          value: value,
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SheetLabel(label),
                const SizedBox(height: 6),
                _Carved(
                  error: error != null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    child: Row(
                      children: [
                        Icon(leading, size: 18, color: palette.inkMuted),
                        const SizedBox(width: 8),
                        Expanded(child: Text(value, style: bodyStyle())),
                        if (trailing != null)
                          Icon(trailing, size: 20, color: palette.inkMuted),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (error != null) ...[const SizedBox(height: 6), NoteError(error)],
        if (hint != null) ...[const SizedBox(height: 6), SheetHint(hint!)],
      ],
    );
  }
}

/// The inset of a field carved into the paper, around [child].
class _Carved extends StatelessWidget {
  const _Carved({required this.child, this.error = false});

  final Widget child;
  final bool error;

  @override
  Widget build(BuildContext context) {
    const inset = ComeloShadows.field;
    final palette = context.palette;
    final radius = BorderRadius.circular(ComeloRadii.field);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          const BoxShadow(
            color: ComeloColors.padButtonHighlight,
            offset: Offset(0, 1),
          ),
          if (error) BoxShadow(color: palette.urgent, spreadRadius: 1),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: palette.label,
            borderRadius: radius,
            border: Border.all(
              color: error
                  ? palette.urgent
                  : palette.ink.withValues(alpha: 0.45),
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: inset.y + inset.blur * 2,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [inset.color, inset.color.withValues(alpha: 0)],
                      ),
                    ),
                  ),
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 46),
                child: child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The days of the showcase: − the number, which can be written, + and
/// "days".
class _DaysStepper extends StatelessWidget {
  const _DaysStepper({
    required this.controller,
    required this.onStep,
    required this.error,
  });

  final TextEditingController controller;
  final ValueChanged<int> onStep;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final error = this.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetLabel(l10n.settingsShowcaseDays),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 52,
              child: ComeloRaisedButton(
                key: const ValueKey('settings-less'),
                label: '−',
                semanticLabel: l10n.countLess,
                onPressed: () => onStep(-1),
              ),
            ),
            SizedBox(
              width: MediaQuery.textScalerOf(context).scale(40) + 28,
              child: _Carved(
                error: error != null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 11,
                  ),
                  child: Semantics(
                    label: l10n.settingsShowcaseDays,
                    child: TextField(
                      key: const ValueKey('settings-threshold'),
                      controller: controller,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(2),
                      ],
                      style: bodyStyle(size: 18, weight: FontWeight.w600),
                      decoration: const InputDecoration.collapsed(
                        hintText: null,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 52,
              child: ComeloRaisedButton(
                key: const ValueKey('settings-more'),
                label: '+',
                semanticLabel: l10n.countMore,
                onPressed: () => onStep(1),
              ),
            ),
            Text(
              l10n.settingsDaysUnit,
              style: bodyStyle(color: context.palette.inkMuted),
            ),
          ],
        ),
        if (error != null) ...[const SizedBox(height: 6), NoteError(error)],
        const SizedBox(height: 6),
        SheetHint(l10n.settingsShowcaseHint),
      ],
    );
  }
}

/// A switch carved into the paper: on, the groove is dark wood and the
/// knob slides right. The whole line toggles it.
class _PaperSwitch extends StatelessWidget {
  const _PaperSwitch({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      toggled: value,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Expanded(
                child: Text(label, style: bodyStyle(weight: FontWeight.w600)),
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

/// The most time zones listed at once; writing more narrows the list.
const _shownZones = 30;

/// Every time zone of the database, by name.
List<String> timeZoneNames() =>
    tz.timeZoneDatabase.locations.keys.toList()..sort();

/// The time zones whose name holds [query], spaces read as underscores,
/// whatever the case.
List<String> matchingZones(List<String> zones, String query) {
  final wanted = query.trim().toLowerCase().replaceAll(' ', '_');
  if (wanted.isEmpty) return zones;
  return [
    for (final zone in zones)
      if (zone.toLowerCase().contains(wanted)) zone,
  ];
}

/// Searches a time zone by name; pops the one chosen.
class _TimezoneSheet extends StatefulWidget {
  const _TimezoneSheet({required this.current});

  final String current;

  @override
  State<_TimezoneSheet> createState() => _TimezoneSheetState();
}

class _TimezoneSheetState extends State<_TimezoneSheet> {
  final _query = TextEditingController();
  late final List<String> _zones = timeZoneNames();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final matches = matchingZones(_zones, _query.text);
    // The zone in use first, while it matches.
    final ordered = [
      if (matches.contains(widget.current)) widget.current,
      for (final zone in matches)
        if (zone != widget.current) zone,
    ];
    final shown = ordered.take(_shownZones).toList();
    final navigator = Navigator.of(context);
    return PaperSheet(
      children: [
        SheetTitle(l10n.settingsTimezone),
        const SizedBox(height: 12),
        NoteField(
          key: const ValueKey('settings-timezone-search'),
          label: l10n.settingsTimezoneSearch,
          controller: _query,
          placeholder: 'Europe/Rome',
          textInputAction: TextInputAction.search,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: SheetHint(l10n.settingsTimezoneNone),
          ),
        for (final zone in shown)
          Semantics(
            button: true,
            selected: zone == widget.current,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => navigator.pop(zone),
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: palette.paperLine)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        zone,
                        style: bodyStyle(
                          weight: zone == widget.current
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                    if (zone == widget.current)
                      Icon(Icons.check, size: 20, color: palette.ink),
                  ],
                ),
              ),
            ),
          ),
        if (ordered.length > shown.length) ...[
          const SizedBox(height: 8),
          SheetHint(l10n.settingsTimezoneMore(ordered.length - shown.length)),
        ],
        const SizedBox(height: 12),
        ComeloRaisedButton(
          label: l10n.cancel,
          onPressed: () => navigator.pop(),
        ),
      ],
    );
  }
}
