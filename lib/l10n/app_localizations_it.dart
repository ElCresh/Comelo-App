// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get useSoonTitle => 'Da consumare a breve';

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
  String get registerNameInvalid =>
      'Inserisci un nome di al massimo 255 caratteri.';

  @override
  String get registerEmailInvalid =>
      'Email non valida o già usata da un altro account.';

  @override
  String get registerPasswordInvalid =>
      'Password troppo debole. Usa almeno 12 caratteri, con lettere maiuscole e minuscole, numeri e simboli, e non una già comparsa in una violazione di dati.';

  @override
  String get registerInvalid =>
      'I dati non sono stati accettati. Controllali e riprova.';

  @override
  String get nameLabel => 'Nome';

  @override
  String get haveAccountSignIn => 'Hai già un account? Accedi';

  @override
  String get sourceCode => 'Codice sorgente';

  @override
  String get noConnection => 'Nessuna connessione. Riprova.';

  @override
  String get linkOpenFailed => 'Impossibile aprire la pagina.';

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
  String get pantryLoadFailed => 'Non è stato possibile leggere la dispensa.';

  @override
  String get unnamedProduct => 'Senza nome';

  @override
  String get noHouseholds => 'Non fai ancora parte di nessuna casa.';

  @override
  String get noHouseholdsLead =>
      'Crea una casa qui, oppure apri il link di invito che ti ha mandato chi ne fa parte.';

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

  @override
  String get packages => 'Confezioni';

  @override
  String countOfMax(int max) {
    return 'di $max';
  }

  @override
  String get countLess => 'Una in meno';

  @override
  String get countMore => 'Una in più';

  @override
  String countLessOf(String label) {
    return 'Una in meno: $label';
  }

  @override
  String countMoreOf(String label) {
    return 'Una in più: $label';
  }

  @override
  String get countAppliesTo => 'Vale per Consumato, Buttato, Sposta ed Elimina';

  @override
  String inPantry(String quantity) {
    return 'In dispensa: $quantity';
  }

  @override
  String get addOnePack => 'Aggiungi una confezione';

  @override
  String get removeOnePack => 'Togli una confezione';

  @override
  String get actionDelete => 'Elimina (inserito per errore)';

  @override
  String get discardQuestion => 'Buttare questo prodotto?';

  @override
  String discardLead(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Segna $count confezioni di $name come buttate.',
      one: 'Segna $count confezione di $name come buttata.',
    );
    return '$_temp0';
  }

  @override
  String get discardConfirm => 'Butta';

  @override
  String get deleteQuestion => 'Eliminare questo prodotto?';

  @override
  String deleteLead(String name) {
    return 'Elimina $name solo se l\'avevi inserito per errore. Non si può annullare.';
  }

  @override
  String get delete => 'Elimina';

  @override
  String get useSomeLead =>
      'Una confezione risulterà aperta. Quanti giorni dura dopo l’apertura?';

  @override
  String get openedShelfLifeLabel => 'Giorni dopo l’apertura';

  @override
  String shelfLifeDaysRange(int max) {
    return 'Da 1 a $max giorni.';
  }

  @override
  String get openIt => 'Aprila';

  @override
  String openedOnDay(String date, String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      '1': 'Aperto l’$date',
      '8': 'Aperto l’$date',
      '11': 'Aperto l’$date',
      'other': 'Aperto il $date',
    });
    return '$_temp0';
  }

  @override
  String openedKeeps(int days, String date, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '1 giorno',
    );
    String _temp1 = intl.Intl.selectLogic(day, {
      '1': 'l’$date',
      '8': 'l’$date',
      '11': 'l’$date',
      'other': 'il $date',
    });
    return 'Dopo l’apertura dura $_temp0: scade $_temp1.';
  }

  @override
  String openedKeepsPrinted(
    int days,
    String date,
    String day,
    String printed,
    String printedDay,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '1 giorno',
    );
    String _temp1 = intl.Intl.selectLogic(day, {
      '1': 'l’$date',
      '8': 'l’$date',
      '11': 'l’$date',
      'other': 'il $date',
    });
    String _temp2 = intl.Intl.selectLogic(printedDay, {
      '1': 'l’$printed',
      '8': 'l’$printed',
      '11': 'l’$printed',
      'other': 'il $printed',
    });
    return 'Dopo l’apertura dura $_temp0: scade $_temp1 (chiuso scadeva $_temp2).';
  }

  @override
  String moveNowIn(String place) {
    return 'ora in $place';
  }

  @override
  String get moveWhere => 'In quale posto?';

  @override
  String get moveHint =>
      'Un tocco sul posto sposta le confezioni e chiude la scheda.';

  @override
  String get moveNoOtherPlace => 'Non ci sono altri posti in cui spostarlo.';

  @override
  String get save => 'Salva';

  @override
  String get expiryLabel => 'Scadenza';

  @override
  String get expiryModeDay => 'Giorno';

  @override
  String get expiryModeMonth => 'Solo mese';

  @override
  String get expiryModeNone => 'Nessuna';

  @override
  String get expiryMonthLabel => 'Mese e anno';

  @override
  String get dateDayLetters => 'GG';

  @override
  String get dateMonthLetters => 'MM';

  @override
  String get dateYearLetters => 'AAAA';

  @override
  String expiryValidUntil(String date) {
    return 'Vale fino al $date';
  }

  @override
  String get pickDate => 'Scegli una data';

  @override
  String get dateDoesNotExist => 'Questa data non esiste.';

  @override
  String dayFormatHint(String pattern) {
    return 'Scrivi la data come $pattern.';
  }

  @override
  String monthFormatHint(String pattern) {
    return 'Scrivi il mese come $pattern.';
  }

  @override
  String get editItemTitle => 'Modifica la confezione';

  @override
  String get openedTag => 'aperta';

  @override
  String get openedPackage => 'Confezione aperta';

  @override
  String get openedOnLabel => 'Aperta il';

  @override
  String get openedKeepsDaysLabel => 'Dura aperta (giorni)';

  @override
  String openedExpiresOn(String date, String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      '1': 'l’$date',
      '8': 'l’$date',
      '11': 'l’$date',
      'other': 'il $date',
    });
    return 'Da aperta scade $_temp0';
  }

  @override
  String get editProductLink => 'Modifica il prodotto (nome, marca, forma…)';

  @override
  String get editProductTitle => 'Modifica il prodotto';

  @override
  String editProductLead(String name) {
    return 'Vale per tutte le confezioni di $name';
  }

  @override
  String get productName => 'Nome';

  @override
  String get productBrand => 'Marca';

  @override
  String get productPackage => 'Confezione';

  @override
  String get productPackagePlaceholder => 'es. 500 g';

  @override
  String get productBarcode => 'Codice a barre';

  @override
  String get keepsClosedDaysLabel => 'Dura chiuso (giorni)';

  @override
  String get keepsOpenedDaysLabel => 'Dura aperto (giorni)';

  @override
  String get packageShape => 'Forma della confezione';

  @override
  String get shapeJar => 'Barattolo';

  @override
  String get shapeBottle => 'Bottiglia';

  @override
  String get shapeCan => 'Lattina';

  @override
  String get shapeBox => 'Scatola';

  @override
  String get shapeCarton => 'Cartone';

  @override
  String get shapeBag => 'Sacchetto';

  @override
  String get shapeTray => 'Vaschetta';

  @override
  String get shapeEggCarton => 'Uova';

  @override
  String get shapeGeneric => 'Generica';

  @override
  String get nameRequired => 'Scrivi un nome.';

  @override
  String get textTooLong => 'Troppo lungo.';

  @override
  String get barcodeInvalid => 'Un codice a barre ha 8, 12 o 13 cifre.';

  @override
  String get barcodeRestricted =>
      'È un codice del negozio: non identifica un prodotto.';

  @override
  String get addButton => '+ Aggiungi';

  @override
  String get addProductTitle => 'Aggiungi prodotto';

  @override
  String get addSearchHint => 'Nome o codice a barre';

  @override
  String get addCatalogHeader => 'Già avuti in casa';

  @override
  String get addSearchOff => 'Cerca su Open Food Facts';

  @override
  String get addOffSource => 'Dati da Open Food Facts (ODbL)';

  @override
  String get addOffUnavailable => 'Open Food Facts non è raggiungibile ora';

  @override
  String get addOffNothing => 'Nessun risultato su Open Food Facts.';

  @override
  String get addOffTooShort =>
      'Scrivi almeno 3 lettere per cercare anche su Open Food Facts.';

  @override
  String get addSearching => 'Ricerca su Open Food Facts…';

  @override
  String addBarcodeHeader(String code) {
    return 'Codice a barre $code';
  }

  @override
  String get addBarcodeNotFound =>
      'Open Food Facts non conosce questo codice a barre.';

  @override
  String get addNewByHand => '+ Nuovo prodotto a mano';

  @override
  String get addNewProduct => 'Nuovo prodotto';

  @override
  String get addHowMany => 'Quante confezioni';

  @override
  String get placeLabel => 'Posto';

  @override
  String get addPlaceProposed => 'Proposto: dove l’hai messo l’ultima volta';

  @override
  String get addNoPlace =>
      'Non c’è ancora un posto dove metterlo: aggiungi prima un posto.';

  @override
  String get addAction => 'Aggiungi';

  @override
  String get scanAction => 'Leggi un codice a barre';

  @override
  String get scannerTitle => 'Leggi il codice';

  @override
  String get scannerHint => 'Inquadra il codice a barre';

  @override
  String get scannerCodeRead => 'Codice letto';

  @override
  String get scannerOpening => 'Apro l’aggiunta…';

  @override
  String get scannerByHand => 'Scrivi il codice a mano';

  @override
  String get scannerTorch => 'Torcia';

  @override
  String get scannerDenied =>
      'Comelo non può usare la fotocamera. Consentila nelle impostazioni del telefono, oppure scrivi il codice a mano.';

  @override
  String get scannerUnavailable =>
      'Ora la fotocamera non si può usare. Scrivi il codice a mano.';

  @override
  String get placesTitle => 'Posti';

  @override
  String get placesReorderBefore => 'Trascina';

  @override
  String get placesReorderAfter => 'per cambiare l’ordine del blocco.';

  @override
  String placeProductCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prodotti',
      one: '1 prodotto',
      zero: 'vuoto',
    );
    return '$_temp0';
  }

  @override
  String placeMove(String name) {
    return 'Sposta $name';
  }

  @override
  String placeEdit(String name) {
    return 'Modifica $name';
  }

  @override
  String get placeNameLabel => 'Nome';

  @override
  String get placeTypeLabel => 'Tipo';

  @override
  String get placeTypeFridge => 'Frigo';

  @override
  String get placeTypeFreezer => 'Freezer';

  @override
  String get placeTypePantry => 'Dispensa';

  @override
  String get placeTypeOther => 'Altro';

  @override
  String get placeNew => '+ Nuovo posto';

  @override
  String placeDeleteEmpty(String name) {
    return 'Si può eliminare solo un posto vuoto: $name non ha prodotti.';
  }

  @override
  String placeDeleteNotEmpty(String name) {
    return 'Si può eliminare solo un posto vuoto: prima sposta o usa i prodotti di $name.';
  }

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsSecurity => 'Sicurezza';

  @override
  String get settingsAppearance => 'Aspetto';

  @override
  String get settingsPreferences => 'Preferenze';

  @override
  String get settingsHouseholds => 'Case';

  @override
  String settingsSignedInAs(String name, String email) {
    return '$name · $email';
  }

  @override
  String get settingsSecuritySummary => 'Password e verifica in due passaggi';

  @override
  String settingsPreferencesSummary(String language, String time) {
    return '$language, notifiche alle $time';
  }

  @override
  String settingsPreferencesSummaryOff(String language) {
    return '$language, notifiche spente';
  }

  @override
  String settingsHouseholdsSummary(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count case: $names',
      one: '1 casa: $names',
      zero: 'Nessuna casa',
    );
    return '$_temp0';
  }

  @override
  String get settingsNotLoaded =>
      'Le impostazioni non sono ancora su questo telefono. Collegati a internet e riapri questa pagina.';

  @override
  String get settingsSaved => 'Salvato.';

  @override
  String get settingsOffline =>
      'Per salvare serve la connessione. Quello che hai scritto resta qui: riprova quando sei online.';

  @override
  String get settingsFailed => 'La modifica non è stata salvata. Riprova.';

  @override
  String get settingsErrorName => 'Il nome non è valido.';

  @override
  String get settingsErrorEmail =>
      'L\'email non è valida, oppure la usa un altro account.';

  @override
  String get settingsErrorTimezone => 'Scegli un fuso orario dall\'elenco.';

  @override
  String get settingsErrorThreshold => 'Scegli un numero di giorni da 1 a 30.';

  @override
  String get settingsErrorTime => 'Scegli un\'ora come 08:00.';

  @override
  String get settingsErrorField => 'Questo valore non è valido.';

  @override
  String get settingsProfile => 'Profilo';

  @override
  String get settingsEmail => 'Email';

  @override
  String get settingsDeleteAccount => 'Elimina l\'account';

  @override
  String get settingsDeleteAccountLead =>
      'Elimina il tuo account e tutto ciò che contiene. Si fa sul sito di Comelo, che si apre nel browser e ti chiede la password.';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsPrivacyLead =>
      'Come Comelo tratta i tuoi dati. L\'informativa sulla privacy si apre nel browser.';

  @override
  String get settingsPrivacyPolicy => 'Informativa sulla privacy';

  @override
  String get settingsPassword => 'Password';

  @override
  String get settingsPasswordLead =>
      'Usa una password lunga e casuale per tenere al sicuro il tuo account.';

  @override
  String get settingsChangePassword => 'Cambia la password';

  @override
  String get settingsTwoFactor => 'Verifica in due passaggi';

  @override
  String get settingsTwoFactorLead =>
      'All\'accesso ti chiederemo un codice sicuro e casuale, che trovi nell\'app di autenticazione (TOTP) sul tuo telefono. Si attiva e si gestisce sul sito.';

  @override
  String settingsOpensInBrowser(String host) {
    return 'Queste pagine si aprono nel browser, sul tuo server: $host.';
  }

  @override
  String get settingsDayOrEvening => 'Giorno o sera';

  @override
  String get settingsDay => 'Giorno';

  @override
  String get settingsEvening => 'Sera';

  @override
  String get settingsAutomatic => 'Automatico';

  @override
  String get settingsAppearanceLead =>
      'Automatico segue la modalità chiara o scura del telefono. La scelta si salva nel tuo account, vale anche sul sito e cambia subito, senza \"Salva\".';

  @override
  String get settingsLanguageAndTime => 'Lingua e ora';

  @override
  String get settingsLanguage => 'Lingua';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageItalian => 'Italiano';

  @override
  String get settingsTimezone => 'Fuso orario';

  @override
  String get settingsTimezoneHint =>
      'Tocca per cercare, per esempio Europe/Rome. Il giorno di oggi si calcola in questo fuso orario.';

  @override
  String get settingsTimezoneSearch => 'Cerca';

  @override
  String get settingsTimezoneNone => 'Nessun fuso orario corrisponde.';

  @override
  String settingsTimezoneMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ancora $count: continua a scrivere per restringere l\'elenco.',
      one: 'Ancora 1: continua a scrivere per restringere l\'elenco.',
    );
    return '$_temp0';
  }

  @override
  String get settingsShowcase => 'Vetrina';

  @override
  String get settingsShowcaseDays => 'Giorni prima della vetrina';

  @override
  String get settingsShowcaseHint =>
      'I prodotti che scadono entro questo numero di giorni (da 1 a 30) compaiono nella vetrina.';

  @override
  String get settingsDaysUnit => 'giorni';

  @override
  String get settingsNotifications => 'Notifiche';

  @override
  String get settingsNotificationsLead =>
      'Ogni mattina, una notifica per ogni casa con quello che scade.';

  @override
  String get settingsDailyNotification => 'Notifica quotidiana';

  @override
  String get settingsNotificationTime => 'Ora della notifica';

  @override
  String get settingsNotificationTimeHint => 'Nel tuo fuso orario.';

  @override
  String get settingsNotificationScope => 'Di cosa avvisare';

  @override
  String get settingsScopeDueSoon => 'Scaduti, e in scadenza oggi o domani';

  @override
  String get settingsScopeThreshold =>
      'Tutto ciò che scade entro i giorni della vetrina';

  @override
  String get settingsNotificationsDenied =>
      'Le notifiche di Comelo sono spente nelle impostazioni del telefono.';

  @override
  String get settingsOpenSystemSettings => 'Apri le impostazioni del telefono';

  @override
  String get notificationChannelName => 'Promemoria delle scadenze';

  @override
  String notificationExpired(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scaduti',
      one: '1 scaduto',
    );
    return '$_temp0';
  }

  @override
  String notificationToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oggi',
      one: '1 oggi',
    );
    return '$_temp0';
  }

  @override
  String notificationTomorrow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count domani',
      one: '1 domani',
    );
    return '$_temp0';
  }

  @override
  String notificationLater(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count più avanti',
      one: '1 più avanti',
    );
    return '$_temp0';
  }

  @override
  String get notificationSeparator => ', ';

  @override
  String get householdsYours => 'Le tue case';

  @override
  String get householdsLead =>
      'Tocca una casa per vederne i membri, gli inviti e le notifiche.';

  @override
  String get householdsNone =>
      'Non fai ancora parte di nessuna casa. Creane una qui sotto, oppure apri un link di invito.';

  @override
  String get householdsNew => '+ Nuova casa';

  @override
  String get householdsJoinHint =>
      'Per entrare nella casa di qualcun altro, apri il link di invito che ti ha mandato.';

  @override
  String get householdRoleOwner => 'Proprietario';

  @override
  String get householdRoleMember => 'Membro';

  @override
  String householdMemberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count membri',
      one: '1 membro',
    );
    return '$_temp0';
  }

  @override
  String householdSummary(String role, String members) {
    return '$role · $members';
  }

  @override
  String get householdNewTitle => 'Nuova casa';

  @override
  String get householdName => 'Nome della casa';

  @override
  String get householdCreate => 'Crea la casa';

  @override
  String get householdCreateFirst => 'Crea la tua prima casa';

  @override
  String get householdNameSection => 'Nome';

  @override
  String get householdMembers => 'Membri';

  @override
  String get householdYou => 'Tu';

  @override
  String householdMemberSince(String date) {
    return 'dal $date';
  }

  @override
  String get householdOwnerOnly =>
      'Solo il proprietario può rinominare la casa, invitare e togliere membri.';

  @override
  String get householdMakeOwner => 'Rendi proprietario';

  @override
  String get householdRemove => 'Togli';

  @override
  String get householdInvitations => 'Inviti';

  @override
  String get householdInvitationsLead =>
      'Crea un link e mandalo alla persona che vuoi invitare: vale una volta sola e scade dopo 7 giorni.';

  @override
  String get householdInvite => 'Invita qualcuno';

  @override
  String householdInviteText(String household, String url) {
    return 'Entra in $household su Comelo: $url';
  }

  @override
  String get householdPendingInvitation => 'Invito in attesa';

  @override
  String householdInvitationExpires(String date, String time) {
    return 'Scade il $date alle $time';
  }

  @override
  String get householdCancelInvitation => 'Annulla l\'invito';

  @override
  String get householdMute => 'Silenzia le notifiche di questa casa';

  @override
  String get householdMuteHint =>
      'Riguarda solo te: gli altri membri mantengono le loro.';

  @override
  String get householdLeaveOrDelete => 'Esci o elimina';

  @override
  String get householdLeave => 'Esci dalla casa';

  @override
  String get householdDelete => 'Elimina la casa';

  @override
  String get householdDeleteLast => 'Elimina la casa';

  @override
  String get householdLastMember =>
      'Sei l\'unico membro, quindi non puoi uscire. Usa \"Elimina la casa\".';

  @override
  String get householdMemberLeaveLead =>
      'Perdi l\'accesso a tutto ciò che contiene. Per rientrare serve un nuovo invito.';

  @override
  String householdNextOwner(String name) {
    return 'Se esci, diventerà proprietario: $name.';
  }

  @override
  String get householdLeaveQuestion => 'Uscire da questa casa?';

  @override
  String householdLeaveBody(String household) {
    return 'Uscire da $household? Perdi l\'accesso a tutto ciò che contiene.';
  }

  @override
  String householdLeaveBodyOwner(String household, String name) {
    return 'Uscire da $household? Perdi l\'accesso a tutto ciò che contiene. $name diventa il proprietario.';
  }

  @override
  String get householdDeleteQuestion => 'Eliminare questa casa?';

  @override
  String householdDeleteBody(String household) {
    return 'Eliminare $household? Tutti i membri perdono l\'accesso e tutto ciò che contiene viene eliminato. Non si può annullare.';
  }

  @override
  String get householdRemoveQuestion => 'Togliere questo membro?';

  @override
  String householdRemoveBody(String name, String household) {
    return 'Togliere $name da $household? Perde l\'accesso a tutto ciò che contiene.';
  }

  @override
  String get householdMakeOwnerQuestion =>
      'Rendere proprietaria questa persona?';

  @override
  String householdMakeOwnerBody(String name, String household) {
    return 'Rendere $name proprietario di $household? Tu diventi un membro semplice e non puoi annullarlo da solo.';
  }

  @override
  String get householdOffline =>
      'Serve la connessione. Non è cambiato niente: riprova quando sei online.';

  @override
  String get householdFailed =>
      'Non ha funzionato, e non è cambiato niente. Riprova.';

  @override
  String get householdLoadOffline =>
      'I membri si vedono solo con la connessione.';

  @override
  String get householdNotMember => 'Non fai più parte di questa casa.';

  @override
  String get householdForbidden => 'Solo il proprietario della casa può farlo.';

  @override
  String get householdErrorName => 'Il nome non è valido.';

  @override
  String get householdInvitationGone => 'Questo invito non è più valido.';

  @override
  String get householdMemberGone =>
      'Questa persona non fa più parte della casa.';

  @override
  String get householdNoLongerOwner =>
      'Non sei più il proprietario di questa casa.';

  @override
  String get close => 'Chiudi';

  @override
  String get inviteTitle => 'Invito';

  @override
  String inviteFrom(String inviter, String household) {
    return '$inviter ti ha invitato a unirti a $household.';
  }

  @override
  String inviteToJoin(String household) {
    return 'Sei stato invitato a unirti a $household.';
  }

  @override
  String get inviteJoin => 'Unisciti alla casa';

  @override
  String get inviteNeedsAccount => 'Accedi, o crea un account, per unirti.';

  @override
  String get inviteInvalid => 'Questo invito è scaduto o non è più valido.';

  @override
  String get inviteAlreadyMember => 'Fai già parte di questa casa.';

  @override
  String get inviteOffline =>
      'Per aprire un invito serve la connessione. Riprova quando sei online.';

  @override
  String pieceJar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vasetti',
      one: 'vasetto',
    );
    return '$_temp0';
  }

  @override
  String pieceBottle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'bottiglie',
      one: 'bottiglia',
    );
    return '$_temp0';
  }

  @override
  String pieceCan(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'lattine',
      one: 'lattina',
    );
    return '$_temp0';
  }

  @override
  String piecePiece(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pezzi',
      one: 'pezzo',
    );
    return '$_temp0';
  }

  @override
  String pieceAmountOf(String amount, String quantity) {
    return '$amount da $quantity';
  }

  @override
  String get addPackages => 'Confezioni';

  @override
  String unitsInEach(String pieces) {
    return '$pieces in ognuna';
  }

  @override
  String addTotal(String amount) {
    return 'Entrano $amount';
  }

  @override
  String get addIsMultipack => 'È una confezione multipla?';

  @override
  String piecesPerPack(String pieces) {
    return '$pieces per confezione';
  }

  @override
  String get piecesPerPackageEditHint =>
      'Vale per ciò che aggiungi o dividi da ora; quello che è già in dispensa resta com\'è.';

  @override
  String countsPacksOf(int count, String pieces) {
    return 'Conta le confezioni (da $count $pieces)';
  }

  @override
  String splitInto(String pieces) {
    return 'Dividi in $pieces';
  }

  @override
  String splitQuestion(String pieces) {
    return 'Dividere in $pieces?';
  }

  @override
  String splitLead(String name, int count, String pieces) {
    return 'Ogni confezione di $name diventa $count $pieces. Non si può annullare.';
  }

  @override
  String splitLeadOpened(String name, int count, String pieces, int rest) {
    return 'La confezione aperta di $name diventa $count $pieces: 1 in uso e $rest da aprire.';
  }

  @override
  String get splitConfirm => 'Dividi';

  @override
  String discardLeadPieces(String amount, String name) {
    return 'Butta $amount di $name.';
  }

  @override
  String get noticeAlreadySplit => 'È già stato diviso.';

  @override
  String noticeInsufficientPieces(String pieces) {
    return 'Restavano meno $pieces: il resto era già stato tolto.';
  }

  @override
  String get noticeAlreadyOpenedPieces => 'Questo prodotto è già aperto.';

  @override
  String get noticeNotOpenedPieces => 'Questo prodotto non è aperto.';

  @override
  String get editItemPiecesTitle => 'Date';

  @override
  String get saveDates => 'Salva le date';

  @override
  String get openedProduct => 'Prodotto aperto';

  @override
  String get useSomeLeadPieces =>
      'Il prodotto risulterà aperto. Quanti giorni dura dopo l’apertura?';

  @override
  String get moveHintPieces =>
      'Un tocco sul posto sposta il prodotto e chiude la scheda.';
}
