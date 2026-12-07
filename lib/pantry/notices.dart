// What the person is told about an operation the server did not apply as
// sent. The texts are the ones of the web (OperationNotice).

import '../l10n/app_localizations.dart';
import '../sync/rules/state.dart';

/// The text for [outcome]: null for `applied` and `duplicate`, else the
/// text of its reason, or a generic one for a reason unknown here.
String? noticeFor(AppLocalizations l10n, OperationOutcome outcome) {
  switch (outcome.status) {
    case OperationStatus.applied:
    case OperationStatus.duplicate:
      return null;
    case OperationStatus.reduced:
    case OperationStatus.rejected:
      return switch (outcome.reason) {
        'insufficient_count' => l10n.noticeInsufficientCount,
        'unknown_item' || 'item_closed' => l10n.noticeItemGone,
        'unknown_product' => l10n.noticeUnknownProduct,
        'unknown_place' => l10n.noticeUnknownPlace,
        'place_deleted' => l10n.noticePlaceDeleted,
        'place_not_empty' => l10n.noticePlaceNotEmpty,
        'id_conflict' => l10n.noticeIdConflict,
        'same_place' => l10n.noticeSamePlace,
        'target_mismatch' => l10n.noticeTargetMismatch,
        'already_opened' => l10n.noticeAlreadyOpened,
        'not_opened' => l10n.noticeNotOpened,
        'opened_on_required' => l10n.noticeOpenedOnRequired,
        'invalid_barcode' => l10n.noticeInvalidBarcode,
        'barcode_in_use' => l10n.noticeBarcodeInUse,
        'invalid_data' => l10n.noticeInvalidData,
        _ => l10n.noticeNotSaved,
      };
  }
}
