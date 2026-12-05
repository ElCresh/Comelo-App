import 'package:flutter/material.dart';

import '../../domain/pantry_item.dart';
import '../../domain/place.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/item_sheet.dart';
import '../widgets/note_pad.dart';
import '../widgets/showcase_shelf.dart';
import '../widgets/wood_bar.dart';

/// Main phone screen: the shelf of products to use soon above the pad with
/// the rest of the pantry.
class UseSoonScreen extends StatelessWidget {
  const UseSoonScreen({
    super.key,
    required this.places,
    required this.items,
    required this.now,
    this.thresholdDays = 7,
  });

  final List<Place> places;
  final List<PantryItem> items;
  final DateTime now;
  final int thresholdDays;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    void open(PantryItem item) => showItemSheet(context, item);

    return Scaffold(
      appBar: WoodBar(title: l10n.useSoonTitle),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ShowcaseShelf(
            items: items,
            now: now,
            thresholdDays: thresholdDays,
            onItemTap: open,
          ),
          Expanded(
            child: NotePad(
              places: places,
              items: items,
              now: now,
              thresholdDays: thresholdDays,
              onItemTap: open,
            ),
          ),
        ],
      ),
    );
  }
}
