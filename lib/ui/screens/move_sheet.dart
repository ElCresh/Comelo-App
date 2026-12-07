import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/pantry_item.dart';
import '../../domain/place.dart';
import '../../l10n/app_localizations.dart';
import '../theme/comelo_theme.dart';
import '../widgets/count_stepper.dart';
import '../widgets/item_sheet.dart';
import '../widgets/paper_sheet.dart';
import '../widgets/pinned_note.dart';
import '../widgets/place_tag.dart';

/// Opens the sheet that moves [count] packages of [row] to another place.
/// A tap on a place moves them at once and closes the sheet.
Future<void> showMoveSheet(
  BuildContext context,
  PantryItem row, {
  int count = 1,
}) => showPaperSheet<void>(
  context,
  (context) => MoveSheet(row: row, count: count),
);

/// The places a row can move to, each a tag of its material; the counter
/// starts from the one of the item sheet.
class MoveSheet extends ConsumerStatefulWidget {
  const MoveSheet({super.key, required this.row, this.count = 1});

  final PantryItem row;
  final int count;

  @override
  ConsumerState<MoveSheet> createState() => _MoveSheetState();
}

class _MoveSheetState extends ConsumerState<MoveSheet>
    with RowSheetState<MoveSheet> {
  late int _count = widget.count;
  bool _busy = false;

  @override
  PantryItem get openedRow => widget.row;

  Future<void> _moveTo(PantryItem row, int count, Place place) async {
    if (_busy) return;
    setState(() => _busy = true);
    await act((a) => a.move(row, count, place.id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final data = watchRow();
    final row = data.row;
    final count = _count.clamp(1, row.count);
    final here = data.places.where((p) => p.id == row.placeId).firstOrNull;
    final others = [
      for (final p in data.places)
        if (p.id != row.placeId) p,
    ];
    final details = [
      row.name,
      if (here != null) l10n.moveNowIn(here.name),
      ?(row.quantity ?? countLabel(context, row)),
    ].join('  ·  ');

    return PaperSheet(
      children: [
        SheetTitle(l10n.actionMove),
        const SizedBox(height: 4),
        Text(details, style: bodyStyle(color: ComeloColors.inkMuted)),
        if (row.count > 1) ...[
          const SizedBox(height: 16),
          CountStepper(
            value: count,
            max: row.count,
            onChanged: (value) => setState(() => _count = value),
          ),
        ],
        const SizedBox(height: 18),
        SheetLabel(l10n.moveWhere),
        const SizedBox(height: 10),
        if (others.isEmpty)
          Text(l10n.moveNoOtherPlace, style: bodyStyle())
        else
          for (final place in others) ...[
            PlaceTag(
              key: ValueKey('move-to-${place.id}'),
              place: place,
              onTap: _busy ? null : () => _moveTo(row, count, place),
            ),
            const SizedBox(height: 10),
          ],
        if (others.isNotEmpty) SheetHint(l10n.moveHint),
        const SizedBox(height: 6),
        NoteLink(l10n.cancel, onTap: closeSheet),
      ],
    );
  }
}
