// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get cancel => 'Abbrechen';

  @override
  String get save => 'Speichern';

  @override
  String get delete => 'Löschen';

  @override
  String get close => 'Schließen';

  @override
  String get back => 'Zurück';

  @override
  String get clear => 'Leeren';

  @override
  String get paste => 'Einfügen';

  @override
  String get reset => 'Zurücksetzen';

  @override
  String get copy => 'Kopieren';

  @override
  String get copied => 'Kopiert';

  @override
  String get share => 'Teilen';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get done => 'Fertig';

  @override
  String get remove => 'Entfernen';

  @override
  String get signIn => 'Anmelden';

  @override
  String get signOut => 'Abmelden';

  @override
  String get accept => 'Annehmen';

  @override
  String get decline => 'Ablehnen';

  @override
  String get search => 'Suchen';

  @override
  String get noConnection => 'Keine Verbindung';

  @override
  String get someone => 'Jemand';

  @override
  String get you => 'Du';

  @override
  String get online => 'online';

  @override
  String get noName => 'Kein Name';

  @override
  String get today => 'Heute';

  @override
  String get yesterday => 'Gestern';

  @override
  String get photo => 'Foto';

  @override
  String get voiceMessage => 'Sprachnachricht';

  @override
  String get call => 'Anruf';

  @override
  String get videoCall => 'Videoanruf';

  @override
  String get sending => 'Wird gesendet…';

  @override
  String get chatCodeCaps => 'CHAT-CODE';

  @override
  String get chatColors => 'Chatfarben';

  @override
  String get chatWallpaper => 'Hintergrundmuster';

  @override
  String get chatWallpaperHint =>
      'Ein Muster über dem Chat-Hintergrund. Wähle ein fertiges oder erstelle dein eigenes aus Emojis: Emojis eingeben und auf „Erstellen“ tippen.';

  @override
  String get wallpaperEmojiHint => 'Emojis eingeben, z. B. 🐱🌙⭐';

  @override
  String get wallpaperGenerate => 'Erstellen';

  @override
  String get wallpaperNeedEmoji => 'Füge mindestens ein Emoji hinzu';

  @override
  String get appColors => 'App-Farben';

  @override
  String get glassDesign => 'Glasdesign';

  @override
  String get glassDesignHint =>
      'Aus: schlichte weiße Flächen ohne Unschärfe. Probier es, wenn die App ruckelt.';

  @override
  String get colorSets => 'Farbsets';

  @override
  String get colorSetsHint =>
      'Tippe auf einen Kreis, um Akzent, Hintergrund und Karten auf einmal zu ändern. Der letzte steht für eigene Farben.';

  @override
  String get colorSetsCustomHint =>
      'Eigene Farben: wähle unten jede einzeln oder tippe auf ein Set.';

  @override
  String get noMessagesYet => 'Noch keine Nachrichten';

  @override
  String get newChat => 'Neuer Chat';

  @override
  String get newGroup => 'Neue Gruppe';

  @override
  String get chatName => 'Chatname';

  @override
  String get profile => 'Profil';

  @override
  String get removePhoto => 'Foto entfernen';

  @override
  String get couldNotChangePhoto => 'Foto konnte nicht geändert werden';

  @override
  String get yourTurn => 'Du bist dran';

  @override
  String get theirTurn => 'Gegner ist dran';

  @override
  String get waitingForPlayer => 'Warten auf Mitspieler';

  @override
  String get watching => 'Du schaust zu';

  @override
  String get draw => 'Unentschieden';

  @override
  String get youWon => 'Gewonnen! 🎉';

  @override
  String get youLost => 'Verloren';

  @override
  String get ticTacToe => 'Tic-Tac-Toe';

  @override
  String get pause => 'Pause';

  @override
  String get play => 'Abspielen';

  @override
  String get callEnded => 'Anruf beendet';

  @override
  String get couldNotConnect => 'Verbindung fehlgeschlagen';

  @override
  String get connectionLost => 'Verbindung verloren';

  @override
  String get declined => 'Abgelehnt';

  @override
  String get canceled => 'Abgebrochen';

  @override
  String get alreadyInCall => 'Du bist schon in einem Anruf';

  @override
  String typingName(String name) {
    return '$name schreibt…';
  }

  @override
  String get allowPhotosToSave =>
      'Erlaube den Zugriff auf Fotos, um Bilder zu speichern';

  @override
  String get couldNotSavePhoto => 'Foto konnte nicht gespeichert werden';

  @override
  String get chatNotFoundGeneric => 'Chat nicht gefunden';

  @override
  String get waitStillSending => 'Einen Moment, wird noch gesendet';

  @override
  String get googleNotSetUp =>
      'Die Google-Anmeldung ist für diese App noch nicht eingerichtet';

  @override
  String get switchAccountTitle => 'Konto wechseln?';

  @override
  String switchAccountMessage(String what) {
    return 'Diese $what gehört bereits zu einem anderen SKap-Konto. Wenn du dich damit anmeldest, ersetzt es dein aktuelles Konto auf diesem Telefon, und seine Chats sind hier nicht mehr verfügbar.';
  }

  @override
  String get couldNotSignIn =>
      'Anmeldung fehlgeschlagen. Prüfe die Internetverbindung';

  @override
  String get newVersionAvailable => 'Eine neue Version ist verfügbar';

  @override
  String get update => 'Aktualisieren';

  @override
  String get updateRequired => 'Update erforderlich';

  @override
  String get versionNoLongerWorks =>
      'Diese Version von SKap funktioniert nicht mehr. Aktualisiere die App, um weiter zu chatten.';

  @override
  String get previewHi => 'Hallo! Wie geht\'s?';

  @override
  String get previewGreat => 'Super, danke! 😊';

  @override
  String get googleDidNotConfirm => 'Google hat das Konto nicht bestätigt';

  @override
  String get couldNotSendCode => 'Code konnte nicht gesendet werden';

  @override
  String get notSignedIn => 'Nicht angemeldet';

  @override
  String get errInvalidPhone => 'Diese Telefonnummer ist ungültig';

  @override
  String get errWrongCode => 'Falscher Code';

  @override
  String get errCodeExpired =>
      'Der Code ist abgelaufen. Fordere einen neuen an';

  @override
  String get errTooManyAttempts =>
      'Zu viele Versuche. Versuche es später erneut';

  @override
  String get errSmsLimit => 'SMS-Limit erreicht. Versuche es später erneut';

  @override
  String get errNoInternet => 'Keine Internetverbindung';

  @override
  String get errSignInNotEnabled =>
      'Diese Anmeldeart ist für diese App noch nicht aktiviert';

  @override
  String get errAccountDisabled => 'Dieses Konto ist deaktiviert';

  @override
  String get errAlreadyLinked => 'Bereits zu deinem Konto hinzugefügt';

  @override
  String get errSomethingWrong => 'Etwas ist schiefgelaufen';

  @override
  String forwardingTo(String title) {
    return 'Wird an $title weitergeleitet…';
  }

  @override
  String forwardedTo(String title) {
    return 'An $title weitergeleitet';
  }

  @override
  String get couldNotForward => 'Weiterleiten fehlgeschlagen';

  @override
  String get forwardTo => 'Weiterleiten an';

  @override
  String get checkmateWon => 'Schachmatt — gewonnen! 🎉';

  @override
  String get checkmateLost => 'Schachmatt — verloren';

  @override
  String get checkYourTurn => 'Schach! Du bist dran';

  @override
  String get promoteTo => 'Umwandeln in';

  @override
  String get keepTaking => 'Weiter schlagen';

  @override
  String get releaseToStart => 'Loslassen zum Starten';

  @override
  String get pullToStartGame => 'Ziehen, um ein Spiel zu starten';

  @override
  String get originalDeleted => 'Die ursprüngliche Nachricht wurde gelöscht';

  @override
  String get couldNotLoadOriginal =>
      'Ursprüngliche Nachricht konnte nicht geladen werden';

  @override
  String get couldNotFindOriginal => 'Ursprüngliche Nachricht nicht gefunden';

  @override
  String get deleteMessageTitle => 'Nachricht löschen?';

  @override
  String get deleteMessageBody => 'Sie wird für alle in diesem Chat gelöscht.';

  @override
  String get chat => 'Chat';

  @override
  String get latestMessages => 'Neueste Nachrichten';

  @override
  String get typing => 'schreibt…';

  @override
  String peopleTyping(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen schreiben…',
      one: '$count Person schreibt…',
    );
    return '$_temp0';
  }

  @override
  String get onlyYou => 'nur du';

  @override
  String membersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Mitglieder',
      one: '$count Mitglied',
    );
    return '$_temp0';
  }

  @override
  String membersOnline(String members, int online) {
    return '$members, $online online';
  }

  @override
  String get lastSeenJustNow => 'gerade eben online';

  @override
  String lastSeenMinutes(int minutes) {
    return 'vor $minutes Min. online';
  }

  @override
  String lastSeenToday(String time) {
    return 'heute um $time online';
  }

  @override
  String lastSeenYesterday(String time) {
    return 'gestern um $time online';
  }

  @override
  String lastSeenOn(String date) {
    return 'zuletzt online am $date';
  }

  @override
  String get copyYoutubeFirst => 'Kopiere zuerst einen YouTube-Link';

  @override
  String get couldNotStartVideo => 'Video konnte nicht gestartet werden';

  @override
  String get exitFullScreen => 'Vollbild beenden';

  @override
  String get stopWatching => 'Zuschauen beenden';

  @override
  String get tapToJoin => 'Tippe zum Beitreten';

  @override
  String get restart => 'Neu starten';

  @override
  String get openingFullScreen => 'Vollbild wird geöffnet…';

  @override
  String get pullForFullScreen => 'Nach unten ziehen für Vollbild';

  @override
  String get back10Seconds => '10 Sekunden zurück';

  @override
  String get forward10Seconds => '10 Sekunden vor';

  @override
  String get playbackSpeed => 'Wiedergabegeschwindigkeit';

  @override
  String get subtitles => 'Untertitel';

  @override
  String get noSubtitles => 'Dieses Video hat keine Untertitel';

  @override
  String get reply => 'Antworten';

  @override
  String get forward => 'Weiterleiten';

  @override
  String get moreReactions => 'Weitere Reaktionen';

  @override
  String get games => 'Spiele';

  @override
  String get chess => 'Schach';

  @override
  String get checkers => 'Dame';

  @override
  String get seen => 'Gelesen';

  @override
  String get sent => 'Gesendet';

  @override
  String forwardedFrom(String name) {
    return 'Weitergeleitet von $name';
  }

  @override
  String get callOutgoing => 'Ausgehender Anruf';

  @override
  String get callIncoming => 'Eingehender Anruf';

  @override
  String get callDeclined => 'Abgelehnter Anruf';

  @override
  String get callCancelled => 'Abgebrochener Anruf';

  @override
  String get callMissed => 'Verpasster Anruf';

  @override
  String get videoOutgoing => 'Ausgehender Videoanruf';

  @override
  String get videoIncoming => 'Eingehender Videoanruf';

  @override
  String get videoDeclined => 'Abgelehnter Videoanruf';

  @override
  String get videoCancelled => 'Abgebrochener Videoanruf';

  @override
  String get videoMissed => 'Verpasster Videoanruf';

  @override
  String get couldNotPlayVoice =>
      'Sprachnachricht konnte nicht abgespielt werden';

  @override
  String get watchTogether => 'Zusammen ansehen';

  @override
  String get pickSlotThenEmoji => 'Wähle einen Platz, dann ein Emoji';

  @override
  String get quickReactions => 'Schnellreaktionen';

  @override
  String get savedToGallery => 'In der Galerie gespeichert';

  @override
  String get notEnoughSpace => 'Nicht genug Speicherplatz';

  @override
  String get saveToGallery => 'In Galerie speichern';

  @override
  String removeMemberTitle(String name) {
    return '$name entfernen?';
  }

  @override
  String get removeMemberBody =>
      'Die Person verliert den Zugriff auf diesen Chat und kann mit dem Code erst wieder beitreten, wenn du sie zurücklässt.';

  @override
  String get couldNotRemoveMember => 'Mitglied konnte nicht entfernt werden';

  @override
  String get couldNotRenameChat => 'Chat konnte nicht umbenannt werden';

  @override
  String get changeChatPhoto => 'Chatfoto ändern';

  @override
  String get renameChat => 'Chat umbenennen';

  @override
  String get copyCode => 'Code kopieren';

  @override
  String get photosAndVoice => 'Fotos & Sprachnachrichten';

  @override
  String membersCaps(int count) {
    return 'MITGLIEDER · $count';
  }

  @override
  String get deleteChat => 'Chat löschen';

  @override
  String get leaveChat => 'Chat verlassen';

  @override
  String get member => 'Mitglied';

  @override
  String nameYou(String name) {
    return '$name (du)';
  }

  @override
  String removeName(String name) {
    return '$name entfernen';
  }

  @override
  String sharePersonText(String link) {
    return 'Schreib mir in SKap: $link';
  }

  @override
  String shareChatText(String name, String link) {
    return 'Komm in meinen Chat „$name“ in SKap: $link';
  }

  @override
  String get chatReady => 'Dein Chat ist bereit';

  @override
  String get shareCodeToInvite => 'Teile diesen Code, um andere einzuladen';

  @override
  String get enterChat => 'Chat öffnen';

  @override
  String get searchMessages => 'Nachrichten suchen';

  @override
  String get couldNotSearch => 'Suche fehlgeschlagen';

  @override
  String get checkInternetTryAgain =>
      'Prüfe die Internetverbindung und versuche es erneut';

  @override
  String get searchThisChat => 'Diesen Chat durchsuchen';

  @override
  String get findByWord => 'Finde jede Nachricht über ein Wort darin';

  @override
  String get nothingFound => 'Nichts gefunden';

  @override
  String get tryAnotherWord => 'Versuche ein anderes Wort';

  @override
  String get userNotAuthenticated => 'Nicht angemeldet';

  @override
  String get failedSaveName => 'Name konnte nicht gespeichert werden';

  @override
  String get failedCreateChat => 'Chat konnte nicht erstellt werden';

  @override
  String get failedSendPhoto => 'Foto konnte nicht gesendet werden';

  @override
  String get failedSendVoice => 'Sprachnachricht konnte nicht gesendet werden';

  @override
  String get media => 'Medien';

  @override
  String get photos => 'Fotos';

  @override
  String get voice => 'Sprache';

  @override
  String get noPhotosYet => 'Noch keine Fotos';

  @override
  String get noVoiceYet => 'Noch keine Sprachnachrichten';

  @override
  String get couldNotLoad => 'Laden fehlgeschlagen';

  @override
  String get ringing => 'Klingelt…';

  @override
  String get connecting => 'Verbinden…';

  @override
  String get reconnecting => 'Neu verbinden…';

  @override
  String get mute => 'Stumm';

  @override
  String get camera => 'Kamera';

  @override
  String get flip => 'Wechseln';

  @override
  String get speaker => 'Lautsprecher';

  @override
  String get end => 'Beenden';

  @override
  String get allowMicForVoice =>
      'Erlaube den Mikrofonzugriff, um Sprachnachrichten aufzunehmen';

  @override
  String get couldNotStartRecording => 'Aufnahme konnte nicht gestartet werden';

  @override
  String get couldNotSaveRecording =>
      'Aufnahme konnte nicht gespeichert werden';

  @override
  String get chooseFromGallery => 'Aus Galerie wählen';

  @override
  String get takePhoto => 'Foto aufnehmen';

  @override
  String get upTo10Photos => 'Bis zu 10 Fotos auf einmal';

  @override
  String get couldNotOpenPhoto => 'Foto konnte nicht geöffnet werden';

  @override
  String replyTo(String name) {
    return 'Antwort an $name';
  }

  @override
  String get editMessage => 'Nachricht bearbeiten';

  @override
  String get addCaption => 'Bildunterschrift hinzufügen...';

  @override
  String get messageHint => 'Nachricht...';

  @override
  String get attachPhoto => 'Foto anhängen';

  @override
  String get send => 'Senden';

  @override
  String get recordVoice => 'Sprachnachricht aufnehmen';

  @override
  String get cancelRecording => 'Aufnahme abbrechen';

  @override
  String get recording => 'Aufnahme…';

  @override
  String get sendVoice => 'Sprachnachricht senden';

  @override
  String get join => 'Beitreten';

  @override
  String get tapAgainToExit => 'Nochmal tippen, um die App zu verlassen.';

  @override
  String get messages => 'Nachrichten';

  @override
  String get searchChats => 'Chats durchsuchen...';

  @override
  String get noChatsYet => 'Noch keine Chats';

  @override
  String get noChatsHint =>
      'Tippe auf +, um einen Chat oder eine Nachricht zu starten';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get noChatsFound => 'Keine Chats gefunden';

  @override
  String get tryDifferentName => 'Versuche einen anderen Namen oder Code';

  @override
  String get draftLabel => 'Entwurf: ';

  @override
  String get unreadMessages => 'Ungelesene Nachrichten';

  @override
  String unreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ungelesene Nachrichten',
      one: '$count ungelesene Nachricht',
    );
    return '$_temp0';
  }

  @override
  String get theyInAnotherCall => 'Die Person ist in einem anderen Anruf';

  @override
  String get callsOnlyForTwo => 'Anrufe gibt es nur in Chats zu zweit';

  @override
  String get couldNotCall => 'Anruf fehlgeschlagen';

  @override
  String get couldNotCallMic => 'Anruf fehlgeschlagen: erlaube das Mikrofon';

  @override
  String get answeredElsewhere => 'Auf einem anderen Gerät angenommen';

  @override
  String get allowCameraForVideo =>
      'Erlaube die Kamera, um dein Video zu zeigen';

  @override
  String get noAnswer => 'Keine Antwort';

  @override
  String get account => 'Konto';

  @override
  String get addPhoneNumber => 'Telefonnummer hinzufügen';

  @override
  String get numberWord => 'Nummer';

  @override
  String get numberSavedEnterName =>
      'Nummer gespeichert. Gib jetzt deinen Namen ein';

  @override
  String get phoneAdded => 'Telefonnummer hinzugefügt';

  @override
  String get restoreAccount => 'Konto wiederherstellen';

  @override
  String get phoneNumber => 'Telefonnummer';

  @override
  String enterCodeSentTo(String phone) {
    return 'Gib den Code ein, den wir an $phone gesendet haben';
  }

  @override
  String get restorePhoneHint =>
      'Gib die Nummer ein, die du deinem Konto hinzugefügt hast. Dein Name und deine Chats kommen zurück.';

  @override
  String get addPhoneHint =>
      'Füge deine Nummer hinzu, um Namen und Chats nach einer Neuinstallation oder einem Telefonwechsel zu behalten.';

  @override
  String get onlyYouSeeNumber => 'Nur du siehst deine Nummer.';

  @override
  String get invalidPhone => 'Ungültige Telefonnummer';

  @override
  String get confirm => 'Bestätigen';

  @override
  String get sendCode => 'Code senden';

  @override
  String get changeNumber => 'Nummer ändern';

  @override
  String resendIn(int seconds) {
    return 'Erneut senden in $seconds s';
  }

  @override
  String get resendCode => 'Code erneut senden';

  @override
  String get welcome => 'Willkommen bei SKap';

  @override
  String get onboardingText =>
      'Melde dich an, um loszulegen. Dein Name und deine Chats bleiben bei deinem Konto, auf jedem Telefon.';

  @override
  String get onboardingHeadline =>
      'Chats, die man mit einem\nCode aus sechs Buchstaben betritt';

  @override
  String get onboardingPullHint => 'Zieh den Tropfen nach oben';

  @override
  String get continueWithGoogle => 'Weiter mit Google';

  @override
  String get continueWithApple => 'Weiter mit Apple';

  @override
  String get addGoogleAccount => 'Google-Konto hinzufügen';

  @override
  String get googleInUseMessage =>
      'Dieses Google-Konto gehört bereits zu einem anderen SKap-Konto. Wenn du dich damit anmeldest, ersetzt es dein aktuelles Konto auf diesem Telefon, und seine Chats sind hier nicht mehr verfügbar.';

  @override
  String get errUseGoogle =>
      'Zu dieser E-Mail gibt es schon ein SKap-Konto. Melde dich mit Google an';

  @override
  String get couldNotOpenChat => 'Chat konnte nicht geöffnet werden';

  @override
  String get noOneHasCode =>
      'Niemand hat diesen Code. Prüfe ihn und versuche es erneut.';

  @override
  String get message => 'Schreiben';

  @override
  String get chooseNewPhoto => 'Neues Foto wählen';

  @override
  String get couldNotRemovePhoto => 'Foto konnte nicht entfernt werden';

  @override
  String get signOutTitle => 'Abmelden?';

  @override
  String get signOutBody =>
      'Deine Chats bleiben bei deinem Konto. Melde dich auf dieselbe Weise an, um sie zurückzubekommen, oder mit einem anderen Konto.';

  @override
  String get deleteAccount => 'Konto löschen';

  @override
  String get deleteAccountTitle => 'Konto löschen?';

  @override
  String get deleteAccountBody =>
      'Dein Profil, die Chats, die du erstellt hast, und alle Nachrichten, Fotos und Sprachnachrichten, die du gesendet hast, werden für alle gelöscht. Das lässt sich nicht rückgängig machen.';

  @override
  String get couldNotDeleteAccount =>
      'Das Konto konnte nicht gelöscht werden. Prüfe die Verbindung und versuch es noch einmal.';

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String get report => 'Melden';

  @override
  String get reportTitle => 'Was ist los?';

  @override
  String get reportNote =>
      'Nur wir sehen deine Meldung: Die Person erfährt nichts davon. Wir prüfen Meldungen innerhalb von 24 Stunden.';

  @override
  String get reasonSpam => 'Spam oder Betrug';

  @override
  String get reasonHarassment => 'Belästigung oder Mobbing';

  @override
  String get reasonHate => 'Hassrede';

  @override
  String get reasonSexual => 'Sexuelle Inhalte';

  @override
  String get reasonViolence => 'Gewalt oder Drohungen';

  @override
  String get reasonSelfHarm => 'Selbstverletzung';

  @override
  String get reasonIllegal => 'Etwas Illegales';

  @override
  String get reasonOther => 'Etwas anderes';

  @override
  String alsoBlock(String name) {
    return '$name auch blockieren';
  }

  @override
  String get reportSent => 'Danke. Wir prüfen das innerhalb von 24 Stunden.';

  @override
  String get couldNotReport =>
      'Die Meldung konnte nicht gesendet werden. Versuch es noch einmal.';

  @override
  String get block => 'Blockieren';

  @override
  String get unblock => 'Blockierung aufheben';

  @override
  String blockTitle(String name) {
    return '$name blockieren?';
  }

  @override
  String get blockBody =>
      'Du siehst keine Nachrichten mehr von dieser Person und bekommst keine Anrufe. Sie erfährt nichts davon.';

  @override
  String blockedToast(String name) {
    return '$name ist blockiert';
  }

  @override
  String unblockedToast(String name) {
    return '$name ist nicht mehr blockiert';
  }

  @override
  String get couldNotBlock =>
      'Blockieren fehlgeschlagen. Versuch es noch einmal.';

  @override
  String get couldNotUnblock =>
      'Aufheben fehlgeschlagen. Versuch es noch einmal.';

  @override
  String get blockedPeople => 'Blockierte Personen';

  @override
  String get noBlockedPeople => 'Du hast niemanden blockiert';

  @override
  String get termsOfUse => 'Nutzungsbedingungen';

  @override
  String get termsLink => 'Nutzungsbedingungen';

  @override
  String get privacyLink => 'Datenschutzerklärung';

  @override
  String agreeToTerms(String terms, String privacy) {
    return 'Wenn du fortfährst, stimmst du den $terms und der $privacy zu.';
  }

  @override
  String get nameSaved => 'Name gespeichert';

  @override
  String get noNameYet => 'Noch kein Name';

  @override
  String get yourCode => 'Dein Code';

  @override
  String get yourName => 'Dein Name';

  @override
  String get enterYourName => 'Gib deinen Namen ein';

  @override
  String get appearance => 'Darstellung';

  @override
  String get language => 'Sprache';

  @override
  String get ringtone => 'Klingelton';

  @override
  String get ringtoneSystem => 'Klingelton des Telefons';

  @override
  String get ringtoneFromPhone => 'Klingeltöne des Telefons';

  @override
  String get ringtoneFromFile => 'Eigene Datei';

  @override
  String get ringtoneHint =>
      'Anrufe aus SKap klingeln mit der hier gewählten Melodie, die übrigen Anrufe des Telefons mit ihrer eigenen.';

  @override
  String get ringtoneIosHint =>
      'Auf dem iPhone klingeln Anrufe aus SKap mit dem Klingelton aus Einstellungen → Töne & Haptik.';

  @override
  String get messageSound => 'Nachrichtenton';

  @override
  String get messageSoundSystem => 'Mitteilungston des Telefons';

  @override
  String get messageSoundFromPhone => 'Töne des Telefons';

  @override
  String get messageSoundHint =>
      'So klingen neue Nachrichten in SKap; andere Apps behalten ihre Töne.';

  @override
  String get messageSoundIosHint =>
      'So klingen neue Nachrichten in SKap; andere Apps behalten ihre Töne. Die Datei wird auf 30 Sekunden gekürzt.';

  @override
  String get soundSent => 'Ton beim Senden';

  @override
  String get soundReceived => 'Ton bei neuen Nachrichten';

  @override
  String get soundTyping => 'Ton, wenn jemand schreibt';

  @override
  String get create => 'Erstellen';

  @override
  String get enterChatName => 'Chatnamen eingeben';

  @override
  String get moveAndPinch => 'Verschieben und zoomen, um den Kreis zu füllen';

  @override
  String get deleteChatTitle => 'Chat löschen?';

  @override
  String get leaveChatTitle => 'Chat verlassen?';

  @override
  String deleteChatBody(String title) {
    return '„$title“ und alle Nachrichten werden für alle gelöscht. Das kann nicht rückgängig gemacht werden.';
  }

  @override
  String leaveChatBody(String title) {
    return 'Du verlässt „$title“. Mit dem Code kannst du wieder beitreten.';
  }

  @override
  String get leave => 'Verlassen';

  @override
  String get incomingCalls => 'Eingehende Anrufe';

  @override
  String get missedCalls => 'Verpasste Anrufe';

  @override
  String get callInProgress => 'Anruf läuft';

  @override
  String get hangUp => 'Auflegen';

  @override
  String get slotAccent => 'Akzent';

  @override
  String get slotAccentHint => 'Buttons, Hervorhebungen, Online-Status';

  @override
  String get slotBackground => 'Hintergrund';

  @override
  String get slotBackgroundHint => 'Hinter Chats und Nachrichten';

  @override
  String get slotCards => 'Karten';

  @override
  String get slotCardsHint => 'Blasen, Felder und Fenster';

  @override
  String get slotMyMessages => 'Meine Nachrichten';

  @override
  String get slotMyMessagesHint => 'Blasen deiner eigenen Nachrichten';

  @override
  String get slotTheirMessages => 'Nachrichten der anderen';

  @override
  String get slotTheirMessagesHint => 'Blasen der Nachrichten anderer';

  @override
  String get slotChatBackground => 'Hintergrundfarbe';

  @override
  String get slotChatBackgroundHint => 'Hinter den Nachrichten in diesem Chat';

  @override
  String get colorPaletteTitle => 'Beliebige Farbe';

  @override
  String get languageSystem => 'Wie auf dem Telefon';

  @override
  String get edited => 'bearbeitet';

  @override
  String get owner => 'Inhaber';

  @override
  String get noMessagesHint => 'Schreib die erste Nachricht';

  @override
  String get noPhotosHint => 'Hier erscheinen die Fotos aus diesem Chat';

  @override
  String get noVoiceHint =>
      'Hier erscheinen die Sprachnachrichten aus diesem Chat';

  @override
  String get noBlockedPeopleHint =>
      'Hier erscheinen Personen, die du blockierst';

  @override
  String get tryAgain => 'Erneut versuchen';

  @override
  String get watchingYouTube => 'Schauen YouTube';

  @override
  String get scanQr => 'QR-Code scannen';

  @override
  String get scanQrHint => 'Richte die Kamera auf einen SKap-QR-Code';

  @override
  String get notSinaiQr => 'Das ist kein SKap-Code';

  @override
  String get ownQrCode => 'Das ist dein eigener Code';

  @override
  String get noCameraForQr =>
      'Kein Zugriff auf die Kamera. Erlaube ihn in den Einstellungen des Telefons.';

  @override
  String get qrCode => 'QR-Code';

  @override
  String get todoList => 'To-do-Liste';

  @override
  String get todoHint => 'Neuer Eintrag';

  @override
  String get todoTitle => 'Titel (optional)';

  @override
  String get todoEmpty => 'Noch nichts hier';

  @override
  String get todoFailed => 'Liste konnte nicht geändert werden';

  @override
  String get pin => 'Anheften';

  @override
  String get unpin => 'Lösen';

  @override
  String get pinFailed => 'Angeheftete Nachricht konnte nicht geändert werden';

  @override
  String get pinned => 'Angeheftet';

  @override
  String get pinnedEmpty => 'Noch nichts angeheftet';

  @override
  String get poll => 'Umfrage';

  @override
  String get pollQuestion => 'Frage';

  @override
  String pollOption(int n) {
    return 'Option $n';
  }

  @override
  String get pollStart => 'Starten';

  @override
  String get pollNew => 'Neue Umfrage';

  @override
  String get pollEnd => 'Beenden';

  @override
  String pollVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stimmen',
      one: '1 Stimme',
      zero: 'Noch keine Stimmen',
    );
    return '$_temp0';
  }

  @override
  String get pollFailed => 'Umfrage konnte nicht geändert werden';

  @override
  String get pollNeedsMore => 'Schreib eine Frage und mindestens zwei Optionen';

  @override
  String get alarmMenu => 'Timer & Wecker';

  @override
  String get timer => 'Timer';

  @override
  String get alarm => 'Wecker';

  @override
  String get alarmLabelHint => 'Beschriftung (optional)';

  @override
  String get alarmStart => 'Starten';

  @override
  String get alarmCancel => 'Abbrechen';

  @override
  String get alarmClear => 'Entfernen';

  @override
  String get alarmPickTime => 'Zeit wählen';

  @override
  String alarmIn(String time) {
    return 'in $time';
  }

  @override
  String alarmRang(String time) {
    return 'Hat um $time geklingelt';
  }

  @override
  String get alarmTimeUp => 'Zeit ist um!';

  @override
  String get alarmStop => 'Ausschalten';

  @override
  String get alarmOpenChat => 'Chat öffnen';

  @override
  String get alarmFailed => 'Wecker konnte nicht gestellt werden';

  @override
  String get folderMain => 'Hauptliste';

  @override
  String get newFolder => 'Neuer Ordner';

  @override
  String get folderName => 'Ordnername';

  @override
  String get folderChats => 'Chats im Ordner';

  @override
  String get moveToFolder => 'In Ordner verschieben';

  @override
  String get deleteFolder => 'Ordner löschen?';

  @override
  String get deleteFolderMessage =>
      'Seine Chats kommen zurück in die Hauptliste.';

  @override
  String get folderFailed => 'Ordner konnte nicht gespeichert werden';

  @override
  String get folderEmpty => 'Hier ist noch nichts';

  @override
  String get folderEmptyHint =>
      'Halte einen Chat in der Hauptliste gedrückt und wähle diesen Ordner';

  @override
  String get allInFolders => 'Alle Chats sind in Ordnern';

  @override
  String get attachPdf => 'PDF-Datei';

  @override
  String get fileTooBig => 'Die Datei ist größer als 5 MB';

  @override
  String get sendingFile => 'Datei wird gesendet…';

  @override
  String get couldNotSendFile => 'Datei konnte nicht gesendet werden';

  @override
  String get couldNotOpenFile => 'Datei konnte nicht geöffnet werden';

  @override
  String get fileMessage => 'Datei';

  @override
  String sizeKb(String n) {
    return '$n KB';
  }

  @override
  String sizeMb(String n) {
    return '$n MB';
  }

  @override
  String get attachPhotos => 'Fotos';

  @override
  String get cameraUnavailable => 'Kamera nicht verfügbar';

  @override
  String get reactionStyle => 'Reaktionen';

  @override
  String get reactionStyleHint =>
      'Wie Reaktionen in diesem Chat aussehen. Nur für dich.';

  @override
  String get reactionsBackdrop => 'Im Hintergrund';

  @override
  String get reactionsChips => 'Unter der Nachricht';

  @override
  String get battleship => 'Schiffe versenken';

  @override
  String get seaPlaceShips => 'Stell deine Schiffe auf';

  @override
  String get seaShuffle => 'Mischen';

  @override
  String get seaReady => 'Fertig';

  @override
  String get seaOpponentPlacing => 'Gegner stellt Schiffe auf';

  @override
  String get seaMyField => 'Mein Feld';

  @override
  String get seaTheirField => 'Gegner';

  @override
  String get blotTitle => 'Bazar Blot';

  @override
  String get blotUs => 'Wir';

  @override
  String get blotThem => 'Sie';

  @override
  String blotGoal(int points) {
    return 'bis $points';
  }

  @override
  String get blotContra => 'Kontra';

  @override
  String get blotPass => 'Passe';

  @override
  String get blotBid => 'Ansagen';

  @override
  String get blotYourBid => 'Ihr Gebot';

  @override
  String get blotCurrentBid => 'Aktuelles Gebot';

  @override
  String get blotNoBidYet => 'Noch keine Gebote';

  @override
  String get blotCapot => 'Kapot';

  @override
  String get blotNoTrump => 'OT';

  @override
  String get blotYourTurn => 'Du bist dran';

  @override
  String blotFollowSuit(String suit) {
    return '$suit bedienen';
  }

  @override
  String blotTrickTo(String name) {
    return '$name nimmt den Stich';
  }

  @override
  String get blotLastTrick => 'Letzter Stich';

  @override
  String get blotTricks => 'Stiche';

  @override
  String get blotTableColors => 'Tischfarbe';

  @override
  String get blotPaletteTiffany => 'Tiffany';

  @override
  String get blotPaletteFelt => 'Filz';

  @override
  String get blotPaletteNight => 'Nacht';

  @override
  String get blotNewDeal => 'Neues Spiel';

  @override
  String blotBidding(int n) {
    return 'Reizen · Spiel $n';
  }

  @override
  String get blotYourCall => 'Du bist dran';

  @override
  String get blotPartner => 'Partner';

  @override
  String get blotPhraseNice => 'Stark!';

  @override
  String get blotPhraseGo => 'Los!';

  @override
  String get blotPhraseOops => 'Oh nein…';

  @override
  String get blotPhraseThink => 'Denk nach!';

  @override
  String get blotBidLess => 'Weniger';

  @override
  String get blotBidMore => 'Mehr';

  @override
  String get blotSpades => 'Pik';

  @override
  String get blotHearts => 'Herz';

  @override
  String get blotDiamonds => 'Karo';

  @override
  String get blotClubs => 'Kreuz';

  @override
  String get blotSettings => 'Spieleinstellungen';

  @override
  String get blotRecontra => 'Rekontra';

  @override
  String get blotCapotShort => 'KP';

  @override
  String get blotCards => 'Karten';

  @override
  String get blotDeckEnglish => 'Englisch';

  @override
  String get blotDeckFrench => 'Französisch';

  @override
  String get blotDeckSimple => 'Schlicht';

  @override
  String get blotTerz => 'Terz';

  @override
  String get blotFour => 'Vierling';

  @override
  String get blotBlot => 'Belote';

  @override
  String get blotDealMade => 'Ansage erfüllt';

  @override
  String get blotDealFailed => 'Ansage verloren';

  @override
  String get blotScoreBid => 'Ansage';

  @override
  String get blotScorePoints => 'Punkte';

  @override
  String get blotScoreTotal => 'Gesamt';

  @override
  String get blotGameOver => 'Spiel vorbei';

  @override
  String get blotNewGame => 'Neues Spiel';

  @override
  String get blotAllPassed => 'Alle passen';

  @override
  String get blotAnnounce => 'Ansagen:';

  @override
  String get blotPickSeat => 'Tippe auf einen freien Platz';

  @override
  String get blotInProgress => 'Blot läuft';

  @override
  String get blotOpenTable => 'Tisch öffnen';

  @override
  String get blotReady => 'Bereit';

  @override
  String get blotJoin => 'Mitspielen';

  @override
  String get blotRandomHint => 'Die Plätze werden ausgelost';

  @override
  String blotReadyCount(int n) {
    return 'Bereit: $n von 4';
  }

  @override
  String get blotSeatsPick => 'Plätze wählen';

  @override
  String get blotSeatsRandom => 'Zufällige Plätze';

  @override
  String get blotDeclare => 'Ansagen';

  @override
  String get blotNoDeclare => 'Nicht ansagen';

  @override
  String get blotEnded => 'Spiel beendet';

  @override
  String blotYouHave(String combos) {
    return 'Sie haben: $combos';
  }

  @override
  String get removedFromChat =>
      'Der Besitzer hat dich aus diesem Chat entfernt';

  @override
  String removedCaps(int count) {
    return 'ENTFERNT · $count';
  }

  @override
  String get letBack => 'Zurücklassen';

  @override
  String letBackDone(String name) {
    return '$name kann mit dem Code wieder beitreten';
  }

  @override
  String get couldNotLetBack => 'Konnte die Person nicht zurücklassen';

  @override
  String get accountBanned =>
      'Dieses Konto wurde wegen Regelverstößen gesperrt';

  @override
  String get tryAgainInMinute => 'Versuch es in einer Minute noch einmal';

  @override
  String get notifications => 'Benachrichtigungen';

  @override
  String get unmute => 'Ton an';

  @override
  String get muteFor1Hour => 'Für 1 Stunde';

  @override
  String get muteFor8Hours => 'Für 8 Stunden';

  @override
  String get muteFor1Week => 'Für 1 Woche';

  @override
  String get muteForever => 'Immer';

  @override
  String get notificationsOn => 'An';

  @override
  String mutedUntil(String time) {
    return 'Aus bis $time';
  }

  @override
  String get mutedForever => 'Aus';

  @override
  String get mutedChat => 'Stumm';

  @override
  String get couldNotMute => 'Benachrichtigungen konnten nicht geändert werden';

  @override
  String get pinnedChat => 'Angeheftet';

  @override
  String get tooManyPinned => 'Du kannst bis zu 5 Chats anheften';

  @override
  String get couldNotPinChat => 'Chat konnte nicht angeheftet werden';

  @override
  String get attachFile => 'Datei';

  @override
  String get shareTo => 'Senden an…';

  @override
  String sentTo(String title) {
    return 'An $title gesendet';
  }

  @override
  String get couldNotShare => 'Senden fehlgeschlagen';

  @override
  String get select => 'Auswählen';

  @override
  String selectedCount(int count) {
    return 'Ausgewählt: $count';
  }

  @override
  String get deleteForMe => 'Für mich löschen';

  @override
  String get deleteForEveryone => 'Für alle löschen';

  @override
  String deleteMessagesTitle(int count) {
    return 'Nachrichten löschen: $count?';
  }

  @override
  String get deleteForMeBody => 'Sie verschwindet nur bei dir.';

  @override
  String get markAsRead => 'Als gelesen markieren';

  @override
  String get admin => 'Admin';

  @override
  String get makeAdmin => 'Zum Admin machen';

  @override
  String get removeAdmin => 'Adminrechte entziehen';

  @override
  String get removeFromChat => 'Aus dem Chat entfernen';

  @override
  String get couldNotChangeAdmin => 'Admins konnten nicht geändert werden';

  @override
  String get groupDescription => 'Beschreibung';

  @override
  String get addDescription => 'Beschreibung hinzufügen';

  @override
  String get couldNotSaveDescription =>
      'Beschreibung konnte nicht gespeichert werden';

  @override
  String get muteChat => 'Stummschalten';

  @override
  String get aboutYou => 'Über dich';

  @override
  String get aboutHint => 'Ein paar Worte über dich';

  @override
  String get aboutSaved => 'Gespeichert';

  @override
  String get couldNotSaveAbout => 'Konnte nicht gespeichert werden';

  @override
  String get chatSettings => 'Chat-Einstellungen';

  @override
  String get gameInProgress => 'Hier spielen schon zwei andere';

  @override
  String get callAction => 'Anrufen';

  @override
  String get videoAction => 'Video';

  @override
  String get sharedMedia => 'Fotos, Sprachnachrichten & Dateien';

  @override
  String groupsTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ihr seid zusammen in $count Gruppen',
      one: 'Ihr seid zusammen in 1 Gruppe',
    );
    return '$_temp0';
  }

  @override
  String get liveTyping => 'Live-Tippen';

  @override
  String get liveTypingHint =>
      'In Einzelchats siehst du, was dein Gegenüber tippt, und es sieht deinen Text, wenn es das auch eingeschaltet hat. Aus: Keiner sieht den Text des anderen, nur „schreibt…“.';

  @override
  String get liveTypingNotice =>
      'Live-Tippen ist an: In Einzelchats sieht dein Gegenüber deinen Text beim Tippen, wenn es das auch an hat. Ausschalten kannst du es im Profil.';

  @override
  String get shareMyCode => 'Meinen Code teilen';

  @override
  String get tipPullNotch => 'Nach unten ziehen: Spiele, YouTube und mehr';

  @override
  String get tipSwipeReply =>
      'Wische eine Nachricht nach rechts, um darauf zu antworten';

  @override
  String get tipDoubleTapLike =>
      'Tippe zweimal auf eine Nachricht, um sie zu liken';

  @override
  String get tipHoldMenu =>
      'Halte eine Nachricht gedrückt, um sie zu kopieren, weiterzuleiten, anzuheften oder zu löschen';

  @override
  String tipOf(int index, int count) {
    return 'Tipp $index von $count';
  }

  @override
  String get gotIt => 'Verstanden';

  @override
  String get profileSectionYou => 'Du';

  @override
  String get privacy => 'Privatsphäre';

  @override
  String get chatIsCodeTitle => 'Ein Chat ist ein 6-stelliger Code';

  @override
  String get chatIsCodeBody =>
      'Code von einem Freund bekommen? Gib ihn ein, um beizutreten. Gib anderen deinen Code, damit sie dir schreiben können.';

  @override
  String get enterChatCode => 'Mit Code beitreten';

  @override
  String get joinGroupHint => 'Die Mitglieder sehen deinen Namen und dein Foto';

  @override
  String get codeFieldLabel => 'Chat- oder Profilcode';

  @override
  String get codeFieldHint => 'Code';

  @override
  String get codeKindsHint =>
      '6 Zeichen: eine Gruppe, 8: das Profil einer Person';

  @override
  String get alreadyMember => 'Du bist schon in diesem Chat';

  @override
  String get groupLabel => 'Gruppe';

  @override
  String get whoCanJoin => 'Wer beitreten kann';

  @override
  String get privateGroup => 'Private Gruppe';

  @override
  String get privateGroupHint =>
      'Nur wen du oder ein Admin annehmen, kann beitreten und die Nachrichten lesen';

  @override
  String get openGroupHint =>
      'Jeder mit dem Code kann die Nachrichten lesen und beitreten';

  @override
  String get privateGroupGuestHint =>
      'Diese Gruppe ist privat. Bitte um Beitritt, um die Nachrichten zu sehen';

  @override
  String get askToJoinHint => 'Der Besitzer oder ein Admin sieht deine Anfrage';

  @override
  String get joinRequestSentHint =>
      'Anfrage gesendet. Du wirst benachrichtigt, sobald du drin bist';

  @override
  String get joinRequestDeclinedHint =>
      'Deine Anfrage wurde abgelehnt. Du kannst in einem Tag erneut fragen';

  @override
  String get cancelJoinRequest => 'Anfrage gesendet · Zurückziehen';

  @override
  String get requestToJoin => 'Beitritt anfragen';

  @override
  String get joinRequests => 'Beitrittsanfragen';

  @override
  String get noJoinRequests => 'Keine Anfragen';

  @override
  String joinRequestsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warten',
      one: '$count wartet',
    );
    return '$_temp0';
  }

  @override
  String joinRequestAccepted(String name) {
    return '$name ist jetzt in der Gruppe';
  }

  @override
  String get pinChat => 'Oben anheften';

  @override
  String get unpinChat => 'Lösen';

  @override
  String get hideChat => 'Chat verbergen';

  @override
  String get unhideChat => 'In der Liste zeigen';

  @override
  String get hideChatTitle => 'Chat verbergen';

  @override
  String get hideChatExplain =>
      'Denk dir ein Passwort oder ein geheimes Wort aus. Der Chat verschwindet aus deiner Liste, den Ordnern und den Mitteilungen; um ihn zu finden, gib das Wort in der Chatsuche ein. Die anderen erfahren nichts davon.';

  @override
  String get secretWordHint => 'Geheimes Wort';

  @override
  String get chatHidden =>
      'Chat verborgen. Gib dein Wort in der Suche ein, um ihn zu finden';

  @override
  String get chatUnhidden => 'Der Chat ist wieder in deiner Liste';

  @override
  String get couldNotHideChat => 'Chat konnte nicht geändert werden';

  @override
  String get hiddenChat => 'Verborgen';

  @override
  String get hiddenChatHint =>
      'Nur sichtbar, wenn das geheime Wort in der Chatsuche eingegeben wird';

  @override
  String get searchYoutube => 'YouTube durchsuchen';

  @override
  String get searchYoutubeHint =>
      'Suchbegriff eingeben und auf der Tastatur „Suchen“ drücken';

  @override
  String get continueOnYoutube => 'Weiter auf YouTube';

  @override
  String get openYoutube => 'YouTube öffnen';

  @override
  String get videoOnlyOnYoutube => 'Dieses Video läuft nur auf YouTube';

  @override
  String get liveNow => 'LIVE';

  @override
  String get youtubeSite => 'YouTube';
}
