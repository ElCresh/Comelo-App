// The name of one piece of a multipack, by the shape of its product: a jar
// of a 4-jar package, a bottle of a 6-bottle one. Shapes without a better
// word say "piece". The texts are the ones of the web (PieceName).

import '../domain/pantry_item.dart';
import '../l10n/app_localizations.dart';

/// The noun for [count] pieces of a product drawn as [shape], in the form
/// that agrees with [count].
String pieceNoun(AppLocalizations l10n, PackageShape shape, int count) =>
    switch (shape) {
      PackageShape.jar => l10n.pieceJar(count),
      PackageShape.bottle => l10n.pieceBottle(count),
      PackageShape.can => l10n.pieceCan(count),
      _ => l10n.piecePiece(count),
    };

/// The plural noun, for a sentence about several pieces ("Split into jars").
String piecesOf(AppLocalizations l10n, PackageShape shape) =>
    pieceNoun(l10n, shape, 2);

/// The count with its noun: "8 jars".
String pieceAmount(AppLocalizations l10n, PackageShape shape, int count) =>
    '$count ${pieceNoun(l10n, shape, count)}';

/// "8 jars of 125 g", or "8 jars" when the quantity of a piece is not known.
String pieceAmountOf(
  AppLocalizations l10n,
  PackageShape shape,
  int count,
  String? unitQuantity,
) {
  final amount = pieceAmount(l10n, shape, count);
  return unitQuantity == null
      ? amount
      : l10n.pieceAmountOf(amount, unitQuantity);
}

/// [text] with its first letter in capitals.
String capitalized(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

final _whole = RegExp(r'^[0-9]+$');

/// The pieces per package written in [text]: a whole number from 1 to 99,
/// or null when [text] is anything else.
int? parseUnitsPerPackage(String text) {
  final trimmed = text.trim();
  if (!_whole.hasMatch(trimmed)) return null;
  final units = int.tryParse(trimmed);
  return units == null || units < 1 || units > 99 ? null : units;
}
