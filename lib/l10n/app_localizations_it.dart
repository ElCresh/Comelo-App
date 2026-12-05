// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get useSoonTitle => 'Da usare presto';

  @override
  String get restOfPantry => 'Il resto della dispensa';

  @override
  String get showcaseEmpty => 'Niente da consumare a breve';

  @override
  String get expired => 'Scaduto';

  @override
  String get today => 'Oggi';

  @override
  String get tomorrow => 'Domani';

  @override
  String inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tra $count giorni',
      one: 'tra 1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get noDate => 'Senza data';

  @override
  String get searchHint => 'Cerca un prodotto…';

  @override
  String get actionUsedUp => 'Consumato';

  @override
  String get actionUseSome => 'Usane una parte';

  @override
  String get actionThrownAway => 'Buttato';

  @override
  String get actionMove => 'Sposta';

  @override
  String get actionEdit => 'Modifica';

  @override
  String get searchNoResults => 'Nessun prodotto trovato';
}
