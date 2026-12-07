import 'dart:async';

import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/place.dart';
import '../../l10n/app_localizations.dart';
import '../../pantry/actions.dart';
import '../../pantry/pantry_view.dart';
import '../../sync/rules/operation_validators.dart';
import '../theme/comelo_theme.dart';
import '../widgets/item_sheet.dart';
import '../widgets/note_field.dart';
import '../widgets/paper_sheet.dart';
import '../widgets/place_tag.dart';
import '../widgets/sheet_state.dart';

/// Opens the places of the household: their order on the pad, their names
/// and types, a new place.
Future<void> showPlacesSheet(BuildContext context) =>
    showPaperSheet<void>(context, (context) => const PlacesSheet());

/// The id edited while a new place is being written.
const _newPlace = '';

/// The places in the order of the pad. Dragging a handle reorders them; the
/// pencil opens a place for editing; an empty place can be deleted. Every
/// change is queued at once and shows at once.
class PlacesSheet extends ConsumerStatefulWidget {
  const PlacesSheet({super.key});

  @override
  ConsumerState<PlacesSheet> createState() => _PlacesSheetState();
}

class _PlacesSheetState extends ConsumerState<PlacesSheet>
    with SheetState<PlacesSheet> {
  final _name = TextEditingController();

  /// The place open for editing, [_newPlace] for a new one, else null.
  String? _editing;
  PlaceType _type = PlaceType.other;
  bool _showErrors = false;

  /// The order of a drag, kept until the shown state follows it.
  List<String>? _order;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _edit(Place? place) {
    setState(() {
      _editing = place?.id ?? _newPlace;
      _name.text = place?.name ?? '';
      _type = place?.type ?? PlaceType.other;
      _showErrors = false;
    });
  }

  void _closeEditor() => setState(() {
    _editing = null;
    _showErrors = false;
  });

  /// The error of the name field, or null.
  String? _nameError(AppLocalizations l10n) {
    final name = _name.text.trim();
    if (name.isEmpty) return l10n.nameRequired;
    return isValidPlaceField('name', name) ? null : l10n.textTooLong;
  }

  Future<void> _save(Place? place) async {
    if (busy) return;
    final l10n = AppLocalizations.of(context)!;
    if (_nameError(l10n) != null) {
      setState(() => _showErrors = true);
      return;
    }
    final name = _name.text.trim();
    final outcome = await runAction((actions) async {
      if (place == null) {
        await actions.createPlace(name, _type);
      } else {
        await actions.updatePlace(
          place.id,
          name: name == place.name ? null : name,
          type: _type == place.type ? null : _type,
        );
      }
    });
    _afterEdit(outcome);
  }

  Future<void> _delete(Place place) async {
    // A place that something was put in meanwhile stays (invalid).
    _afterEdit(await runAction((actions) => actions.deletePlace(place.id)));
  }

  /// Closes the editor once its action is queued or can no longer be; after
  /// an unexpected failure it stays open, usable again.
  void _afterEdit(SheetActionOutcome outcome) {
    if (!mounted) return;
    switch (outcome) {
      case SheetActionOutcome.done || SheetActionOutcome.invalid:
        _closeEditor();
      case SheetActionOutcome.failed || SheetActionOutcome.skipped:
        break;
    }
  }

  /// Moves the place at [from] of [places] to [to] and gives every place
  /// whose position changes its new one. The positions in use are kept,
  /// handed out in the new order; when two places share one, the places
  /// are numbered from 0.
  void _reorder(List<Place> places, int from, int to) {
    if (to > from) to -= 1;
    if (to == from) return;
    final moved = [...places];
    moved.insert(to, moved.removeAt(from));
    final positions = [for (final p in places) p.position]..sort();
    final distinct = positions.toSet().length == positions.length;
    setState(() => _order = [for (final p in moved) p.id]);
    final changed = <String, int>{};
    for (final (i, place) in moved.indexed) {
      final position = distinct ? positions[i] : i;
      if (place.position != position) changed[place.id] = position;
    }
    // One gesture: the new positions are queued together.
    unawaited(ref.read(pantryActionsProvider).reorderPlaces(changed));
  }

  /// [places] in the order of the last drag, until the shown state has it.
  List<Place> _ordered(List<Place> places) {
    final order = _order;
    if (order == null) return places;
    final ids = [for (final p in places) p.id];
    if (listEquals(ids, order)) {
      _order = null;
      return places;
    }
    int rank(Place p) {
      final i = order.indexOf(p.id);
      return i < 0 ? order.length : i;
    }

    return [...places]..sort((a, b) => rank(a).compareTo(rank(b)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final householdId = watchHouseholdId();
    final shown = householdId == null
        ? null
        : ref.watch(shownStateProvider(householdId)).valueOrNull;
    if (shown == null) {
      return PaperSheet(children: [SheetTitle(l10n.placesTitle)]);
    }

    final view = pantryView(shown);
    final places = _ordered(view.places);
    final rows = <String, int>{};
    for (final row in view.items) {
      rows[row.placeId] = (rows[row.placeId] ?? 0) + 1;
    }
    bool isEmpty(Place p) =>
        !shown.items.any((i) => i.placeId == p.id && !i.closed);

    final editing = _editing;
    final edited = places.where((p) => p.id == editing).firstOrNull;
    if (editing != null && editing != _newPlace && edited == null) {
      // Deleted meanwhile, here or on another device.
      _editing = null;
    }
    final muted = bodyStyle(color: ComeloColors.inkMuted);

    Widget editor(Place? place) => _PlaceEditor(
      name: _name,
      type: _type,
      nameError: _showErrors ? _nameError(l10n) : null,
      enabled: !busy,
      onNameChanged: (_) {
        if (_showErrors) setState(() {});
      },
      onType: (type) => setState(() => _type = type),
      onSave: () => _save(place),
      onDelete: place != null && isEmpty(place) ? () => _delete(place) : null,
    );

    return PaperSheet(
      children: [
        SheetTitle(l10n.placesTitle),
        const SizedBox(height: 4),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: '${l10n.placesReorderBefore} '),
              const WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Icon(
                  Icons.drag_handle,
                  size: 18,
                  color: ComeloColors.inkMuted,
                ),
              ),
              TextSpan(text: ' ${l10n.placesReorderAfter}'),
            ],
          ),
          style: muted,
        ),
        const SizedBox(height: 14),
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          proxyDecorator: (child, _, _) =>
              Material(type: MaterialType.transparency, child: child),
          onReorder: (from, to) => _reorder(places, from, to),
          children: [
            for (final (i, place) in places.indexed)
              Padding(
                key: ValueKey('places-row-${place.id}'),
                padding: const EdgeInsets.only(bottom: 10),
                child: _PlaceRow(
                  index: i,
                  place: place,
                  count: l10n.placeProductCount(rows[place.id] ?? 0),
                  editor: place.id == editing ? editor(place) : null,
                  onEdit: () => _edit(place),
                  onClose: _closeEditor,
                ),
              ),
          ],
        ),
        if (editing == _newPlace)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _PlaceRow(
              place: null,
              count: '',
              editor: editor(null),
              onEdit: () {},
              onClose: _closeEditor,
            ),
          ),
        if (edited != null) ...[
          SheetHint(
            isEmpty(edited)
                ? l10n.placeDeleteEmpty(edited.name)
                : l10n.placeDeleteNotEmpty(edited.name),
          ),
          const SizedBox(height: 6),
        ],
        if (editing != _newPlace) ...[
          const SizedBox(height: 10),
          ComeloRaisedButton(
            label: l10n.placeNew,
            onPressed: busy ? null : () => _edit(null),
          ),
        ],
      ],
    );
  }
}

/// One place of the list: its drag handle, its tag (or its [editor] when
/// open) and the pencil that opens it. A new place, still unsaved, has
/// no [place] and no handle.
class _PlaceRow extends StatelessWidget {
  const _PlaceRow({
    this.index = 0,
    required this.place,
    required this.count,
    required this.editor,
    required this.onEdit,
    required this.onClose,
  });

  final int index;
  final Place? place;
  final String count;
  final Widget? editor;
  final VoidCallback onEdit;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final place = this.place;
    final editor = this.editor;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 34,
          height: 48,
          child: place == null
              ? null
              : ReorderableDragStartListener(
                  key: ValueKey('places-handle-${place.id}'),
                  index: index,
                  child: Icon(
                    Icons.drag_handle,
                    color: ComeloColors.inkMuted,
                    semanticLabel: l10n.placeMove(place.name),
                  ),
                ),
        ),
        Expanded(
          child:
              editor ??
              PlaceTag(
                place: place!,
                trailing: count,
                textSize: 17,
                minHeight: 48,
                onTap: onEdit,
              ),
        ),
        SizedBox(
          width: 44,
          height: 48,
          child: editor != null
              ? IconButton(
                  key: const ValueKey('places-close'),
                  tooltip: l10n.cancel,
                  icon: const Icon(
                    Icons.close,
                    size: 21,
                    color: ComeloColors.ink,
                  ),
                  onPressed: onClose,
                )
              : IconButton(
                  key: ValueKey('places-edit-${place!.id}'),
                  tooltip: l10n.placeEdit(place.name),
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 21,
                    color: ComeloColors.ink,
                  ),
                  onPressed: onEdit,
                ),
        ),
      ],
    );
  }
}

/// The form of a place, on a label stuck on the sheet: its name, its type
/// and, for an empty place, the way to delete it.
class _PlaceEditor extends StatelessWidget {
  const _PlaceEditor({
    required this.name,
    required this.type,
    required this.nameError,
    required this.enabled,
    required this.onNameChanged,
    required this.onType,
    required this.onSave,
    required this.onDelete,
  });

  final TextEditingController name;
  final PlaceType type;
  final String? nameError;
  final bool enabled;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<PlaceType> onType;
  final VoidCallback onSave;

  /// Null when the place cannot be deleted.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget chip(PlaceType t, String label) => PlaceTag(
      key: ValueKey('place-type-${t.name}'),
      place: Place(id: t.name, name: label, type: t, position: 0),
      selected: t == type,
      textSize: 14,
      minHeight: 40,
      onTap: enabled ? () => onType(t) : null,
    );
    const gap = SizedBox(height: 6);
    final save = ComeloRaisedButton(
      label: l10n.save,
      primary: true,
      onPressed: enabled ? onSave : null,
    );
    final onDelete = this.onDelete;
    final delete = onDelete == null
        ? null
        : _DeleteLink(l10n.delete, onTap: enabled ? onDelete : null);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: ComeloColors.label,
        borderRadius: BorderRadius.circular(ComeloRadii.label),
        border: Border.all(color: ComeloColors.labelBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            offset: Offset(1, 2),
            blurRadius: 3,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NoteField(
            label: l10n.placeNameLabel,
            controller: name,
            error: nameError,
            textInputAction: TextInputAction.done,
            onChanged: onNameChanged,
            onSubmitted: (_) => onSave(),
          ),
          const SizedBox(height: 12),
          SheetLabel(l10n.placeTypeLabel),
          const SizedBox(height: 8),
          SheetPair(
            first: chip(PlaceType.fridge, l10n.placeTypeFridge),
            second: chip(PlaceType.freezer, l10n.placeTypeFreezer),
          ),
          gap,
          SheetPair(
            first: chip(PlaceType.pantry, l10n.placeTypePantry),
            second: chip(PlaceType.other, l10n.placeTypeOther),
          ),
          const SizedBox(height: 14),
          if (largeText(context)) ...[
            save,
            if (delete != null) ...[const SizedBox(height: 8), delete],
          ] else
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: delete,
                  ),
                ),
                const SizedBox(width: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 110),
                  child: save,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// The red link that deletes a place, with its bin.
class _DeleteLink extends StatelessWidget {
  const _DeleteLink(this.text, {required this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    child: GestureDetector(
      key: const ValueKey('place-delete'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.delete_outline,
              size: 20,
              color: ComeloColors.urgent,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                text,
                style:
                    bodyStyle(
                      color: ComeloColors.urgent,
                      size: 14,
                      weight: FontWeight.w600,
                    ).copyWith(
                      decoration: TextDecoration.underline,
                      decorationColor: ComeloColors.urgent,
                    ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
