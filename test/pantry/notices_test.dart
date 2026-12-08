import 'dart:convert';
import 'dart:io';

import 'package:comelo/l10n/app_localizations.dart';
import 'package:comelo/pantry/notices.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The reasons of `OperationNotice::message` on the web, with the ARB key
/// of each.
const reasonKeys = {
  'insufficient_count': 'noticeInsufficientCount',
  'unknown_item': 'noticeItemGone',
  'item_closed': 'noticeItemGone',
  'unknown_product': 'noticeUnknownProduct',
  'unknown_place': 'noticeUnknownPlace',
  'place_deleted': 'noticePlaceDeleted',
  'place_not_empty': 'noticePlaceNotEmpty',
  'id_conflict': 'noticeIdConflict',
  'same_place': 'noticeSamePlace',
  'target_mismatch': 'noticeTargetMismatch',
  'already_opened': 'noticeAlreadyOpened',
  'not_opened': 'noticeNotOpened',
  'opened_on_required': 'noticeOpenedOnRequired',
  'invalid_barcode': 'noticeInvalidBarcode',
  'barcode_in_use': 'noticeBarcodeInUse',
  'invalid_data': 'noticeInvalidData',
};

/// The texts of the web, in English and from `lang/it.json`.
const texts = {
  'en': {
    'insufficient_count':
        'Fewer packages were left than that: the others had already been taken.',
    'unknown_item': 'This product is no longer in the pantry.',
    'item_closed': 'This product is no longer in the pantry.',
    'unknown_product': 'This product no longer exists.',
    'unknown_place': 'That place no longer exists.',
    'place_deleted': 'That place has been deleted.',
    'place_not_empty': 'This place still has products: move or use them first.',
    'id_conflict': 'That place already exists.',
    'same_place': 'It is already in that place.',
    'target_mismatch': 'That place changed in the meantime. Try again.',
    'already_opened': 'This package is already open.',
    'not_opened': 'This package is not open.',
    'opened_on_required': 'The opening date is needed.',
    'invalid_barcode': 'This barcode is not valid.',
    'barcode_in_use': 'Another product already has this barcode.',
    'invalid_data': 'A product needs a name or a barcode.',
    null: 'The change was not saved. Try again.',
  },
  'it': {
    'insufficient_count': 'Ne restavano meno: le altre erano già state tolte.',
    'unknown_item': 'Questo prodotto non è più in dispensa.',
    'item_closed': 'Questo prodotto non è più in dispensa.',
    'unknown_product': 'Questo prodotto non esiste più.',
    'unknown_place': 'Quel posto non esiste più.',
    'place_deleted': 'Quel posto è stato eliminato.',
    'place_not_empty':
        'In questo posto ci sono ancora prodotti: spostali o usali prima.',
    'id_conflict': 'Questo posto esiste già.',
    'same_place': 'È già in quel posto.',
    'target_mismatch': 'Nel frattempo quel posto è cambiato. Riprova.',
    'already_opened': 'Questa confezione è già aperta.',
    'not_opened': 'Questa confezione non è aperta.',
    'opened_on_required': 'Serve la data di apertura.',
    'invalid_barcode': 'Questo codice a barre non è valido.',
    'barcode_in_use': 'Un altro prodotto ha già questo codice a barre.',
    'invalid_data': 'Un prodotto deve avere un nome o un codice a barre.',
    null: 'La modifica non è stata salvata. Riprova.',
  },
};

OperationOutcome outcome(OperationStatus status, [String? reason]) =>
    OperationOutcome(operationId: 'op-1', status: status, reason: reason);

void main() {
  for (final language in ['en', 'it']) {
    group(language, () {
      late AppLocalizations l10n;

      setUpAll(() async {
        l10n = await AppLocalizations.delegate.load(Locale(language));
      });

      test('the ARB file has a key for every reason', () async {
        final arb =
            jsonDecode(await File('lib/l10n/app_$language.arb').readAsString())
                as Map<String, Object?>;
        for (final key in {...reasonKeys.values, 'noticeNotSaved'}) {
          expect(arb[key], isA<String>(), reason: key);
        }
      });

      test('every reason has the text of the web', () {
        for (final reason in reasonKeys.keys) {
          for (final status in [
            OperationStatus.rejected,
            OperationStatus.reduced,
          ]) {
            expect(
              noticeFor(l10n, outcome(status, reason)),
              texts[language]![reason],
              reason: '$status $reason',
            );
          }
        }
      });

      test('an unknown or missing reason has the generic text', () {
        final generic = texts[language]![null];
        expect(
          noticeFor(l10n, outcome(OperationStatus.rejected, 'new_reason')),
          generic,
        );
        expect(noticeFor(l10n, outcome(OperationStatus.rejected)), generic);
        expect(noticeFor(l10n, outcome(OperationStatus.reduced)), generic);
      });

      test('the reasons of a split and of pieces have the text of the web', () {
        const expected = {
          'en': {
            'already_split': 'This was already split.',
            'insufficient_count':
                'Fewer jars were left than that: the rest had already been '
                'taken.',
            'already_opened': 'This product is already open.',
            'not_opened': 'This product is not open.',
          },
          'it': {
            'already_split': 'È già stato diviso.',
            'insufficient_count':
                'Restavano meno vasetti: il resto era già stato tolto.',
            'already_opened': 'Questo prodotto è già aperto.',
            'not_opened': 'Questo prodotto non è aperto.',
          },
        };
        for (final MapEntry(key: reason, value: text)
            in expected[language]!.entries) {
          expect(
            noticeFor(
              l10n,
              OperationOutcome(
                operationId: 'op-1',
                status: OperationStatus.rejected,
                reason: reason,
                pieceShape: 'jar',
              ),
            ),
            text,
            reason: reason,
          );
        }
      });

      test('the pieces take the noun of the shape of the product', () {
        const nouns = {
          'en': {'bottle': 'bottles', 'can': 'cans', 'box': 'pieces'},
          'it': {'bottle': 'bottiglie', 'can': 'lattine', 'box': 'pezzi'},
        };
        for (final MapEntry(key: shape, value: noun)
            in nouns[language]!.entries) {
          expect(
            noticeFor(
              l10n,
              OperationOutcome(
                operationId: 'op-1',
                status: OperationStatus.reduced,
                reason: 'insufficient_count',
                pieceShape: shape,
              ),
            ),
            contains(noun),
            reason: shape,
          );
        }
      });

      test('an id conflict of a split is the generic notice, not a place', () {
        for (final status in [
          OperationStatus.rejected,
          OperationStatus.reduced,
        ]) {
          expect(
            noticeFor(
              l10n,
              OperationOutcome(
                operationId: 'op-1',
                status: status,
                reason: 'id_conflict',
                operationType: 'item.split',
              ),
            ),
            texts[language]![null],
          );
        }
        expect(
          noticeFor(
            l10n,
            OperationOutcome(
              operationId: 'op-1',
              status: OperationStatus.rejected,
              reason: 'id_conflict',
              operationType: 'place.create',
            ),
          ),
          texts[language]!['id_conflict'],
        );
      });

      test('applied and duplicate have no notice', () {
        expect(noticeFor(l10n, outcome(OperationStatus.applied)), isNull);
        expect(
          noticeFor(l10n, outcome(OperationStatus.duplicate, 'same_place')),
          isNull,
        );
      });
    });
  }
}
