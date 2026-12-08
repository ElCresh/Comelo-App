// What the person is told about an operation the server did not apply as
// sent. The texts are the ones of the web (OperationNotice).

import '../domain/pantry_item.dart';
import '../l10n/app_localizations.dart';
import '../sync/rules/state.dart';
import 'piece_name.dart';

/// The text for [outcome]: null for `applied` and `duplicate`, else the
/// text of its reason, or a generic one for a reason unknown here. When the
/// operation was on items that count pieces, the text names the pieces.
String? noticeFor(AppLocalizations l10n, OperationOutcome outcome) {
  switch (outcome.status) {
    case OperationStatus.applied:
    case OperationStatus.duplicate:
      return null;
    case OperationStatus.reduced:
    case OperationStatus.rejected:
      final shape = outcome.pieceShape;
      final pieces = shape == null
          ? null
          : piecesOf(l10n, PackageShape.fromAsset(shape));
      return switch (outcome.reason) {
        'insufficient_count' =>
          pieces == null
              ? l10n.noticeInsufficientCount
              : l10n.noticeInsufficientPieces(pieces),
        'unknown_item' || 'item_closed' => l10n.noticeItemGone,
        'unknown_product' => l10n.noticeUnknownProduct,
        'unknown_place' => l10n.noticeUnknownPlace,
        'place_deleted' => l10n.noticePlaceDeleted,
        'place_not_empty' => l10n.noticePlaceNotEmpty,
        // The id of a new place is the only id the person can collide with,
        // but a split makes ids too.
        'id_conflict' when outcome.operationType == 'item.split' =>
          l10n.noticeNotSaved,
        'id_conflict' => l10n.noticeIdConflict,
        'same_place' => l10n.noticeSamePlace,
        'target_mismatch' => l10n.noticeTargetMismatch,
        'already_opened' =>
          pieces == null
              ? l10n.noticeAlreadyOpened
              : l10n.noticeAlreadyOpenedPieces,
        'not_opened' =>
          pieces == null ? l10n.noticeNotOpened : l10n.noticeNotOpenedPieces,
        'already_split' => l10n.noticeAlreadySplit,
        'opened_on_required' => l10n.noticeOpenedOnRequired,
        'invalid_barcode' => l10n.noticeInvalidBarcode,
        'barcode_in_use' => l10n.noticeBarcodeInUse,
        'invalid_data' => l10n.noticeInvalidData,
        _ => l10n.noticeNotSaved,
      };
  }
}
