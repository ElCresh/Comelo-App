// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get useSoonTitle => 'Use soon';

  @override
  String get restOfPantry => 'The rest of the pantry';

  @override
  String get showcaseEmpty => 'Nothing to use up soon';

  @override
  String get expired => 'Expired';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count days',
      one: 'in 1 day',
    );
    return '$_temp0';
  }

  @override
  String get noDate => 'No date';

  @override
  String get searchHint => 'Search a product…';

  @override
  String get actionUsedUp => 'Used up';

  @override
  String get actionUseSome => 'Use some';

  @override
  String get actionThrownAway => 'Thrown away';

  @override
  String get actionMove => 'Move';

  @override
  String get actionEdit => 'Edit';

  @override
  String get searchNoResults => 'No products found';
}
