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
  String get wholePantry => 'Tutta la dispensa';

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

  @override
  String get welcomeTagline => 'La dispensa e le scadenze, sotto controllo.';

  @override
  String get signIn => 'Accedi';

  @override
  String get createAccount => 'Crea account';

  @override
  String get registrationClosed =>
      'Su questo server le registrazioni sono chiuse.';

  @override
  String get sessionExpired => 'La sessione è scaduta. Accedi di nuovo.';

  @override
  String get signInLead => 'Inserisci la tua email e la password.';

  @override
  String get emailLabel => 'Indirizzo email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get invalidCredentials => 'Email o password non corretti';

  @override
  String get forgotPassword => 'Password dimenticata?';

  @override
  String get twoFactorTitle => 'Codice di accesso';

  @override
  String get twoFactorLead =>
      'Inserisci il codice mostrato dalla tua app di autenticazione.';

  @override
  String get twoFactorAppCodeLabel => 'Codice dell\'app di autenticazione';

  @override
  String get twoFactorRecoveryCodeLabel => 'Codice di recupero';

  @override
  String get useRecoveryCode => 'Usa un codice di recupero';

  @override
  String get useAppCode => 'Usa il codice dell\'app';

  @override
  String get invalidTwoFactorCode => 'Codice non corretto';

  @override
  String get confirm => 'Conferma';

  @override
  String get registerLead => 'Inserisci i tuoi dati per creare un account.';

  @override
  String get nameLabel => 'Nome';

  @override
  String get haveAccountSignIn => 'Hai già un account? Accedi';

  @override
  String get sourceCode => 'Codice sorgente';

  @override
  String get noConnection => 'Nessuna connessione. Riprova.';

  @override
  String get tooManyAttempts => 'Troppi tentativi, riprova tra poco.';

  @override
  String get householdInUse => 'In uso';

  @override
  String get serverUnreachable => 'Impossibile raggiungere il server.';

  @override
  String get retry => 'Riprova';

  @override
  String get chooseHousehold => 'Scegli la casa';

  @override
  String get chooseHouseholdLead =>
      'Ogni casa ha la sua dispensa. Puoi cambiarla quando vuoi.';

  @override
  String get changeHousehold => 'Cambia casa';

  @override
  String householdGone(String name) {
    return 'Non fai più parte di $name.';
  }

  @override
  String get householdGoneUnnamed => 'Non fai più parte di una delle tue case.';

  @override
  String get noHouseholds => 'Non fai ancora parte di nessuna casa.';

  @override
  String get noHouseholdsLead =>
      'Quando entrerai in una casa, qui vedrai la sua dispensa.';

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count confezioni',
      one: '1 confezione',
    );
    return '$_temp0';
  }

  @override
  String get menu => 'Menu';

  @override
  String get signOut => 'Esci';

  @override
  String get signOutQuestion => 'Vuoi uscire?';

  @override
  String get signOutLead =>
      'Tutto ciò che Comelo tiene su questo telefono verrà cancellato, comprese le modifiche non ancora inviate. La dispensa resta sul server.';

  @override
  String get cancel => 'Annulla';

  @override
  String get noticeInsufficientCount =>
      'Ne restavano meno: le altre erano già state tolte.';

  @override
  String get noticeItemGone => 'Questo prodotto non è più in dispensa.';

  @override
  String get noticeUnknownProduct => 'Questo prodotto non esiste più.';

  @override
  String get noticeUnknownPlace => 'Quel posto non esiste più.';

  @override
  String get noticePlaceDeleted => 'Quel posto è stato eliminato.';

  @override
  String get noticePlaceNotEmpty =>
      'In questo posto ci sono ancora prodotti: spostali o usali prima.';

  @override
  String get noticeIdConflict => 'Questo posto esiste già.';

  @override
  String get noticeSamePlace => 'È già in quel posto.';

  @override
  String get noticeTargetMismatch =>
      'Nel frattempo quel posto è cambiato. Riprova.';

  @override
  String get noticeAlreadyOpened => 'Questa confezione è già aperta.';

  @override
  String get noticeNotOpened => 'Questa confezione non è aperta.';

  @override
  String get noticeOpenedOnRequired => 'Serve la data di apertura.';

  @override
  String get noticeInvalidBarcode => 'Questo codice a barre non è valido.';

  @override
  String get noticeBarcodeInUse =>
      'Un altro prodotto ha già questo codice a barre.';

  @override
  String get noticeInvalidData =>
      'Un prodotto deve avere un nome o un codice a barre.';

  @override
  String get noticeNotSaved => 'La modifica non è stata salvata. Riprova.';

  @override
  String get notSynced => 'Non sincronizzato';

  @override
  String notSyncedFor(String age) {
    return 'Non sincronizzato · $age';
  }

  @override
  String syncAgeMinutes(int count) {
    return 'da $count min';
  }

  @override
  String syncAgeHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'da $count ore',
      one: 'da 1 ora',
    );
    return '$_temp0';
  }

  @override
  String syncAgeDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'da $count giorni',
      one: 'da 1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get syncNow => 'Sincronizza ora';
}
