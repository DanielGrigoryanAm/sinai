// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get cancel => 'Annulla';

  @override
  String get save => 'Salva';

  @override
  String get delete => 'Elimina';

  @override
  String get close => 'Chiudi';

  @override
  String get back => 'Indietro';

  @override
  String get clear => 'Cancella';

  @override
  String get paste => 'Incolla';

  @override
  String get reset => 'Ripristina';

  @override
  String get copy => 'Copia';

  @override
  String get copied => 'Copiato';

  @override
  String get share => 'Condividi';

  @override
  String get edit => 'Modifica';

  @override
  String get done => 'Fatto';

  @override
  String get remove => 'Rimuovi';

  @override
  String get signIn => 'Accedi';

  @override
  String get signOut => 'Esci';

  @override
  String get accept => 'Accetta';

  @override
  String get decline => 'Rifiuta';

  @override
  String get search => 'Cerca';

  @override
  String get noConnection => 'Nessuna connessione';

  @override
  String get someone => 'Qualcuno';

  @override
  String get you => 'Tu';

  @override
  String get online => 'online';

  @override
  String get noName => 'Senza nome';

  @override
  String get today => 'Oggi';

  @override
  String get yesterday => 'Ieri';

  @override
  String get photo => 'Foto';

  @override
  String get voiceMessage => 'Messaggio vocale';

  @override
  String get call => 'Chiamata';

  @override
  String get videoCall => 'Videochiamata';

  @override
  String get sending => 'Invio…';

  @override
  String get chatCodeCaps => 'CODICE CHAT';

  @override
  String get chatColors => 'Colori della chat';

  @override
  String get chatWallpaper => 'Motivo di sfondo';

  @override
  String get chatWallpaperHint =>
      'Un motivo sopra lo sfondo della chat. Scegline uno pronto o creane uno tuo con le emoji: scrivi alcune emoji e tocca Genera.';

  @override
  String get wallpaperEmojiHint => 'Scrivi emoji, ad es. 🐱🌙⭐';

  @override
  String get wallpaperGenerate => 'Genera';

  @override
  String get wallpaperNeedEmoji => 'Aggiungi almeno un\'emoji';

  @override
  String get appColors => 'Colori dell\'app';

  @override
  String get glassDesign => 'Design in vetro';

  @override
  String get glassDesignHint =>
      'Disattivato: pannelli bianchi semplici, senza sfocatura. Provalo se l\'app è lenta.';

  @override
  String get colorSets => 'Set di colori';

  @override
  String get colorSetsHint =>
      'Tocca un cerchio per cambiare insieme accento, sfondo e schede. L\'ultimo è per i tuoi colori.';

  @override
  String get colorSetsCustomHint =>
      'I tuoi colori: scegli ciascuno qui sotto o tocca un set.';

  @override
  String get noMessagesYet => 'Ancora nessun messaggio';

  @override
  String get newChat => 'Nuova chat';

  @override
  String get newGroup => 'Nuovo gruppo';

  @override
  String get chatName => 'Nome della chat';

  @override
  String get profile => 'Profilo';

  @override
  String get removePhoto => 'Rimuovi foto';

  @override
  String get couldNotChangePhoto => 'Impossibile cambiare la foto';

  @override
  String get yourTurn => 'Tocca a te';

  @override
  String get theirTurn => 'Tocca all\'avversario';

  @override
  String get waitingForPlayer => 'In attesa di un giocatore';

  @override
  String get watching => 'Stai guardando';

  @override
  String get draw => 'Patta';

  @override
  String get youWon => 'Hai vinto! 🎉';

  @override
  String get youLost => 'Hai perso';

  @override
  String get ticTacToe => 'Tris';

  @override
  String get pause => 'Pausa';

  @override
  String get play => 'Riproduci';

  @override
  String get callEnded => 'Chiamata terminata';

  @override
  String get couldNotConnect => 'Impossibile connettersi';

  @override
  String get connectionLost => 'Connessione persa';

  @override
  String get declined => 'Rifiutata';

  @override
  String get canceled => 'Annullata';

  @override
  String get alreadyInCall => 'Sei già in una chiamata';

  @override
  String typingName(String name) {
    return '$name sta scrivendo…';
  }

  @override
  String get allowPhotosToSave =>
      'Consenti l\'accesso alle foto per salvare le immagini';

  @override
  String get couldNotSavePhoto => 'Impossibile salvare la foto';

  @override
  String get chatNotFoundGeneric => 'Chat non trovata';

  @override
  String get waitStillSending => 'Un momento, è ancora in invio';

  @override
  String get googleNotSetUp =>
      'L\'accesso con Google non è ancora configurato per questa app';

  @override
  String get switchAccountTitle => 'Cambiare account?';

  @override
  String switchAccountMessage(String what) {
    return 'Questo $what appartiene già a un altro account SKap. Accedendo, sostituirà il tuo account attuale su questo telefono e le sue chat non saranno più disponibili qui.';
  }

  @override
  String get couldNotSignIn => 'Accesso non riuscito. Controlla la connessione';

  @override
  String get newVersionAvailable => 'È disponibile una nuova versione';

  @override
  String get update => 'Aggiorna';

  @override
  String get updateRequired => 'Aggiornamento necessario';

  @override
  String get versionNoLongerWorks =>
      'Questa versione di SKap non funziona più. Aggiorna l\'app per continuare a chattare.';

  @override
  String get previewHi => 'Ciao! Come stai?';

  @override
  String get previewGreat => 'Benissimo, grazie! 😊';

  @override
  String get googleDidNotConfirm => 'Google non ha confermato l\'account';

  @override
  String get couldNotSendCode => 'Impossibile inviare il codice';

  @override
  String get notSignedIn => 'Accesso non effettuato';

  @override
  String get errInvalidPhone => 'Questo numero di telefono non è valido';

  @override
  String get errWrongCode => 'Codice errato';

  @override
  String get errCodeExpired => 'Il codice è scaduto. Richiedine uno nuovo';

  @override
  String get errTooManyAttempts => 'Troppi tentativi. Riprova più tardi';

  @override
  String get errSmsLimit => 'Limite di SMS raggiunto. Riprova più tardi';

  @override
  String get errNoInternet => 'Nessuna connessione a Internet';

  @override
  String get errSignInNotEnabled =>
      'Questo metodo di accesso non è ancora attivo per questa app';

  @override
  String get errAccountDisabled => 'Questo account è disattivato';

  @override
  String get errAlreadyLinked => 'Già aggiunto al tuo account';

  @override
  String get errSomethingWrong => 'Qualcosa è andato storto';

  @override
  String forwardingTo(String title) {
    return 'Inoltro a $title…';
  }

  @override
  String forwardedTo(String title) {
    return 'Inoltrato a $title';
  }

  @override
  String get couldNotForward => 'Impossibile inoltrare';

  @override
  String get forwardTo => 'Inoltra a';

  @override
  String get checkmateWon => 'Scacco matto — hai vinto! 🎉';

  @override
  String get checkmateLost => 'Scacco matto — hai perso';

  @override
  String get checkYourTurn => 'Scacco! Tocca a te';

  @override
  String get promoteTo => 'Promuovi a';

  @override
  String get keepTaking => 'Continua a mangiare';

  @override
  String get releaseToStart => 'Rilascia per iniziare';

  @override
  String get pullToStartGame => 'Trascina per iniziare una partita';

  @override
  String get originalDeleted => 'Il messaggio originale è stato eliminato';

  @override
  String get couldNotLoadOriginal =>
      'Impossibile caricare il messaggio originale';

  @override
  String get couldNotFindOriginal =>
      'Impossibile trovare il messaggio originale';

  @override
  String get deleteMessageTitle => 'Eliminare il messaggio?';

  @override
  String get deleteMessageBody => 'Verrà eliminato per tutti in questa chat.';

  @override
  String get chat => 'Chat';

  @override
  String get latestMessages => 'Ultimi messaggi';

  @override
  String get typing => 'sta scrivendo…';

  @override
  String peopleTyping(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persone stanno scrivendo…',
      one: '$count persona sta scrivendo…',
    );
    return '$_temp0';
  }

  @override
  String get onlyYou => 'solo tu';

  @override
  String membersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count membri',
      one: '$count membro',
    );
    return '$_temp0';
  }

  @override
  String membersOnline(String members, int online) {
    return '$members, $online online';
  }

  @override
  String get lastSeenJustNow => 'ultimo accesso poco fa';

  @override
  String lastSeenMinutes(int minutes) {
    return 'ultimo accesso $minutes min fa';
  }

  @override
  String lastSeenToday(String time) {
    return 'ultimo accesso oggi alle $time';
  }

  @override
  String lastSeenYesterday(String time) {
    return 'ultimo accesso ieri alle $time';
  }

  @override
  String lastSeenOn(String date) {
    return 'ultimo accesso il $date';
  }

  @override
  String get copyYoutubeFirst => 'Copia prima un link di YouTube';

  @override
  String get couldNotStartVideo => 'Impossibile avviare il video';

  @override
  String get exitFullScreen => 'Esci da schermo intero';

  @override
  String get stopWatching => 'Smetti di guardare';

  @override
  String get tapToJoin => 'Tocca per unirti';

  @override
  String get restart => 'Ricomincia';

  @override
  String get openingFullScreen => 'Apertura a schermo intero…';

  @override
  String get pullForFullScreen => 'Trascina giù per lo schermo intero';

  @override
  String get back10Seconds => 'Indietro di 10 secondi';

  @override
  String get forward10Seconds => 'Avanti di 10 secondi';

  @override
  String get playbackSpeed => 'Velocità di riproduzione';

  @override
  String get subtitles => 'Sottotitoli';

  @override
  String get noSubtitles => 'Questo video non ha sottotitoli';

  @override
  String get reply => 'Rispondi';

  @override
  String get forward => 'Inoltra';

  @override
  String get moreReactions => 'Altre reazioni';

  @override
  String get games => 'Giochi';

  @override
  String get chess => 'Scacchi';

  @override
  String get checkers => 'Dama';

  @override
  String get seen => 'Letto';

  @override
  String get sent => 'Inviato';

  @override
  String forwardedFrom(String name) {
    return 'Inoltrato da $name';
  }

  @override
  String get callOutgoing => 'Chiamata in uscita';

  @override
  String get callIncoming => 'Chiamata in arrivo';

  @override
  String get callDeclined => 'Chiamata rifiutata';

  @override
  String get callCancelled => 'Chiamata annullata';

  @override
  String get callMissed => 'Chiamata persa';

  @override
  String get videoOutgoing => 'Videochiamata in uscita';

  @override
  String get videoIncoming => 'Videochiamata in arrivo';

  @override
  String get videoDeclined => 'Videochiamata rifiutata';

  @override
  String get videoCancelled => 'Videochiamata annullata';

  @override
  String get videoMissed => 'Videochiamata persa';

  @override
  String get couldNotPlayVoice => 'Impossibile riprodurre il messaggio vocale';

  @override
  String get watchTogether => 'Guarda insieme';

  @override
  String get pickSlotThenEmoji => 'Scegli una posizione, poi un\'emoji';

  @override
  String get quickReactions => 'Reazioni rapide';

  @override
  String get savedToGallery => 'Salvata nella galleria';

  @override
  String get notEnoughSpace => 'Spazio di archiviazione insufficiente';

  @override
  String get saveToGallery => 'Salva nella galleria';

  @override
  String removeMemberTitle(String name) {
    return 'Rimuovere $name?';
  }

  @override
  String get removeMemberBody =>
      'Perderà l\'accesso a questa chat e non potrà rientrare con il codice finché non lo riammetti.';

  @override
  String get couldNotRemoveMember => 'Impossibile rimuovere il membro';

  @override
  String get couldNotRenameChat => 'Impossibile rinominare la chat';

  @override
  String get changeChatPhoto => 'Cambia foto della chat';

  @override
  String get renameChat => 'Rinomina chat';

  @override
  String get copyCode => 'Copia codice';

  @override
  String get photosAndVoice => 'Foto e messaggi vocali';

  @override
  String membersCaps(int count) {
    return 'MEMBRI · $count';
  }

  @override
  String get deleteChat => 'Elimina chat';

  @override
  String get leaveChat => 'Esci dalla chat';

  @override
  String get member => 'Membro';

  @override
  String nameYou(String name) {
    return '$name (tu)';
  }

  @override
  String removeName(String name) {
    return 'Rimuovi $name';
  }

  @override
  String sharePersonText(String link) {
    return 'Scrivimi su SKap: $link';
  }

  @override
  String shareChatText(String name, String link) {
    return 'Unisciti alla mia chat \"$name\" su SKap: $link';
  }

  @override
  String get chatReady => 'La tua chat è pronta';

  @override
  String get shareCodeToInvite =>
      'Condividi questo codice per invitare altre persone';

  @override
  String get enterChat => 'Entra nella chat';

  @override
  String get searchMessages => 'Cerca messaggi';

  @override
  String get couldNotSearch => 'Ricerca non riuscita';

  @override
  String get checkInternetTryAgain => 'Controlla la connessione e riprova';

  @override
  String get searchThisChat => 'Cerca in questa chat';

  @override
  String get findByWord =>
      'Trova qualsiasi messaggio con una parola che contiene';

  @override
  String get nothingFound => 'Nessun risultato';

  @override
  String get tryAnotherWord => 'Prova un\'altra parola';

  @override
  String get userNotAuthenticated => 'Accesso non effettuato';

  @override
  String get failedSaveName => 'Impossibile salvare il nome';

  @override
  String get failedCreateChat => 'Impossibile creare la chat';

  @override
  String get failedSendPhoto => 'Impossibile inviare la foto';

  @override
  String get failedSendVoice => 'Impossibile inviare il messaggio vocale';

  @override
  String get media => 'Media';

  @override
  String get photos => 'Foto';

  @override
  String get voice => 'Vocali';

  @override
  String get noPhotosYet => 'Ancora nessuna foto';

  @override
  String get noVoiceYet => 'Ancora nessun messaggio vocale';

  @override
  String get couldNotLoad => 'Impossibile caricare';

  @override
  String get ringing => 'Squilla…';

  @override
  String get connecting => 'Connessione…';

  @override
  String get reconnecting => 'Riconnessione…';

  @override
  String get mute => 'Muto';

  @override
  String get camera => 'Fotocamera';

  @override
  String get flip => 'Gira';

  @override
  String get speaker => 'Altoparlante';

  @override
  String get end => 'Termina';

  @override
  String get allowMicForVoice =>
      'Consenti l\'accesso al microfono per registrare messaggi vocali';

  @override
  String get couldNotStartRecording => 'Impossibile avviare la registrazione';

  @override
  String get couldNotSaveRecording => 'Impossibile salvare la registrazione';

  @override
  String get chooseFromGallery => 'Scegli dalla galleria';

  @override
  String get takePhoto => 'Scatta una foto';

  @override
  String get upTo10Photos => 'Massimo 10 foto alla volta';

  @override
  String get couldNotOpenPhoto => 'Impossibile aprire la foto';

  @override
  String replyTo(String name) {
    return 'Risposta a $name';
  }

  @override
  String get editMessage => 'Modifica messaggio';

  @override
  String get addCaption => 'Aggiungi una didascalia...';

  @override
  String get messageHint => 'Messaggio...';

  @override
  String get attachPhoto => 'Allega foto';

  @override
  String get send => 'Invia';

  @override
  String get recordVoice => 'Registra messaggio vocale';

  @override
  String get cancelRecording => 'Annulla registrazione';

  @override
  String get recording => 'Registrazione…';

  @override
  String get sendVoice => 'Invia messaggio vocale';

  @override
  String get join => 'Unisciti';

  @override
  String get tapAgainToExit => 'Tocca di nuovo per uscire dall\'app.';

  @override
  String get messages => 'Messaggi';

  @override
  String get searchChats => 'Cerca chat...';

  @override
  String get noChatsYet => 'Ancora nessuna chat';

  @override
  String get noChatsHint => 'Tocca + per iniziare una chat o un messaggio';

  @override
  String get refresh => 'Aggiorna';

  @override
  String get noChatsFound => 'Nessuna chat trovata';

  @override
  String get tryDifferentName => 'Prova un altro nome o codice';

  @override
  String get draftLabel => 'Bozza: ';

  @override
  String get unreadMessages => 'Messaggi non letti';

  @override
  String unreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messaggi non letti',
      one: '$count messaggio non letto',
    );
    return '$_temp0';
  }

  @override
  String get theyInAnotherCall => 'È in un\'altra chiamata';

  @override
  String get callsOnlyForTwo => 'Le chiamate sono solo per le chat a due';

  @override
  String get couldNotCall => 'Impossibile chiamare';

  @override
  String get couldNotCallMic => 'Impossibile chiamare: consenti il microfono';

  @override
  String get answeredElsewhere => 'Risposto su un altro dispositivo';

  @override
  String get allowCameraForVideo =>
      'Consenti la fotocamera per mostrare il tuo video';

  @override
  String get noAnswer => 'Nessuna risposta';

  @override
  String get account => 'Account';

  @override
  String get addPhoneNumber => 'Aggiungi numero di telefono';

  @override
  String get numberWord => 'numero';

  @override
  String get numberSavedEnterName =>
      'Numero salvato. Ora inserisci il tuo nome';

  @override
  String get phoneAdded => 'Numero di telefono aggiunto';

  @override
  String get restoreAccount => 'Ripristina account';

  @override
  String get phoneNumber => 'Numero di telefono';

  @override
  String enterCodeSentTo(String phone) {
    return 'Inserisci il codice che abbiamo inviato a $phone';
  }

  @override
  String get restorePhoneHint =>
      'Inserisci il numero che hai aggiunto al tuo account. Nome e chat torneranno.';

  @override
  String get addPhoneHint =>
      'Aggiungi il tuo numero per mantenere nome e chat se reinstalli l\'app o cambi telefono.';

  @override
  String get onlyYouSeeNumber => 'Solo tu vedi il tuo numero.';

  @override
  String get invalidPhone => 'Numero di telefono non valido';

  @override
  String get confirm => 'Conferma';

  @override
  String get sendCode => 'Invia codice';

  @override
  String get changeNumber => 'Cambia numero';

  @override
  String resendIn(int seconds) {
    return 'Rinvia tra $seconds s';
  }

  @override
  String get resendCode => 'Rinvia codice';

  @override
  String get welcome => 'Benvenuto in SKap';

  @override
  String get onboardingText =>
      'Accedi per iniziare. Nome e chat restano nel tuo account, su qualsiasi telefono.';

  @override
  String get onboardingHeadline =>
      'Chat in cui si entra\ncon un codice di sei lettere';

  @override
  String get onboardingPullHint => 'Trascina la goccia in alto';

  @override
  String get continueWithGoogle => 'Continua con Google';

  @override
  String get continueWithApple => 'Continua con Apple';

  @override
  String get addGoogleAccount => 'Aggiungi account Google';

  @override
  String get googleInUseMessage =>
      'Questo account Google appartiene già a un altro account SKap. Accedendo, sostituirà il tuo account attuale su questo telefono e le sue chat non saranno più disponibili qui.';

  @override
  String get errUseGoogle =>
      'Questa email ha già un account SKap. Accedi con Google';

  @override
  String get couldNotOpenChat => 'Impossibile aprire la chat';

  @override
  String get noOneHasCode => 'Nessuno ha questo codice. Controllalo e riprova.';

  @override
  String get message => 'Scrivi';

  @override
  String get chooseNewPhoto => 'Scegli una nuova foto';

  @override
  String get couldNotRemovePhoto => 'Impossibile rimuovere la foto';

  @override
  String get signOutTitle => 'Uscire?';

  @override
  String get signOutBody =>
      'Le tue chat restano nel tuo account. Accedi nello stesso modo per recuperarle, oppure con un altro account.';

  @override
  String get deleteAccount => 'Elimina account';

  @override
  String get deleteAccountTitle => 'Eliminare l\'account?';

  @override
  String get deleteAccountBody =>
      'Il tuo profilo, le chat che hai creato e tutti i messaggi, le foto e i vocali che hai inviato verranno eliminati per tutti. Non si può annullare.';

  @override
  String get couldNotDeleteAccount =>
      'Impossibile eliminare l\'account. Controlla la connessione e riprova.';

  @override
  String get privacyPolicy => 'Informativa sulla privacy';

  @override
  String get report => 'Segnala';

  @override
  String get reportTitle => 'Qual è il problema?';

  @override
  String get reportNote =>
      'Solo noi vediamo la segnalazione: la persona non viene avvisata. Esaminiamo le segnalazioni entro 24 ore.';

  @override
  String get reasonSpam => 'Spam o truffa';

  @override
  String get reasonHarassment => 'Molestie o bullismo';

  @override
  String get reasonHate => 'Incitamento all\'odio';

  @override
  String get reasonSexual => 'Contenuti sessuali';

  @override
  String get reasonViolence => 'Violenza o minacce';

  @override
  String get reasonSelfHarm => 'Autolesionismo';

  @override
  String get reasonIllegal => 'Qualcosa di illegale';

  @override
  String get reasonOther => 'Altro';

  @override
  String alsoBlock(String name) {
    return 'Blocca anche $name';
  }

  @override
  String get reportSent => 'Grazie. La esamineremo entro 24 ore.';

  @override
  String get couldNotReport => 'Impossibile inviare la segnalazione. Riprova.';

  @override
  String get block => 'Blocca';

  @override
  String get unblock => 'Sblocca';

  @override
  String blockTitle(String name) {
    return 'Bloccare $name?';
  }

  @override
  String get blockBody =>
      'Non vedrai i suoi messaggi e non riceverai le sue chiamate. Non verrà avvisato.';

  @override
  String blockedToast(String name) {
    return '$name è bloccato';
  }

  @override
  String unblockedToast(String name) {
    return '$name è sbloccato';
  }

  @override
  String get couldNotBlock => 'Impossibile bloccare. Riprova.';

  @override
  String get couldNotUnblock => 'Impossibile sbloccare. Riprova.';

  @override
  String get blockedPeople => 'Persone bloccate';

  @override
  String get noBlockedPeople => 'Non hai bloccato nessuno';

  @override
  String get termsOfUse => 'Termini di utilizzo';

  @override
  String get termsLink => 'Termini di utilizzo';

  @override
  String get privacyLink => 'Informativa sulla privacy';

  @override
  String agreeToTerms(String terms, String privacy) {
    return 'Continuando, accetti i $terms e l\'$privacy.';
  }

  @override
  String get nameSaved => 'Nome salvato';

  @override
  String get noNameYet => 'Ancora nessun nome';

  @override
  String get yourCode => 'Il tuo codice';

  @override
  String get yourName => 'Il tuo nome';

  @override
  String get enterYourName => 'Inserisci il tuo nome';

  @override
  String get appearance => 'Aspetto';

  @override
  String get language => 'Lingua';

  @override
  String get ringtone => 'Suoneria';

  @override
  String get ringtoneSystem => 'Suoneria del telefono';

  @override
  String get ringtoneFromPhone => 'Suonerie del telefono';

  @override
  String get ringtoneFromFile => 'File personale';

  @override
  String get ringtoneHint =>
      'Le chiamate di SKap suoneranno con la melodia scelta qui, le altre chiamate del telefono con la loro.';

  @override
  String get ringtoneIosHint =>
      'Su iPhone le chiamate di SKap suonano con la suoneria scelta in Impostazioni → Suoni e feedback aptico.';

  @override
  String get messageSound => 'Suono dei messaggi';

  @override
  String get messageSoundSystem => 'Suono di notifica del telefono';

  @override
  String get messageSoundFromPhone => 'Suoni del telefono';

  @override
  String get messageSoundHint =>
      'I nuovi messaggi di SKap suoneranno così; le altre app mantengono i loro suoni.';

  @override
  String get messageSoundIosHint =>
      'I nuovi messaggi di SKap suoneranno così; le altre app mantengono i loro suoni. Il file viene tagliato a 30 secondi.';

  @override
  String get soundSent => 'Suono di invio';

  @override
  String get soundReceived => 'Suono dei nuovi messaggi';

  @override
  String get soundTyping => 'Suono quando qualcuno scrive';

  @override
  String get create => 'Crea';

  @override
  String get enterChatName => 'Inserisci il nome della chat';

  @override
  String get moveAndPinch => 'Sposta e pizzica per adattare al cerchio';

  @override
  String get deleteChatTitle => 'Eliminare la chat?';

  @override
  String get leaveChatTitle => 'Uscire dalla chat?';

  @override
  String deleteChatBody(String title) {
    return '\"$title\" e tutti i suoi messaggi verranno eliminati per tutti. L\'azione è irreversibile.';
  }

  @override
  String leaveChatBody(String title) {
    return 'Uscirai da \"$title\". Potrai rientrare con il codice.';
  }

  @override
  String get leave => 'Esci';

  @override
  String get incomingCalls => 'Chiamate in arrivo';

  @override
  String get missedCalls => 'Chiamate perse';

  @override
  String get callInProgress => 'Chiamata in corso';

  @override
  String get hangUp => 'Riaggancia';

  @override
  String get slotAccent => 'Accento';

  @override
  String get slotAccentHint => 'Pulsanti, evidenziazioni, stato online';

  @override
  String get slotBackground => 'Sfondo';

  @override
  String get slotBackgroundHint => 'Dietro chat e messaggi';

  @override
  String get slotCards => 'Schede';

  @override
  String get slotCardsHint => 'Fumetti, campi e pannelli';

  @override
  String get slotMyMessages => 'I miei messaggi';

  @override
  String get slotMyMessagesHint => 'Fumetti dei tuoi messaggi';

  @override
  String get slotTheirMessages => 'Messaggi degli altri';

  @override
  String get slotTheirMessagesHint => 'Fumetti dei messaggi degli altri';

  @override
  String get slotChatBackground => 'Colore di sfondo';

  @override
  String get slotChatBackgroundHint => 'Dietro i messaggi in questa chat';

  @override
  String get colorPaletteTitle => 'Qualsiasi colore';

  @override
  String get languageSystem => 'Come sul telefono';

  @override
  String get edited => 'modificato';

  @override
  String get owner => 'proprietario';

  @override
  String get noMessagesHint => 'Scrivi il primo messaggio';

  @override
  String get noPhotosHint => 'Qui compariranno le foto di questa chat';

  @override
  String get noVoiceHint => 'Qui compariranno i messaggi vocali di questa chat';

  @override
  String get noBlockedPeopleHint => 'Qui compariranno le persone che blocchi';

  @override
  String get tryAgain => 'Riprova';

  @override
  String get watchingYouTube => 'Guardano YouTube';

  @override
  String get scanQr => 'Scansiona QR';

  @override
  String get scanQrHint => 'Inquadra un codice QR di SKap';

  @override
  String get notSinaiQr => 'Questo non è un codice SKap';

  @override
  String get ownQrCode => 'Questo è il tuo codice';

  @override
  String get noCameraForQr =>
      'Nessun accesso alla fotocamera. Consentilo nelle impostazioni del telefono.';

  @override
  String get qrCode => 'Codice QR';

  @override
  String get todoList => 'Lista di cose da fare';

  @override
  String get todoHint => 'Nuova voce';

  @override
  String get todoTitle => 'Titolo (facoltativo)';

  @override
  String get todoEmpty => 'Ancora niente';

  @override
  String get todoFailed => 'Impossibile aggiornare la lista';

  @override
  String get pin => 'Fissa';

  @override
  String get unpin => 'Sblocca';

  @override
  String get pinFailed => 'Impossibile modificare il messaggio fissato';

  @override
  String get pinned => 'Fissati';

  @override
  String get pinnedEmpty => 'Ancora nessun messaggio fissato';

  @override
  String get poll => 'Sondaggio';

  @override
  String get pollQuestion => 'Domanda';

  @override
  String pollOption(int n) {
    return 'Opzione $n';
  }

  @override
  String get pollStart => 'Avvia';

  @override
  String get pollNew => 'Nuovo sondaggio';

  @override
  String get pollEnd => 'Termina';

  @override
  String pollVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voti',
      one: '1 voto',
      zero: 'Ancora nessun voto',
    );
    return '$_temp0';
  }

  @override
  String get pollFailed => 'Impossibile aggiornare il sondaggio';

  @override
  String get pollNeedsMore => 'Scrivi una domanda e almeno due opzioni';

  @override
  String get alarmMenu => 'Timer e sveglia';

  @override
  String get timer => 'Timer';

  @override
  String get alarm => 'Sveglia';

  @override
  String get alarmLabelHint => 'Etichetta (facoltativa)';

  @override
  String get alarmStart => 'Avvia';

  @override
  String get alarmCancel => 'Annulla';

  @override
  String get alarmClear => 'Rimuovi';

  @override
  String get alarmPickTime => 'Scegli l\'ora';

  @override
  String alarmIn(String time) {
    return 'tra $time';
  }

  @override
  String alarmRang(String time) {
    return 'Ha suonato alle $time';
  }

  @override
  String get alarmTimeUp => 'Tempo scaduto!';

  @override
  String get alarmStop => 'Spegni';

  @override
  String get alarmOpenChat => 'Apri chat';

  @override
  String get alarmFailed => 'Impossibile impostare la sveglia';

  @override
  String get folderMain => 'Principale';

  @override
  String get newFolder => 'Nuova cartella';

  @override
  String get folderName => 'Nome della cartella';

  @override
  String get folderChats => 'Chat nella cartella';

  @override
  String get moveToFolder => 'Sposta nella cartella';

  @override
  String get deleteFolder => 'Eliminare la cartella?';

  @override
  String get deleteFolderMessage =>
      'Le sue chat tornano nella lista principale.';

  @override
  String get folderFailed => 'Impossibile salvare la cartella';

  @override
  String get folderEmpty => 'Ancora niente qui';

  @override
  String get folderEmptyHint =>
      'Tieni premuta una chat nella lista principale e scegli questa cartella';

  @override
  String get allInFolders => 'Tutte le chat sono nelle cartelle';

  @override
  String get attachPdf => 'File PDF';

  @override
  String get fileTooBig => 'Il file supera i 5 MB';

  @override
  String get sendingFile => 'Invio del file…';

  @override
  String get couldNotSendFile => 'Impossibile inviare il file';

  @override
  String get couldNotOpenFile => 'Impossibile aprire il file';

  @override
  String get fileMessage => 'File';

  @override
  String sizeKb(String n) {
    return '$n KB';
  }

  @override
  String sizeMb(String n) {
    return '$n MB';
  }

  @override
  String get attachPhotos => 'Foto';

  @override
  String get cameraUnavailable => 'Fotocamera non disponibile';

  @override
  String get reactionStyle => 'Reazioni';

  @override
  String get reactionStyleHint =>
      'Come appaiono le reazioni in questa chat. Solo per te.';

  @override
  String get reactionsBackdrop => 'Sullo sfondo';

  @override
  String get reactionsChips => 'Sotto il messaggio';

  @override
  String get battleship => 'Battaglia navale';

  @override
  String get seaPlaceShips => 'Disponi le tue navi';

  @override
  String get seaShuffle => 'Mescola';

  @override
  String get seaReady => 'Pronto';

  @override
  String get seaOpponentPlacing => 'L\'avversario dispone le navi';

  @override
  String get seaMyField => 'Il mio campo';

  @override
  String get seaTheirField => 'Avversario';

  @override
  String get blotTitle => 'Bazar Blot';

  @override
  String get blotUs => 'Noi';

  @override
  String get blotThem => 'Loro';

  @override
  String blotGoal(int points) {
    return 'a $points';
  }

  @override
  String get blotContra => 'Contro';

  @override
  String get blotPass => 'Passo';

  @override
  String get blotBid => 'Dichiara';

  @override
  String get blotYourBid => 'La tua dichiarazione';

  @override
  String get blotCurrentBid => 'Puntata attuale';

  @override
  String get blotNoBidYet => 'Ancora nessuna puntata';

  @override
  String get blotCapot => 'Cappotto';

  @override
  String get blotNoTrump => 'SA';

  @override
  String get blotYourTurn => 'Tocca a te';

  @override
  String blotFollowSuit(String suit) {
    return 'rispondi a $suit';
  }

  @override
  String blotTrickTo(String name) {
    return '$name prende la presa';
  }

  @override
  String get blotLastTrick => 'Ultima presa';

  @override
  String get blotTricks => 'Prese';

  @override
  String get blotTableColors => 'Colore del tavolo';

  @override
  String get blotPaletteTiffany => 'Tiffany';

  @override
  String get blotPaletteFelt => 'Panno';

  @override
  String get blotPaletteNight => 'Notte';

  @override
  String get blotNewDeal => 'Nuova mano';

  @override
  String blotBidding(int n) {
    return 'Asta · mano $n';
  }

  @override
  String get blotYourCall => 'Tocca a te';

  @override
  String get blotPartner => 'partner';

  @override
  String get blotPhraseNice => 'Bella!';

  @override
  String get blotPhraseGo => 'Dai!';

  @override
  String get blotPhraseOops => 'Ahi…';

  @override
  String get blotPhraseThink => 'Pensa!';

  @override
  String get blotBidLess => 'Meno';

  @override
  String get blotBidMore => 'Più';

  @override
  String get blotSpades => 'Picche';

  @override
  String get blotHearts => 'Cuori';

  @override
  String get blotDiamonds => 'Quadri';

  @override
  String get blotClubs => 'Fiori';

  @override
  String get blotSettings => 'Impostazioni di gioco';

  @override
  String get blotRecontra => 'Surcontro';

  @override
  String get blotCapotShort => 'CP';

  @override
  String get blotCards => 'Carte';

  @override
  String get blotDeckEnglish => 'Inglesi';

  @override
  String get blotDeckFrench => 'Francesi';

  @override
  String get blotDeckSimple => 'Semplici';

  @override
  String get blotTerz => 'Terza';

  @override
  String get blotFour => 'Poker';

  @override
  String get blotBlot => 'Belote';

  @override
  String get blotDealMade => 'Contratto fatto';

  @override
  String get blotDealFailed => 'Contratto perso';

  @override
  String get blotScoreBid => 'Contratto';

  @override
  String get blotScorePoints => 'Punti';

  @override
  String get blotScoreTotal => 'Totale';

  @override
  String get blotGameOver => 'Partita finita';

  @override
  String get blotNewGame => 'Nuova partita';

  @override
  String get blotAllPassed => 'Tutti passano';

  @override
  String get blotAnnounce => 'Dichiara:';

  @override
  String get blotPickSeat => 'Tocca un posto libero';

  @override
  String get blotInProgress => 'Partita a blot in corso';

  @override
  String get blotOpenTable => 'Apri il tavolo';

  @override
  String get blotReady => 'Pronto';

  @override
  String get blotJoin => 'Gioco';

  @override
  String get blotRandomHint => 'I posti saranno sorteggiati';

  @override
  String blotReadyCount(int n) {
    return 'Pronti: $n su 4';
  }

  @override
  String get blotSeatsPick => 'Scegli i posti';

  @override
  String get blotSeatsRandom => 'Posti a caso';

  @override
  String get blotDeclare => 'Dichiara';

  @override
  String get blotNoDeclare => 'Non dichiarare';

  @override
  String get blotEnded => 'Partita terminata';

  @override
  String blotYouHave(String combos) {
    return 'Hai: $combos';
  }

  @override
  String get removedFromChat => 'Il proprietario ti ha rimosso da questa chat';

  @override
  String removedCaps(int count) {
    return 'RIMOSSI · $count';
  }

  @override
  String get letBack => 'Riammetti';

  @override
  String letBackDone(String name) {
    return '$name può rientrare con il codice';
  }

  @override
  String get couldNotLetBack => 'Impossibile riammettere';

  @override
  String get accountBanned =>
      'Questo account è stato bloccato per violazione delle regole';

  @override
  String get tryAgainInMinute => 'Riprova tra un minuto';

  @override
  String get notifications => 'Notifiche';

  @override
  String get unmute => 'Riattiva';

  @override
  String get muteFor1Hour => 'Per 1 ora';

  @override
  String get muteFor8Hours => 'Per 8 ore';

  @override
  String get muteFor1Week => 'Per 1 settimana';

  @override
  String get muteForever => 'Sempre';

  @override
  String get notificationsOn => 'Attive';

  @override
  String mutedUntil(String time) {
    return 'Disattivate fino a $time';
  }

  @override
  String get mutedForever => 'Disattivate';

  @override
  String get mutedChat => 'Silenziata';

  @override
  String get couldNotMute => 'Impossibile modificare le notifiche';

  @override
  String get pinnedChat => 'Fissata';

  @override
  String get tooManyPinned => 'Puoi fissare fino a 5 chat';

  @override
  String get couldNotPinChat => 'Impossibile fissare la chat';

  @override
  String get attachFile => 'File';

  @override
  String get shareTo => 'Invia a…';

  @override
  String sentTo(String title) {
    return 'Inviato a $title';
  }

  @override
  String get couldNotShare => 'Invio non riuscito';

  @override
  String get select => 'Seleziona';

  @override
  String selectedCount(int count) {
    return 'Selezionati: $count';
  }

  @override
  String get deleteForMe => 'Elimina per me';

  @override
  String get deleteForEveryone => 'Elimina per tutti';

  @override
  String deleteMessagesTitle(int count) {
    return 'Eliminare i messaggi: $count?';
  }

  @override
  String get deleteForMeBody => 'Sparirà solo per te.';

  @override
  String get markAsRead => 'Segna come letto';

  @override
  String get admin => 'admin';

  @override
  String get makeAdmin => 'Rendi admin';

  @override
  String get removeAdmin => 'Togli i diritti di admin';

  @override
  String get removeFromChat => 'Rimuovi dalla chat';

  @override
  String get couldNotChangeAdmin => 'Impossibile modificare gli admin';

  @override
  String get groupDescription => 'Descrizione';

  @override
  String get addDescription => 'Aggiungi una descrizione';

  @override
  String get couldNotSaveDescription => 'Impossibile salvare la descrizione';

  @override
  String get muteChat => 'Silenzia';

  @override
  String get aboutYou => 'Su di te';

  @override
  String get aboutHint => 'Qualche parola su di te';

  @override
  String get aboutSaved => 'Salvato';

  @override
  String get couldNotSaveAbout => 'Impossibile salvare';

  @override
  String get chatSettings => 'Impostazioni della chat';

  @override
  String get gameInProgress => 'Qui stanno già giocando altri due';

  @override
  String get callAction => 'Chiama';

  @override
  String get videoAction => 'Video';

  @override
  String get sharedMedia => 'Foto, vocali e file';

  @override
  String groupsTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Siete insieme in $count gruppi',
      one: 'Siete insieme in 1 gruppo',
    );
    return '$_temp0';
  }

  @override
  String get liveTyping => 'Scrittura dal vivo';

  @override
  String get liveTypingHint =>
      'Nelle chat private vedi cosa scrive l\'altra persona e lei vede il tuo testo, se l\'ha attivato anche lei. Disattivato: nessuno vede il testo dell\'altro, solo «sta scrivendo…».';

  @override
  String get liveTypingNotice =>
      'La scrittura dal vivo è attiva: nelle chat private l\'altra persona vede il tuo testo mentre scrivi, se l\'ha attiva anche lei. Puoi disattivarla nel profilo.';

  @override
  String get shareMyCode => 'Condividi il mio codice';

  @override
  String get tipPullNotch => 'Trascina giù: giochi, YouTube e altro';

  @override
  String get tipSwipeReply => 'Scorri un messaggio verso destra per rispondere';

  @override
  String get tipDoubleTapLike =>
      'Tocca due volte un messaggio per mettere mi piace';

  @override
  String get tipHoldMenu =>
      'Tieni premuto un messaggio per copiarlo, inoltrarlo, fissarlo o eliminarlo';

  @override
  String tipOf(int index, int count) {
    return 'Suggerimento $index di $count';
  }

  @override
  String get gotIt => 'Ho capito';

  @override
  String get profileSectionYou => 'Tu';

  @override
  String get privacy => 'Privacy';

  @override
  String get chatIsCodeTitle => 'Una chat è un codice di 6 caratteri';

  @override
  String get chatIsCodeBody =>
      'Hai ricevuto un codice da un amico? Inseriscilo per entrare. Dai il tuo codice agli altri perché possano scriverti.';

  @override
  String get enterChatCode => 'Entra con un codice';

  @override
  String get joinGroupHint => 'I membri vedranno il tuo nome e la tua foto';

  @override
  String get codeFieldLabel => 'Codice della chat o del profilo';

  @override
  String get codeFieldHint => 'Codice';

  @override
  String get codeKindsHint =>
      '6 caratteri: un gruppo, 8: il profilo di una persona';

  @override
  String get alreadyMember => 'Sei già in questa chat';

  @override
  String get groupLabel => 'Gruppo';

  @override
  String get whoCanJoin => 'Chi può entrare';

  @override
  String get privateGroup => 'Gruppo privato';

  @override
  String get privateGroupHint =>
      'Possono entrare e leggere i messaggi solo le persone accettate da te o da un admin';

  @override
  String get openGroupHint =>
      'Chiunque abbia il codice può leggere i messaggi ed entrare';

  @override
  String get privateGroupGuestHint =>
      'Questo gruppo è privato. Chiedi di entrare per vedere i messaggi';

  @override
  String get askToJoinHint =>
      'Il proprietario o un admin vedrà la tua richiesta';

  @override
  String get joinRequestSentHint =>
      'Richiesta inviata. Riceverai una notifica quando verrai accettato';

  @override
  String get joinRequestDeclinedHint =>
      'La tua richiesta è stata rifiutata. Puoi chiedere di nuovo tra un giorno';

  @override
  String get cancelJoinRequest => 'Richiesta inviata · Annulla';

  @override
  String get requestToJoin => 'Chiedi di entrare';

  @override
  String get joinRequests => 'Richieste di ingresso';

  @override
  String get noJoinRequests => 'Nessuna richiesta';

  @override
  String joinRequestsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count in attesa',
      one: '$count in attesa',
    );
    return '$_temp0';
  }

  @override
  String joinRequestAccepted(String name) {
    return '$name ora è nel gruppo';
  }

  @override
  String get pinChat => 'Fissa in alto';

  @override
  String get unpinChat => 'Sblocca';

  @override
  String get hideChat => 'Nascondi chat';

  @override
  String get unhideChat => 'Mostra nell\'elenco';

  @override
  String get hideChatTitle => 'Nascondi chat';

  @override
  String get hideChatExplain =>
      'Scegli una password o una parola segreta. La chat sparisce dall\'elenco, dalle cartelle e dalle notifiche; per trovarla, scrivi la parola nella ricerca delle chat. Gli altri non lo sapranno.';

  @override
  String get secretWordHint => 'Parola segreta';

  @override
  String get chatHidden =>
      'Chat nascosta. Scrivi la tua parola nella ricerca per trovarla';

  @override
  String get chatUnhidden => 'La chat è di nuovo nell\'elenco';

  @override
  String get couldNotHideChat => 'Impossibile modificare la chat';

  @override
  String get hiddenChat => 'Nascosta';

  @override
  String get hiddenChatHint =>
      'Visibile solo scrivendo la parola segreta nella ricerca delle chat';

  @override
  String get searchYoutube => 'Cerca su YouTube';

  @override
  String get searchYoutubeHint =>
      'Scrivi cosa cercare e premi Cerca sulla tastiera';

  @override
  String get continueOnYoutube => 'Continuiamo su YouTube';

  @override
  String get openYoutube => 'Apri YouTube';

  @override
  String get videoOnlyOnYoutube =>
      'Questo video si può guardare solo su YouTube';

  @override
  String get liveNow => 'LIVE';

  @override
  String get youtubeSite => 'YouTube';
}
