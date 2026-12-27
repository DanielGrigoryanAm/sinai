import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_hy.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_uk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('hy'),
    Locale('it'),
    Locale('ru'),
    Locale('uk')
  ];

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @paste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get paste;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @noConnection.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get noConnection;

  /// No description provided for @someone.
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get someone;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'online'**
  String get online;

  /// No description provided for @noName.
  ///
  /// In en, this message translates to:
  /// **'No name'**
  String get noName;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photo;

  /// No description provided for @voiceMessage.
  ///
  /// In en, this message translates to:
  /// **'Voice message'**
  String get voiceMessage;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @videoCall.
  ///
  /// In en, this message translates to:
  /// **'Video call'**
  String get videoCall;

  /// No description provided for @sending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get sending;

  /// No description provided for @chatCodeCaps.
  ///
  /// In en, this message translates to:
  /// **'CHAT CODE'**
  String get chatCodeCaps;

  /// No description provided for @chatColors.
  ///
  /// In en, this message translates to:
  /// **'Chat colors'**
  String get chatColors;

  /// No description provided for @chatWallpaper.
  ///
  /// In en, this message translates to:
  /// **'Background pattern'**
  String get chatWallpaper;

  /// No description provided for @chatWallpaperHint.
  ///
  /// In en, this message translates to:
  /// **'A pattern over the chat background. Pick a ready one or make your own from emoji: type a few emoji and tap Generate.'**
  String get chatWallpaperHint;

  /// No description provided for @wallpaperEmojiHint.
  ///
  /// In en, this message translates to:
  /// **'Type emoji, e.g. 🐱🌙⭐'**
  String get wallpaperEmojiHint;

  /// No description provided for @wallpaperGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get wallpaperGenerate;

  /// No description provided for @wallpaperNeedEmoji.
  ///
  /// In en, this message translates to:
  /// **'Add at least one emoji'**
  String get wallpaperNeedEmoji;

  /// No description provided for @appColors.
  ///
  /// In en, this message translates to:
  /// **'App colors'**
  String get appColors;

  /// No description provided for @glassDesign.
  ///
  /// In en, this message translates to:
  /// **'Glass design'**
  String get glassDesign;

  /// No description provided for @glassDesignHint.
  ///
  /// In en, this message translates to:
  /// **'Off: plain white panels without blur. Try it if the app is slow on your phone.'**
  String get glassDesignHint;

  /// No description provided for @colorSets.
  ///
  /// In en, this message translates to:
  /// **'Color sets'**
  String get colorSets;

  /// No description provided for @colorSetsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a circle to change the accent, background and cards at once. The last one is your own colors.'**
  String get colorSetsHint;

  /// No description provided for @colorSetsCustomHint.
  ///
  /// In en, this message translates to:
  /// **'Your own colors: pick each one below, or tap a set.'**
  String get colorSetsCustomHint;

  /// No description provided for @noMessagesYet.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get noMessagesYet;

  /// No description provided for @newChat.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get newChat;

  /// No description provided for @newGroup.
  ///
  /// In en, this message translates to:
  /// **'New group'**
  String get newGroup;

  /// No description provided for @chatName.
  ///
  /// In en, this message translates to:
  /// **'Chat name'**
  String get chatName;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @couldNotChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Could not change the photo'**
  String get couldNotChangePhoto;

  /// No description provided for @yourTurn.
  ///
  /// In en, this message translates to:
  /// **'Your turn'**
  String get yourTurn;

  /// No description provided for @theirTurn.
  ///
  /// In en, this message translates to:
  /// **'Their turn'**
  String get theirTurn;

  /// No description provided for @waitingForPlayer.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a player'**
  String get waitingForPlayer;

  /// No description provided for @watching.
  ///
  /// In en, this message translates to:
  /// **'Watching'**
  String get watching;

  /// No description provided for @draw.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get draw;

  /// No description provided for @youWon.
  ///
  /// In en, this message translates to:
  /// **'You won! 🎉'**
  String get youWon;

  /// No description provided for @youLost.
  ///
  /// In en, this message translates to:
  /// **'You lost'**
  String get youLost;

  /// No description provided for @ticTacToe.
  ///
  /// In en, this message translates to:
  /// **'Tic-tac-toe'**
  String get ticTacToe;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @callEnded.
  ///
  /// In en, this message translates to:
  /// **'Call ended'**
  String get callEnded;

  /// No description provided for @couldNotConnect.
  ///
  /// In en, this message translates to:
  /// **'Could not connect'**
  String get couldNotConnect;

  /// No description provided for @connectionLost.
  ///
  /// In en, this message translates to:
  /// **'Connection lost'**
  String get connectionLost;

  /// No description provided for @declined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get declined;

  /// No description provided for @canceled.
  ///
  /// In en, this message translates to:
  /// **'Canceled'**
  String get canceled;

  /// No description provided for @alreadyInCall.
  ///
  /// In en, this message translates to:
  /// **'You are already in a call'**
  String get alreadyInCall;

  /// No description provided for @typingName.
  ///
  /// In en, this message translates to:
  /// **'{name} is typing…'**
  String typingName(String name);

  /// No description provided for @allowPhotosToSave.
  ///
  /// In en, this message translates to:
  /// **'Allow access to photos to save pictures'**
  String get allowPhotosToSave;

  /// No description provided for @couldNotSavePhoto.
  ///
  /// In en, this message translates to:
  /// **'Could not save the photo'**
  String get couldNotSavePhoto;

  /// No description provided for @chatNotFoundGeneric.
  ///
  /// In en, this message translates to:
  /// **'Chat not found'**
  String get chatNotFoundGeneric;

  /// No description provided for @waitStillSending.
  ///
  /// In en, this message translates to:
  /// **'Wait a moment, it is still sending'**
  String get waitStillSending;

  /// No description provided for @googleNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in is not set up for this app yet'**
  String get googleNotSetUp;

  /// No description provided for @switchAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch account?'**
  String get switchAccountTitle;

  /// No description provided for @switchAccountMessage.
  ///
  /// In en, this message translates to:
  /// **'This {what} already belongs to another SKap account. Signing in to it replaces your current account on this phone, and its chats will no longer be available here.'**
  String switchAccountMessage(String what);

  /// No description provided for @couldNotSignIn.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in. Check the internet'**
  String get couldNotSignIn;

  /// No description provided for @newVersionAvailable.
  ///
  /// In en, this message translates to:
  /// **'A new version is available'**
  String get newVersionAvailable;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @updateRequired.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get updateRequired;

  /// No description provided for @versionNoLongerWorks.
  ///
  /// In en, this message translates to:
  /// **'This version of SKap no longer works. Update the app to keep chatting.'**
  String get versionNoLongerWorks;

  /// No description provided for @previewHi.
  ///
  /// In en, this message translates to:
  /// **'Hi! How are you?'**
  String get previewHi;

  /// No description provided for @previewGreat.
  ///
  /// In en, this message translates to:
  /// **'Great, thanks! 😊'**
  String get previewGreat;

  /// No description provided for @googleDidNotConfirm.
  ///
  /// In en, this message translates to:
  /// **'Google did not confirm the account'**
  String get googleDidNotConfirm;

  /// No description provided for @couldNotSendCode.
  ///
  /// In en, this message translates to:
  /// **'Could not send code'**
  String get couldNotSendCode;

  /// No description provided for @notSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Not signed in'**
  String get notSignedIn;

  /// No description provided for @errInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'This phone number is not valid'**
  String get errInvalidPhone;

  /// No description provided for @errWrongCode.
  ///
  /// In en, this message translates to:
  /// **'Wrong code'**
  String get errWrongCode;

  /// No description provided for @errCodeExpired.
  ///
  /// In en, this message translates to:
  /// **'The code has expired. Send a new one'**
  String get errCodeExpired;

  /// No description provided for @errTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again later'**
  String get errTooManyAttempts;

  /// No description provided for @errSmsLimit.
  ///
  /// In en, this message translates to:
  /// **'SMS limit reached. Try again later'**
  String get errSmsLimit;

  /// No description provided for @errNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get errNoInternet;

  /// No description provided for @errSignInNotEnabled.
  ///
  /// In en, this message translates to:
  /// **'This way of signing in is not enabled for this app yet'**
  String get errSignInNotEnabled;

  /// No description provided for @errAccountDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account is turned off'**
  String get errAccountDisabled;

  /// No description provided for @errAlreadyLinked.
  ///
  /// In en, this message translates to:
  /// **'Already added to your account'**
  String get errAlreadyLinked;

  /// No description provided for @errSomethingWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errSomethingWrong;

  /// No description provided for @forwardingTo.
  ///
  /// In en, this message translates to:
  /// **'Forwarding to {title}…'**
  String forwardingTo(String title);

  /// No description provided for @forwardedTo.
  ///
  /// In en, this message translates to:
  /// **'Forwarded to {title}'**
  String forwardedTo(String title);

  /// No description provided for @couldNotForward.
  ///
  /// In en, this message translates to:
  /// **'Could not forward'**
  String get couldNotForward;

  /// No description provided for @forwardTo.
  ///
  /// In en, this message translates to:
  /// **'Forward to'**
  String get forwardTo;

  /// No description provided for @checkmateWon.
  ///
  /// In en, this message translates to:
  /// **'Checkmate — you won! 🎉'**
  String get checkmateWon;

  /// No description provided for @checkmateLost.
  ///
  /// In en, this message translates to:
  /// **'Checkmate — you lost'**
  String get checkmateLost;

  /// No description provided for @checkYourTurn.
  ///
  /// In en, this message translates to:
  /// **'Check! Your turn'**
  String get checkYourTurn;

  /// No description provided for @promoteTo.
  ///
  /// In en, this message translates to:
  /// **'Promote to'**
  String get promoteTo;

  /// No description provided for @keepTaking.
  ///
  /// In en, this message translates to:
  /// **'Keep taking'**
  String get keepTaking;

  /// No description provided for @releaseToStart.
  ///
  /// In en, this message translates to:
  /// **'Release to start'**
  String get releaseToStart;

  /// No description provided for @pullToStartGame.
  ///
  /// In en, this message translates to:
  /// **'Pull to start a game'**
  String get pullToStartGame;

  /// No description provided for @originalDeleted.
  ///
  /// In en, this message translates to:
  /// **'The original message was deleted'**
  String get originalDeleted;

  /// No description provided for @couldNotLoadOriginal.
  ///
  /// In en, this message translates to:
  /// **'Could not load the original message'**
  String get couldNotLoadOriginal;

  /// No description provided for @couldNotFindOriginal.
  ///
  /// In en, this message translates to:
  /// **'Could not find the original message'**
  String get couldNotFindOriginal;

  /// No description provided for @deleteMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete message?'**
  String get deleteMessageTitle;

  /// No description provided for @deleteMessageBody.
  ///
  /// In en, this message translates to:
  /// **'It will be deleted for everyone in this chat.'**
  String get deleteMessageBody;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @latestMessages.
  ///
  /// In en, this message translates to:
  /// **'Latest messages'**
  String get latestMessages;

  /// No description provided for @typing.
  ///
  /// In en, this message translates to:
  /// **'typing…'**
  String get typing;

  /// No description provided for @peopleTyping.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} person is typing…} other{{count} people are typing…}}'**
  String peopleTyping(int count);

  /// No description provided for @onlyYou.
  ///
  /// In en, this message translates to:
  /// **'only you'**
  String get onlyYou;

  /// No description provided for @membersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} member} other{{count} members}}'**
  String membersCount(int count);

  /// No description provided for @membersOnline.
  ///
  /// In en, this message translates to:
  /// **'{members}, {online} online'**
  String membersOnline(String members, int online);

  /// No description provided for @lastSeenJustNow.
  ///
  /// In en, this message translates to:
  /// **'last seen just now'**
  String get lastSeenJustNow;

  /// No description provided for @lastSeenMinutes.
  ///
  /// In en, this message translates to:
  /// **'last seen {minutes} min ago'**
  String lastSeenMinutes(int minutes);

  /// No description provided for @lastSeenToday.
  ///
  /// In en, this message translates to:
  /// **'last seen today at {time}'**
  String lastSeenToday(String time);

  /// No description provided for @lastSeenYesterday.
  ///
  /// In en, this message translates to:
  /// **'last seen yesterday at {time}'**
  String lastSeenYesterday(String time);

  /// No description provided for @lastSeenOn.
  ///
  /// In en, this message translates to:
  /// **'last seen on {date}'**
  String lastSeenOn(String date);

  /// No description provided for @copyYoutubeFirst.
  ///
  /// In en, this message translates to:
  /// **'Copy a YouTube link first'**
  String get copyYoutubeFirst;

  /// No description provided for @couldNotStartVideo.
  ///
  /// In en, this message translates to:
  /// **'Could not start the video'**
  String get couldNotStartVideo;

  /// No description provided for @exitFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Exit full screen'**
  String get exitFullScreen;

  /// No description provided for @stopWatching.
  ///
  /// In en, this message translates to:
  /// **'Stop watching'**
  String get stopWatching;

  /// No description provided for @tapToJoin.
  ///
  /// In en, this message translates to:
  /// **'Tap to join'**
  String get tapToJoin;

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart;

  /// No description provided for @openingFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Opening full screen…'**
  String get openingFullScreen;

  /// No description provided for @pullForFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Pull down for full screen'**
  String get pullForFullScreen;

  /// No description provided for @back10Seconds.
  ///
  /// In en, this message translates to:
  /// **'Back 10 seconds'**
  String get back10Seconds;

  /// No description provided for @forward10Seconds.
  ///
  /// In en, this message translates to:
  /// **'Forward 10 seconds'**
  String get forward10Seconds;

  /// No description provided for @playbackSpeed.
  ///
  /// In en, this message translates to:
  /// **'Playback speed'**
  String get playbackSpeed;

  /// No description provided for @subtitles.
  ///
  /// In en, this message translates to:
  /// **'Subtitles'**
  String get subtitles;

  /// No description provided for @noSubtitles.
  ///
  /// In en, this message translates to:
  /// **'This video has no subtitles'**
  String get noSubtitles;

  /// No description provided for @reply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get reply;

  /// No description provided for @forward.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get forward;

  /// No description provided for @moreReactions.
  ///
  /// In en, this message translates to:
  /// **'More reactions'**
  String get moreReactions;

  /// No description provided for @games.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get games;

  /// No description provided for @chess.
  ///
  /// In en, this message translates to:
  /// **'Chess'**
  String get chess;

  /// No description provided for @checkers.
  ///
  /// In en, this message translates to:
  /// **'Checkers'**
  String get checkers;

  /// No description provided for @seen.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get seen;

  /// No description provided for @sent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sent;

  /// No description provided for @forwardedFrom.
  ///
  /// In en, this message translates to:
  /// **'Forwarded from {name}'**
  String forwardedFrom(String name);

  /// No description provided for @callOutgoing.
  ///
  /// In en, this message translates to:
  /// **'Outgoing call'**
  String get callOutgoing;

  /// No description provided for @callIncoming.
  ///
  /// In en, this message translates to:
  /// **'Incoming call'**
  String get callIncoming;

  /// No description provided for @callDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined call'**
  String get callDeclined;

  /// No description provided for @callCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled call'**
  String get callCancelled;

  /// No description provided for @callMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed call'**
  String get callMissed;

  /// No description provided for @videoOutgoing.
  ///
  /// In en, this message translates to:
  /// **'Outgoing video call'**
  String get videoOutgoing;

  /// No description provided for @videoIncoming.
  ///
  /// In en, this message translates to:
  /// **'Incoming video call'**
  String get videoIncoming;

  /// No description provided for @videoDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined video call'**
  String get videoDeclined;

  /// No description provided for @videoCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled video call'**
  String get videoCancelled;

  /// No description provided for @videoMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed video call'**
  String get videoMissed;

  /// No description provided for @couldNotPlayVoice.
  ///
  /// In en, this message translates to:
  /// **'Could not play the voice message'**
  String get couldNotPlayVoice;

  /// No description provided for @watchTogether.
  ///
  /// In en, this message translates to:
  /// **'Watch together'**
  String get watchTogether;

  /// No description provided for @pickSlotThenEmoji.
  ///
  /// In en, this message translates to:
  /// **'Pick a slot, then an emoji'**
  String get pickSlotThenEmoji;

  /// No description provided for @quickReactions.
  ///
  /// In en, this message translates to:
  /// **'Quick reactions'**
  String get quickReactions;

  /// No description provided for @savedToGallery.
  ///
  /// In en, this message translates to:
  /// **'Saved to gallery'**
  String get savedToGallery;

  /// No description provided for @notEnoughSpace.
  ///
  /// In en, this message translates to:
  /// **'Not enough storage space'**
  String get notEnoughSpace;

  /// No description provided for @saveToGallery.
  ///
  /// In en, this message translates to:
  /// **'Save to gallery'**
  String get saveToGallery;

  /// No description provided for @removeMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String removeMemberTitle(String name);

  /// No description provided for @removeMemberBody.
  ///
  /// In en, this message translates to:
  /// **'They will lose access to this chat and can\'t join again with its code until you let them back in.'**
  String get removeMemberBody;

  /// No description provided for @couldNotRemoveMember.
  ///
  /// In en, this message translates to:
  /// **'Could not remove the member'**
  String get couldNotRemoveMember;

  /// No description provided for @couldNotRenameChat.
  ///
  /// In en, this message translates to:
  /// **'Could not rename the chat'**
  String get couldNotRenameChat;

  /// No description provided for @changeChatPhoto.
  ///
  /// In en, this message translates to:
  /// **'Change chat photo'**
  String get changeChatPhoto;

  /// No description provided for @renameChat.
  ///
  /// In en, this message translates to:
  /// **'Rename chat'**
  String get renameChat;

  /// No description provided for @copyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get copyCode;

  /// No description provided for @photosAndVoice.
  ///
  /// In en, this message translates to:
  /// **'Photos & voice messages'**
  String get photosAndVoice;

  /// No description provided for @membersCaps.
  ///
  /// In en, this message translates to:
  /// **'MEMBERS · {count}'**
  String membersCaps(int count);

  /// No description provided for @deleteChat.
  ///
  /// In en, this message translates to:
  /// **'Delete chat'**
  String get deleteChat;

  /// No description provided for @leaveChat.
  ///
  /// In en, this message translates to:
  /// **'Leave chat'**
  String get leaveChat;

  /// No description provided for @member.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get member;

  /// No description provided for @nameYou.
  ///
  /// In en, this message translates to:
  /// **'{name} (you)'**
  String nameYou(String name);

  /// No description provided for @removeName.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removeName(String name);

  /// No description provided for @sharePersonText.
  ///
  /// In en, this message translates to:
  /// **'Message me in SKap: {link}'**
  String sharePersonText(String link);

  /// No description provided for @shareChatText.
  ///
  /// In en, this message translates to:
  /// **'Join my chat \"{name}\" in SKap: {link}'**
  String shareChatText(String name, String link);

  /// No description provided for @chatReady.
  ///
  /// In en, this message translates to:
  /// **'Your chat is ready'**
  String get chatReady;

  /// No description provided for @shareCodeToInvite.
  ///
  /// In en, this message translates to:
  /// **'Share this code to invite others'**
  String get shareCodeToInvite;

  /// No description provided for @enterChat.
  ///
  /// In en, this message translates to:
  /// **'Enter Chat'**
  String get enterChat;

  /// No description provided for @searchMessages.
  ///
  /// In en, this message translates to:
  /// **'Search messages'**
  String get searchMessages;

  /// No description provided for @couldNotSearch.
  ///
  /// In en, this message translates to:
  /// **'Could not search'**
  String get couldNotSearch;

  /// No description provided for @checkInternetTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Check the internet and try again'**
  String get checkInternetTryAgain;

  /// No description provided for @searchThisChat.
  ///
  /// In en, this message translates to:
  /// **'Search this chat'**
  String get searchThisChat;

  /// No description provided for @findByWord.
  ///
  /// In en, this message translates to:
  /// **'Find any message by a word in it'**
  String get findByWord;

  /// No description provided for @nothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get nothingFound;

  /// No description provided for @tryAnotherWord.
  ///
  /// In en, this message translates to:
  /// **'Try another word'**
  String get tryAnotherWord;

  /// No description provided for @userNotAuthenticated.
  ///
  /// In en, this message translates to:
  /// **'User not authenticated'**
  String get userNotAuthenticated;

  /// No description provided for @failedSaveName.
  ///
  /// In en, this message translates to:
  /// **'Failed to save user name'**
  String get failedSaveName;

  /// No description provided for @failedCreateChat.
  ///
  /// In en, this message translates to:
  /// **'Failed to create chat'**
  String get failedCreateChat;

  /// No description provided for @failedSendPhoto.
  ///
  /// In en, this message translates to:
  /// **'Failed to send the photo'**
  String get failedSendPhoto;

  /// No description provided for @failedSendVoice.
  ///
  /// In en, this message translates to:
  /// **'Failed to send the voice message'**
  String get failedSendVoice;

  /// No description provided for @media.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get media;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @voice.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get voice;

  /// No description provided for @noPhotosYet.
  ///
  /// In en, this message translates to:
  /// **'No photos yet'**
  String get noPhotosYet;

  /// No description provided for @noVoiceYet.
  ///
  /// In en, this message translates to:
  /// **'No voice messages yet'**
  String get noVoiceYet;

  /// No description provided for @couldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load'**
  String get couldNotLoad;

  /// No description provided for @ringing.
  ///
  /// In en, this message translates to:
  /// **'Ringing…'**
  String get ringing;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get connecting;

  /// No description provided for @reconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get reconnecting;

  /// No description provided for @mute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get mute;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @flip.
  ///
  /// In en, this message translates to:
  /// **'Flip'**
  String get flip;

  /// No description provided for @speaker.
  ///
  /// In en, this message translates to:
  /// **'Speaker'**
  String get speaker;

  /// No description provided for @end.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get end;

  /// No description provided for @allowMicForVoice.
  ///
  /// In en, this message translates to:
  /// **'Allow microphone access to record voice messages'**
  String get allowMicForVoice;

  /// No description provided for @couldNotStartRecording.
  ///
  /// In en, this message translates to:
  /// **'Could not start recording'**
  String get couldNotStartRecording;

  /// No description provided for @couldNotSaveRecording.
  ///
  /// In en, this message translates to:
  /// **'Could not save the recording'**
  String get couldNotSaveRecording;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @upTo10Photos.
  ///
  /// In en, this message translates to:
  /// **'Up to 10 photos at a time'**
  String get upTo10Photos;

  /// No description provided for @couldNotOpenPhoto.
  ///
  /// In en, this message translates to:
  /// **'Could not open the photo'**
  String get couldNotOpenPhoto;

  /// No description provided for @replyTo.
  ///
  /// In en, this message translates to:
  /// **'Reply to {name}'**
  String replyTo(String name);

  /// No description provided for @editMessage.
  ///
  /// In en, this message translates to:
  /// **'Edit message'**
  String get editMessage;

  /// No description provided for @addCaption.
  ///
  /// In en, this message translates to:
  /// **'Add a caption...'**
  String get addCaption;

  /// No description provided for @messageHint.
  ///
  /// In en, this message translates to:
  /// **'Message...'**
  String get messageHint;

  /// No description provided for @attachPhoto.
  ///
  /// In en, this message translates to:
  /// **'Attach photo'**
  String get attachPhoto;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @recordVoice.
  ///
  /// In en, this message translates to:
  /// **'Record voice message'**
  String get recordVoice;

  /// No description provided for @cancelRecording.
  ///
  /// In en, this message translates to:
  /// **'Cancel recording'**
  String get cancelRecording;

  /// No description provided for @recording.
  ///
  /// In en, this message translates to:
  /// **'Recording…'**
  String get recording;

  /// No description provided for @sendVoice.
  ///
  /// In en, this message translates to:
  /// **'Send voice message'**
  String get sendVoice;

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @tapAgainToExit.
  ///
  /// In en, this message translates to:
  /// **'Tap again to exit the app.'**
  String get tapAgainToExit;

  /// No description provided for @messages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messages;

  /// No description provided for @searchChats.
  ///
  /// In en, this message translates to:
  /// **'Search chats...'**
  String get searchChats;

  /// No description provided for @noChatsYet.
  ///
  /// In en, this message translates to:
  /// **'No chats yet'**
  String get noChatsYet;

  /// No description provided for @noChatsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + to start a new chat or message'**
  String get noChatsHint;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @noChatsFound.
  ///
  /// In en, this message translates to:
  /// **'No chats found'**
  String get noChatsFound;

  /// No description provided for @tryDifferentName.
  ///
  /// In en, this message translates to:
  /// **'Try a different name or code'**
  String get tryDifferentName;

  /// No description provided for @draftLabel.
  ///
  /// In en, this message translates to:
  /// **'Draft: '**
  String get draftLabel;

  /// No description provided for @unreadMessages.
  ///
  /// In en, this message translates to:
  /// **'Unread messages'**
  String get unreadMessages;

  /// No description provided for @unreadCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} unread message} other{{count} unread messages}}'**
  String unreadCount(int count);

  /// No description provided for @theyInAnotherCall.
  ///
  /// In en, this message translates to:
  /// **'They are in another call'**
  String get theyInAnotherCall;

  /// No description provided for @callsOnlyForTwo.
  ///
  /// In en, this message translates to:
  /// **'Calls are only for chats of two'**
  String get callsOnlyForTwo;

  /// No description provided for @couldNotCall.
  ///
  /// In en, this message translates to:
  /// **'Could not call'**
  String get couldNotCall;

  /// No description provided for @couldNotCallMic.
  ///
  /// In en, this message translates to:
  /// **'Could not call: allow the microphone'**
  String get couldNotCallMic;

  /// No description provided for @answeredElsewhere.
  ///
  /// In en, this message translates to:
  /// **'Answered elsewhere'**
  String get answeredElsewhere;

  /// No description provided for @allowCameraForVideo.
  ///
  /// In en, this message translates to:
  /// **'Allow the camera to show your video'**
  String get allowCameraForVideo;

  /// No description provided for @noAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer'**
  String get noAnswer;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @addPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Add phone number'**
  String get addPhoneNumber;

  /// No description provided for @numberWord.
  ///
  /// In en, this message translates to:
  /// **'number'**
  String get numberWord;

  /// No description provided for @numberSavedEnterName.
  ///
  /// In en, this message translates to:
  /// **'Number saved. Now enter your name'**
  String get numberSavedEnterName;

  /// No description provided for @phoneAdded.
  ///
  /// In en, this message translates to:
  /// **'Phone number added'**
  String get phoneAdded;

  /// No description provided for @restoreAccount.
  ///
  /// In en, this message translates to:
  /// **'Restore account'**
  String get restoreAccount;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @enterCodeSentTo.
  ///
  /// In en, this message translates to:
  /// **'Enter the code we sent to {phone}'**
  String enterCodeSentTo(String phone);

  /// No description provided for @restorePhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the number you added to your account. Your name and chats will come back.'**
  String get restorePhoneHint;

  /// No description provided for @addPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Add your number to keep your name and chats if you reinstall the app or change phone.'**
  String get addPhoneHint;

  /// No description provided for @onlyYouSeeNumber.
  ///
  /// In en, this message translates to:
  /// **'Only you can see your number.'**
  String get onlyYouSeeNumber;

  /// No description provided for @invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Invalid phone number'**
  String get invalidPhone;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @changeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get changeNumber;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds} s'**
  String resendIn(int seconds);

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to SKap'**
  String get welcome;

  /// No description provided for @onboardingText.
  ///
  /// In en, this message translates to:
  /// **'Sign in to start. Your name and chats stay with your account, on any phone.'**
  String get onboardingText;

  /// Big text on the first screen, under the app icon drawn as a drop of water
  ///
  /// In en, this message translates to:
  /// **'Chats you join\nwith a six-letter code'**
  String get onboardingHeadline;

  /// Under the drop: drag it upward to continue
  ///
  /// In en, this message translates to:
  /// **'Pull the drop up'**
  String get onboardingPullHint;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// No description provided for @addGoogleAccount.
  ///
  /// In en, this message translates to:
  /// **'Add a Google account'**
  String get addGoogleAccount;

  /// No description provided for @googleInUseMessage.
  ///
  /// In en, this message translates to:
  /// **'This Google account already belongs to another SKap account. Signing in to it replaces your current account on this phone, and its chats will no longer be available here.'**
  String get googleInUseMessage;

  /// No description provided for @errUseGoogle.
  ///
  /// In en, this message translates to:
  /// **'This email already has an SKap account. Sign in with Google'**
  String get errUseGoogle;

  /// No description provided for @couldNotOpenChat.
  ///
  /// In en, this message translates to:
  /// **'Could not open the chat'**
  String get couldNotOpenChat;

  /// No description provided for @noOneHasCode.
  ///
  /// In en, this message translates to:
  /// **'No one has this code. Check it and try again.'**
  String get noOneHasCode;

  /// No description provided for @message.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get message;

  /// No description provided for @chooseNewPhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose a new photo'**
  String get chooseNewPhoto;

  /// No description provided for @couldNotRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Could not remove the photo'**
  String get couldNotRemovePhoto;

  /// No description provided for @signOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutTitle;

  /// No description provided for @signOutBody.
  ///
  /// In en, this message translates to:
  /// **'Your chats stay with your account. Sign in the same way to get them back, or with another account.'**
  String get signOutBody;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Your profile, the chats you created and every message, photo and voice message you sent will be deleted for everyone. This can\'t be undone.'**
  String get deleteAccountBody;

  /// No description provided for @couldNotDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the account. Check the connection and try again.'**
  String get couldNotDeleteAccount;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s wrong?'**
  String get reportTitle;

  /// No description provided for @reportNote.
  ///
  /// In en, this message translates to:
  /// **'Only we see your report: the person isn\'t told. We review reports within 24 hours.'**
  String get reportNote;

  /// No description provided for @reasonSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam or scam'**
  String get reasonSpam;

  /// No description provided for @reasonHarassment.
  ///
  /// In en, this message translates to:
  /// **'Harassment or bullying'**
  String get reasonHarassment;

  /// No description provided for @reasonHate.
  ///
  /// In en, this message translates to:
  /// **'Hate speech'**
  String get reasonHate;

  /// No description provided for @reasonSexual.
  ///
  /// In en, this message translates to:
  /// **'Sexual content'**
  String get reasonSexual;

  /// No description provided for @reasonViolence.
  ///
  /// In en, this message translates to:
  /// **'Violence or threats'**
  String get reasonViolence;

  /// No description provided for @reasonSelfHarm.
  ///
  /// In en, this message translates to:
  /// **'Self-harm'**
  String get reasonSelfHarm;

  /// No description provided for @reasonIllegal.
  ///
  /// In en, this message translates to:
  /// **'Something illegal'**
  String get reasonIllegal;

  /// No description provided for @reasonOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get reasonOther;

  /// No description provided for @alsoBlock.
  ///
  /// In en, this message translates to:
  /// **'Also block {name}'**
  String alsoBlock(String name);

  /// No description provided for @reportSent.
  ///
  /// In en, this message translates to:
  /// **'Thanks. We\'ll review it within 24 hours.'**
  String get reportSent;

  /// No description provided for @couldNotReport.
  ///
  /// In en, this message translates to:
  /// **'Could not send the report. Try again.'**
  String get couldNotReport;

  /// No description provided for @block.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get block;

  /// No description provided for @unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblock;

  /// No description provided for @blockTitle.
  ///
  /// In en, this message translates to:
  /// **'Block {name}?'**
  String blockTitle(String name);

  /// No description provided for @blockBody.
  ///
  /// In en, this message translates to:
  /// **'You won\'t see their messages or get their calls. They won\'t be told.'**
  String get blockBody;

  /// No description provided for @blockedToast.
  ///
  /// In en, this message translates to:
  /// **'{name} is blocked'**
  String blockedToast(String name);

  /// No description provided for @unblockedToast.
  ///
  /// In en, this message translates to:
  /// **'{name} is unblocked'**
  String unblockedToast(String name);

  /// No description provided for @couldNotBlock.
  ///
  /// In en, this message translates to:
  /// **'Could not block. Try again.'**
  String get couldNotBlock;

  /// No description provided for @couldNotUnblock.
  ///
  /// In en, this message translates to:
  /// **'Could not unblock. Try again.'**
  String get couldNotUnblock;

  /// No description provided for @blockedPeople.
  ///
  /// In en, this message translates to:
  /// **'Blocked people'**
  String get blockedPeople;

  /// No description provided for @noBlockedPeople.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t blocked anyone'**
  String get noBlockedPeople;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get termsOfUse;

  /// No description provided for @termsLink.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get termsLink;

  /// No description provided for @privacyLink.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyLink;

  /// No description provided for @agreeToTerms.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you agree to the {terms} and the {privacy}.'**
  String agreeToTerms(String terms, String privacy);

  /// No description provided for @nameSaved.
  ///
  /// In en, this message translates to:
  /// **'Name saved'**
  String get nameSaved;

  /// No description provided for @noNameYet.
  ///
  /// In en, this message translates to:
  /// **'No name yet'**
  String get noNameYet;

  /// No description provided for @yourCode.
  ///
  /// In en, this message translates to:
  /// **'Your code'**
  String get yourCode;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @enterYourName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get enterYourName;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @ringtone.
  ///
  /// In en, this message translates to:
  /// **'Call ringtone'**
  String get ringtone;

  /// No description provided for @ringtoneSystem.
  ///
  /// In en, this message translates to:
  /// **'Phone\'s ringtone'**
  String get ringtoneSystem;

  /// No description provided for @ringtoneFromPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone\'s ringtones'**
  String get ringtoneFromPhone;

  /// No description provided for @ringtoneFromFile.
  ///
  /// In en, this message translates to:
  /// **'Own file'**
  String get ringtoneFromFile;

  /// No description provided for @ringtoneHint.
  ///
  /// In en, this message translates to:
  /// **'Calls from SKap ring with the melody picked here; the phone\'s other calls keep theirs.'**
  String get ringtoneHint;

  /// No description provided for @ringtoneIosHint.
  ///
  /// In en, this message translates to:
  /// **'On iPhone, calls from SKap ring with the ringtone set in Settings → Sounds & Haptics.'**
  String get ringtoneIosHint;

  /// No description provided for @messageSound.
  ///
  /// In en, this message translates to:
  /// **'Message sound'**
  String get messageSound;

  /// No description provided for @messageSoundSystem.
  ///
  /// In en, this message translates to:
  /// **'Phone\'s notification sound'**
  String get messageSoundSystem;

  /// No description provided for @messageSoundFromPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone\'s notification sounds'**
  String get messageSoundFromPhone;

  /// No description provided for @messageSoundHint.
  ///
  /// In en, this message translates to:
  /// **'New messages in SKap sound like this; other apps keep their own sounds.'**
  String get messageSoundHint;

  /// No description provided for @messageSoundIosHint.
  ///
  /// In en, this message translates to:
  /// **'New messages in SKap sound like this; other apps keep their own sounds. The file is cut to 30 seconds.'**
  String get messageSoundIosHint;

  /// No description provided for @soundSent.
  ///
  /// In en, this message translates to:
  /// **'Sound when sending'**
  String get soundSent;

  /// No description provided for @soundReceived.
  ///
  /// In en, this message translates to:
  /// **'Sound of new messages'**
  String get soundReceived;

  /// No description provided for @soundTyping.
  ///
  /// In en, this message translates to:
  /// **'Sound when someone types'**
  String get soundTyping;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @enterChatName.
  ///
  /// In en, this message translates to:
  /// **'Enter chat name'**
  String get enterChatName;

  /// No description provided for @moveAndPinch.
  ///
  /// In en, this message translates to:
  /// **'Move and pinch to fit the circle'**
  String get moveAndPinch;

  /// No description provided for @deleteChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete chat?'**
  String get deleteChatTitle;

  /// No description provided for @leaveChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave chat?'**
  String get leaveChatTitle;

  /// No description provided for @deleteChatBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" and all its messages will be deleted for everyone. This can\'t be undone.'**
  String deleteChatBody(String title);

  /// No description provided for @leaveChatBody.
  ///
  /// In en, this message translates to:
  /// **'You will leave \"{title}\". You can join again with its code.'**
  String leaveChatBody(String title);

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @incomingCalls.
  ///
  /// In en, this message translates to:
  /// **'Incoming calls'**
  String get incomingCalls;

  /// No description provided for @missedCalls.
  ///
  /// In en, this message translates to:
  /// **'Missed calls'**
  String get missedCalls;

  /// No description provided for @callInProgress.
  ///
  /// In en, this message translates to:
  /// **'Call in progress'**
  String get callInProgress;

  /// No description provided for @hangUp.
  ///
  /// In en, this message translates to:
  /// **'Hang up'**
  String get hangUp;

  /// No description provided for @slotAccent.
  ///
  /// In en, this message translates to:
  /// **'Accent'**
  String get slotAccent;

  /// No description provided for @slotAccentHint.
  ///
  /// In en, this message translates to:
  /// **'Buttons, highlights, online status'**
  String get slotAccentHint;

  /// No description provided for @slotBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get slotBackground;

  /// No description provided for @slotBackgroundHint.
  ///
  /// In en, this message translates to:
  /// **'Behind chats and messages'**
  String get slotBackgroundHint;

  /// No description provided for @slotCards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get slotCards;

  /// No description provided for @slotCardsHint.
  ///
  /// In en, this message translates to:
  /// **'Bubbles, fields and sheets'**
  String get slotCardsHint;

  /// No description provided for @slotMyMessages.
  ///
  /// In en, this message translates to:
  /// **'My messages'**
  String get slotMyMessages;

  /// No description provided for @slotMyMessagesHint.
  ///
  /// In en, this message translates to:
  /// **'Bubbles of your own messages'**
  String get slotMyMessagesHint;

  /// No description provided for @slotTheirMessages.
  ///
  /// In en, this message translates to:
  /// **'Their messages'**
  String get slotTheirMessages;

  /// No description provided for @slotTheirMessagesHint.
  ///
  /// In en, this message translates to:
  /// **'Bubbles of the other people\'s messages'**
  String get slotTheirMessagesHint;

  /// No description provided for @slotChatBackground.
  ///
  /// In en, this message translates to:
  /// **'Background colour'**
  String get slotChatBackground;

  /// No description provided for @slotChatBackgroundHint.
  ///
  /// In en, this message translates to:
  /// **'Behind the messages in this chat'**
  String get slotChatBackgroundHint;

  /// No description provided for @colorPaletteTitle.
  ///
  /// In en, this message translates to:
  /// **'Any colour'**
  String get colorPaletteTitle;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'As on the phone'**
  String get languageSystem;

  /// No description provided for @edited.
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get edited;

  /// No description provided for @owner.
  ///
  /// In en, this message translates to:
  /// **'owner'**
  String get owner;

  /// No description provided for @noMessagesHint.
  ///
  /// In en, this message translates to:
  /// **'Say hi: send the first message'**
  String get noMessagesHint;

  /// No description provided for @noPhotosHint.
  ///
  /// In en, this message translates to:
  /// **'Photos sent in this chat show up here'**
  String get noPhotosHint;

  /// No description provided for @noVoiceHint.
  ///
  /// In en, this message translates to:
  /// **'Voice messages from this chat show up here'**
  String get noVoiceHint;

  /// No description provided for @noBlockedPeopleHint.
  ///
  /// In en, this message translates to:
  /// **'People you block show up here'**
  String get noBlockedPeopleHint;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @watchingYouTube.
  ///
  /// In en, this message translates to:
  /// **'Watching YouTube'**
  String get watchingYouTube;

  /// No description provided for @scanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get scanQr;

  /// No description provided for @scanQrHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at an SKap QR code'**
  String get scanQrHint;

  /// No description provided for @notSinaiQr.
  ///
  /// In en, this message translates to:
  /// **'That\'s not an SKap code'**
  String get notSinaiQr;

  /// No description provided for @ownQrCode.
  ///
  /// In en, this message translates to:
  /// **'That\'s your own code'**
  String get ownQrCode;

  /// No description provided for @noCameraForQr.
  ///
  /// In en, this message translates to:
  /// **'No access to the camera. Allow it in the phone\'s settings.'**
  String get noCameraForQr;

  /// No description provided for @qrCode.
  ///
  /// In en, this message translates to:
  /// **'QR code'**
  String get qrCode;

  /// No description provided for @todoList.
  ///
  /// In en, this message translates to:
  /// **'To-do list'**
  String get todoList;

  /// No description provided for @todoHint.
  ///
  /// In en, this message translates to:
  /// **'New item'**
  String get todoHint;

  /// No description provided for @todoTitle.
  ///
  /// In en, this message translates to:
  /// **'Title (optional)'**
  String get todoTitle;

  /// No description provided for @todoEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get todoEmpty;

  /// No description provided for @todoFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update the list'**
  String get todoFailed;

  /// No description provided for @pin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get pin;

  /// No description provided for @unpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get unpin;

  /// No description provided for @pinFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the pinned message'**
  String get pinFailed;

  /// No description provided for @pinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get pinned;

  /// No description provided for @pinnedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No pinned messages yet'**
  String get pinnedEmpty;

  /// No description provided for @poll.
  ///
  /// In en, this message translates to:
  /// **'Poll'**
  String get poll;

  /// No description provided for @pollQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get pollQuestion;

  /// No description provided for @pollOption.
  ///
  /// In en, this message translates to:
  /// **'Option {n}'**
  String pollOption(int n);

  /// No description provided for @pollStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get pollStart;

  /// No description provided for @pollNew.
  ///
  /// In en, this message translates to:
  /// **'New poll'**
  String get pollNew;

  /// No description provided for @pollEnd.
  ///
  /// In en, this message translates to:
  /// **'End poll'**
  String get pollEnd;

  /// No description provided for @pollVotes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No votes yet} =1{1 vote} other{{count} votes}}'**
  String pollVotes(int count);

  /// No description provided for @pollFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update the poll'**
  String get pollFailed;

  /// No description provided for @pollNeedsMore.
  ///
  /// In en, this message translates to:
  /// **'Write a question and at least two options'**
  String get pollNeedsMore;

  /// No description provided for @alarmMenu.
  ///
  /// In en, this message translates to:
  /// **'Timer & alarm'**
  String get alarmMenu;

  /// No description provided for @timer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get timer;

  /// No description provided for @alarm.
  ///
  /// In en, this message translates to:
  /// **'Alarm'**
  String get alarm;

  /// No description provided for @alarmLabelHint.
  ///
  /// In en, this message translates to:
  /// **'Label (optional)'**
  String get alarmLabelHint;

  /// No description provided for @alarmStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get alarmStart;

  /// No description provided for @alarmCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get alarmCancel;

  /// No description provided for @alarmClear.
  ///
  /// In en, this message translates to:
  /// **'Take down'**
  String get alarmClear;

  /// No description provided for @alarmPickTime.
  ///
  /// In en, this message translates to:
  /// **'Pick a time'**
  String get alarmPickTime;

  /// No description provided for @alarmIn.
  ///
  /// In en, this message translates to:
  /// **'in {time}'**
  String alarmIn(String time);

  /// No description provided for @alarmRang.
  ///
  /// In en, this message translates to:
  /// **'Rang at {time}'**
  String alarmRang(String time);

  /// No description provided for @alarmTimeUp.
  ///
  /// In en, this message translates to:
  /// **'Time\'s up!'**
  String get alarmTimeUp;

  /// No description provided for @alarmStop.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get alarmStop;

  /// No description provided for @alarmOpenChat.
  ///
  /// In en, this message translates to:
  /// **'Open chat'**
  String get alarmOpenChat;

  /// No description provided for @alarmFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t set the alarm'**
  String get alarmFailed;

  /// No description provided for @folderMain.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get folderMain;

  /// No description provided for @newFolder.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get newFolder;

  /// No description provided for @folderName.
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get folderName;

  /// No description provided for @folderChats.
  ///
  /// In en, this message translates to:
  /// **'Chats in the folder'**
  String get folderChats;

  /// No description provided for @moveToFolder.
  ///
  /// In en, this message translates to:
  /// **'Move to folder'**
  String get moveToFolder;

  /// No description provided for @deleteFolder.
  ///
  /// In en, this message translates to:
  /// **'Delete the folder?'**
  String get deleteFolder;

  /// No description provided for @deleteFolderMessage.
  ///
  /// In en, this message translates to:
  /// **'Its chats go back to the main list.'**
  String get deleteFolderMessage;

  /// No description provided for @folderFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the folder'**
  String get folderFailed;

  /// No description provided for @folderEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get folderEmpty;

  /// No description provided for @folderEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Hold a chat in the main list and pick this folder'**
  String get folderEmptyHint;

  /// No description provided for @allInFolders.
  ///
  /// In en, this message translates to:
  /// **'Every chat is in a folder'**
  String get allInFolders;

  /// No description provided for @attachPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF file'**
  String get attachPdf;

  /// No description provided for @fileTooBig.
  ///
  /// In en, this message translates to:
  /// **'The file is over 5 MB'**
  String get fileTooBig;

  /// No description provided for @sendingFile.
  ///
  /// In en, this message translates to:
  /// **'Sending the file…'**
  String get sendingFile;

  /// No description provided for @couldNotSendFile.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the file'**
  String get couldNotSendFile;

  /// No description provided for @couldNotOpenFile.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the file'**
  String get couldNotOpenFile;

  /// No description provided for @fileMessage.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get fileMessage;

  /// No description provided for @sizeKb.
  ///
  /// In en, this message translates to:
  /// **'{n} KB'**
  String sizeKb(String n);

  /// No description provided for @sizeMb.
  ///
  /// In en, this message translates to:
  /// **'{n} MB'**
  String sizeMb(String n);

  /// No description provided for @attachPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get attachPhotos;

  /// No description provided for @cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera unavailable'**
  String get cameraUnavailable;

  /// No description provided for @reactionStyle.
  ///
  /// In en, this message translates to:
  /// **'Reactions'**
  String get reactionStyle;

  /// No description provided for @reactionStyleHint.
  ///
  /// In en, this message translates to:
  /// **'How reactions look in this chat. Only for you.'**
  String get reactionStyleHint;

  /// No description provided for @reactionsBackdrop.
  ///
  /// In en, this message translates to:
  /// **'Fill the message'**
  String get reactionsBackdrop;

  /// No description provided for @reactionsChips.
  ///
  /// In en, this message translates to:
  /// **'Under the message'**
  String get reactionsChips;

  /// No description provided for @battleship.
  ///
  /// In en, this message translates to:
  /// **'Battleship'**
  String get battleship;

  /// No description provided for @seaPlaceShips.
  ///
  /// In en, this message translates to:
  /// **'Place your ships'**
  String get seaPlaceShips;

  /// No description provided for @seaShuffle.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get seaShuffle;

  /// No description provided for @seaReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get seaReady;

  /// No description provided for @seaOpponentPlacing.
  ///
  /// In en, this message translates to:
  /// **'Opponent is placing ships'**
  String get seaOpponentPlacing;

  /// No description provided for @seaMyField.
  ///
  /// In en, this message translates to:
  /// **'My field'**
  String get seaMyField;

  /// No description provided for @seaTheirField.
  ///
  /// In en, this message translates to:
  /// **'Opponent'**
  String get seaTheirField;

  /// No description provided for @blotTitle.
  ///
  /// In en, this message translates to:
  /// **'Bazar Blot'**
  String get blotTitle;

  /// No description provided for @blotUs.
  ///
  /// In en, this message translates to:
  /// **'We'**
  String get blotUs;

  /// No description provided for @blotThem.
  ///
  /// In en, this message translates to:
  /// **'They'**
  String get blotThem;

  /// No description provided for @blotGoal.
  ///
  /// In en, this message translates to:
  /// **'to {points}'**
  String blotGoal(int points);

  /// No description provided for @blotContra.
  ///
  /// In en, this message translates to:
  /// **'Contra'**
  String get blotContra;

  /// No description provided for @blotPass.
  ///
  /// In en, this message translates to:
  /// **'Pass'**
  String get blotPass;

  /// No description provided for @blotBid.
  ///
  /// In en, this message translates to:
  /// **'Bid'**
  String get blotBid;

  /// No description provided for @blotYourBid.
  ///
  /// In en, this message translates to:
  /// **'Your bid'**
  String get blotYourBid;

  /// No description provided for @blotCurrentBid.
  ///
  /// In en, this message translates to:
  /// **'Current bid'**
  String get blotCurrentBid;

  /// No description provided for @blotNoBidYet.
  ///
  /// In en, this message translates to:
  /// **'No bids yet'**
  String get blotNoBidYet;

  /// No description provided for @blotCapot.
  ///
  /// In en, this message translates to:
  /// **'Capot'**
  String get blotCapot;

  /// No description provided for @blotNoTrump.
  ///
  /// In en, this message translates to:
  /// **'NT'**
  String get blotNoTrump;

  /// No description provided for @blotYourTurn.
  ///
  /// In en, this message translates to:
  /// **'Your turn'**
  String get blotYourTurn;

  /// No description provided for @blotFollowSuit.
  ///
  /// In en, this message translates to:
  /// **'follow {suit}'**
  String blotFollowSuit(String suit);

  /// No description provided for @blotTrickTo.
  ///
  /// In en, this message translates to:
  /// **'{name} takes the trick'**
  String blotTrickTo(String name);

  /// No description provided for @blotLastTrick.
  ///
  /// In en, this message translates to:
  /// **'Last trick'**
  String get blotLastTrick;

  /// No description provided for @blotTricks.
  ///
  /// In en, this message translates to:
  /// **'Tricks'**
  String get blotTricks;

  /// No description provided for @blotTableColors.
  ///
  /// In en, this message translates to:
  /// **'Table colours'**
  String get blotTableColors;

  /// No description provided for @blotPaletteTiffany.
  ///
  /// In en, this message translates to:
  /// **'Tiffany'**
  String get blotPaletteTiffany;

  /// No description provided for @blotPaletteFelt.
  ///
  /// In en, this message translates to:
  /// **'Felt'**
  String get blotPaletteFelt;

  /// No description provided for @blotPaletteNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get blotPaletteNight;

  /// No description provided for @blotNewDeal.
  ///
  /// In en, this message translates to:
  /// **'New deal'**
  String get blotNewDeal;

  /// No description provided for @blotBidding.
  ///
  /// In en, this message translates to:
  /// **'Bidding · deal {n}'**
  String blotBidding(int n);

  /// No description provided for @blotYourCall.
  ///
  /// In en, this message translates to:
  /// **'Your call'**
  String get blotYourCall;

  /// No description provided for @blotPartner.
  ///
  /// In en, this message translates to:
  /// **'partner'**
  String get blotPartner;

  /// No description provided for @blotPhraseNice.
  ///
  /// In en, this message translates to:
  /// **'Nice!'**
  String get blotPhraseNice;

  /// No description provided for @blotPhraseGo.
  ///
  /// In en, this message translates to:
  /// **'Come on!'**
  String get blotPhraseGo;

  /// No description provided for @blotPhraseOops.
  ///
  /// In en, this message translates to:
  /// **'Oh no…'**
  String get blotPhraseOops;

  /// No description provided for @blotPhraseThink.
  ///
  /// In en, this message translates to:
  /// **'Think!'**
  String get blotPhraseThink;

  /// No description provided for @blotBidLess.
  ///
  /// In en, this message translates to:
  /// **'Lower'**
  String get blotBidLess;

  /// No description provided for @blotBidMore.
  ///
  /// In en, this message translates to:
  /// **'Higher'**
  String get blotBidMore;

  /// No description provided for @blotSpades.
  ///
  /// In en, this message translates to:
  /// **'Spades'**
  String get blotSpades;

  /// No description provided for @blotHearts.
  ///
  /// In en, this message translates to:
  /// **'Hearts'**
  String get blotHearts;

  /// No description provided for @blotDiamonds.
  ///
  /// In en, this message translates to:
  /// **'Diamonds'**
  String get blotDiamonds;

  /// No description provided for @blotClubs.
  ///
  /// In en, this message translates to:
  /// **'Clubs'**
  String get blotClubs;

  /// No description provided for @blotSettings.
  ///
  /// In en, this message translates to:
  /// **'Game settings'**
  String get blotSettings;

  /// No description provided for @blotRecontra.
  ///
  /// In en, this message translates to:
  /// **'Recontra'**
  String get blotRecontra;

  /// No description provided for @blotCapotShort.
  ///
  /// In en, this message translates to:
  /// **'CP'**
  String get blotCapotShort;

  /// No description provided for @blotCards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get blotCards;

  /// No description provided for @blotDeckEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get blotDeckEnglish;

  /// No description provided for @blotDeckFrench.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get blotDeckFrench;

  /// No description provided for @blotDeckSimple.
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get blotDeckSimple;

  /// No description provided for @blotTerz.
  ///
  /// In en, this message translates to:
  /// **'Terz'**
  String get blotTerz;

  /// No description provided for @blotFour.
  ///
  /// In en, this message translates to:
  /// **'Four of a kind'**
  String get blotFour;

  /// No description provided for @blotBlot.
  ///
  /// In en, this message translates to:
  /// **'Belote'**
  String get blotBlot;

  /// No description provided for @blotDealMade.
  ///
  /// In en, this message translates to:
  /// **'Bid made'**
  String get blotDealMade;

  /// No description provided for @blotDealFailed.
  ///
  /// In en, this message translates to:
  /// **'Bid lost'**
  String get blotDealFailed;

  /// No description provided for @blotScoreBid.
  ///
  /// In en, this message translates to:
  /// **'Bid'**
  String get blotScoreBid;

  /// No description provided for @blotScorePoints.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get blotScorePoints;

  /// No description provided for @blotScoreTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get blotScoreTotal;

  /// No description provided for @blotGameOver.
  ///
  /// In en, this message translates to:
  /// **'Game over'**
  String get blotGameOver;

  /// No description provided for @blotNewGame.
  ///
  /// In en, this message translates to:
  /// **'New game'**
  String get blotNewGame;

  /// No description provided for @blotAllPassed.
  ///
  /// In en, this message translates to:
  /// **'All passed'**
  String get blotAllPassed;

  /// No description provided for @blotAnnounce.
  ///
  /// In en, this message translates to:
  /// **'Announce:'**
  String get blotAnnounce;

  /// No description provided for @blotPickSeat.
  ///
  /// In en, this message translates to:
  /// **'Tap a free seat'**
  String get blotPickSeat;

  /// No description provided for @blotInProgress.
  ///
  /// In en, this message translates to:
  /// **'Blot is on'**
  String get blotInProgress;

  /// No description provided for @blotOpenTable.
  ///
  /// In en, this message translates to:
  /// **'Open the table'**
  String get blotOpenTable;

  /// No description provided for @blotReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get blotReady;

  /// No description provided for @blotJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get blotJoin;

  /// No description provided for @blotRandomHint.
  ///
  /// In en, this message translates to:
  /// **'Places will be drawn at random'**
  String get blotRandomHint;

  /// No description provided for @blotReadyCount.
  ///
  /// In en, this message translates to:
  /// **'Ready: {n} of 4'**
  String blotReadyCount(int n);

  /// No description provided for @blotSeatsPick.
  ///
  /// In en, this message translates to:
  /// **'Pick places'**
  String get blotSeatsPick;

  /// No description provided for @blotSeatsRandom.
  ///
  /// In en, this message translates to:
  /// **'Random places'**
  String get blotSeatsRandom;

  /// No description provided for @blotDeclare.
  ///
  /// In en, this message translates to:
  /// **'Announce'**
  String get blotDeclare;

  /// No description provided for @blotNoDeclare.
  ///
  /// In en, this message translates to:
  /// **'Don\'t announce'**
  String get blotNoDeclare;

  /// No description provided for @blotEnded.
  ///
  /// In en, this message translates to:
  /// **'Game ended'**
  String get blotEnded;

  /// No description provided for @blotYouHave.
  ///
  /// In en, this message translates to:
  /// **'You have: {combos}'**
  String blotYouHave(String combos);

  /// No description provided for @removedFromChat.
  ///
  /// In en, this message translates to:
  /// **'The owner removed you from this chat'**
  String get removedFromChat;

  /// No description provided for @removedCaps.
  ///
  /// In en, this message translates to:
  /// **'REMOVED · {count}'**
  String removedCaps(int count);

  /// No description provided for @letBack.
  ///
  /// In en, this message translates to:
  /// **'Let back in'**
  String get letBack;

  /// No description provided for @letBackDone.
  ///
  /// In en, this message translates to:
  /// **'{name} can join again with the code'**
  String letBackDone(String name);

  /// No description provided for @couldNotLetBack.
  ///
  /// In en, this message translates to:
  /// **'Could not let them back in'**
  String get couldNotLetBack;

  /// No description provided for @accountBanned.
  ///
  /// In en, this message translates to:
  /// **'This account was blocked for breaking the rules'**
  String get accountBanned;

  /// No description provided for @tryAgainInMinute.
  ///
  /// In en, this message translates to:
  /// **'Try again in a minute'**
  String get tryAgainInMinute;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @unmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get unmute;

  /// No description provided for @muteFor1Hour.
  ///
  /// In en, this message translates to:
  /// **'For 1 hour'**
  String get muteFor1Hour;

  /// No description provided for @muteFor8Hours.
  ///
  /// In en, this message translates to:
  /// **'For 8 hours'**
  String get muteFor8Hours;

  /// No description provided for @muteFor1Week.
  ///
  /// In en, this message translates to:
  /// **'For 1 week'**
  String get muteFor1Week;

  /// No description provided for @muteForever.
  ///
  /// In en, this message translates to:
  /// **'Always'**
  String get muteForever;

  /// No description provided for @notificationsOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get notificationsOn;

  /// No description provided for @mutedUntil.
  ///
  /// In en, this message translates to:
  /// **'Off until {time}'**
  String mutedUntil(String time);

  /// No description provided for @mutedForever.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get mutedForever;

  /// No description provided for @mutedChat.
  ///
  /// In en, this message translates to:
  /// **'Muted'**
  String get mutedChat;

  /// No description provided for @couldNotMute.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change notifications'**
  String get couldNotMute;

  /// No description provided for @pinnedChat.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get pinnedChat;

  /// No description provided for @tooManyPinned.
  ///
  /// In en, this message translates to:
  /// **'You can pin up to 5 chats'**
  String get tooManyPinned;

  /// No description provided for @couldNotPinChat.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t pin the chat'**
  String get couldNotPinChat;

  /// No description provided for @attachFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get attachFile;

  /// No description provided for @shareTo.
  ///
  /// In en, this message translates to:
  /// **'Send to…'**
  String get shareTo;

  /// No description provided for @sentTo.
  ///
  /// In en, this message translates to:
  /// **'Sent to {title}'**
  String sentTo(String title);

  /// No description provided for @couldNotShare.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send it'**
  String get couldNotShare;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'Selected: {count}'**
  String selectedCount(int count);

  /// No description provided for @deleteForMe.
  ///
  /// In en, this message translates to:
  /// **'Delete for me'**
  String get deleteForMe;

  /// No description provided for @deleteForEveryone.
  ///
  /// In en, this message translates to:
  /// **'Delete for everyone'**
  String get deleteForEveryone;

  /// No description provided for @deleteMessagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete messages: {count}?'**
  String deleteMessagesTitle(int count);

  /// No description provided for @deleteForMeBody.
  ///
  /// In en, this message translates to:
  /// **'It will disappear only for you.'**
  String get deleteForMeBody;

  /// No description provided for @markAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get markAsRead;

  /// No description provided for @admin.
  ///
  /// In en, this message translates to:
  /// **'admin'**
  String get admin;

  /// No description provided for @makeAdmin.
  ///
  /// In en, this message translates to:
  /// **'Make admin'**
  String get makeAdmin;

  /// No description provided for @removeAdmin.
  ///
  /// In en, this message translates to:
  /// **'Remove admin rights'**
  String get removeAdmin;

  /// No description provided for @removeFromChat.
  ///
  /// In en, this message translates to:
  /// **'Remove from chat'**
  String get removeFromChat;

  /// No description provided for @couldNotChangeAdmin.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change admins'**
  String get couldNotChangeAdmin;

  /// No description provided for @groupDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get groupDescription;

  /// No description provided for @addDescription.
  ///
  /// In en, this message translates to:
  /// **'Add a description'**
  String get addDescription;

  /// No description provided for @couldNotSaveDescription.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the description'**
  String get couldNotSaveDescription;

  /// No description provided for @muteChat.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get muteChat;

  /// No description provided for @aboutYou.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get aboutYou;

  /// No description provided for @aboutHint.
  ///
  /// In en, this message translates to:
  /// **'A few words about yourself'**
  String get aboutHint;

  /// No description provided for @aboutSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get aboutSaved;

  /// No description provided for @couldNotSaveAbout.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save it'**
  String get couldNotSaveAbout;

  /// No description provided for @chatSettings.
  ///
  /// In en, this message translates to:
  /// **'Chat settings'**
  String get chatSettings;

  /// No description provided for @gameInProgress.
  ///
  /// In en, this message translates to:
  /// **'Two others are already playing a game here'**
  String get gameInProgress;

  /// No description provided for @callAction.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callAction;

  /// No description provided for @videoAction.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get videoAction;

  /// No description provided for @sharedMedia.
  ///
  /// In en, this message translates to:
  /// **'Photos, voice & files'**
  String get sharedMedia;

  /// No description provided for @groupsTogether.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You\'re in 1 group together} other{You\'re in {count} groups together}}'**
  String groupsTogether(int count);

  /// No description provided for @liveTyping.
  ///
  /// In en, this message translates to:
  /// **'Live typing'**
  String get liveTyping;

  /// No description provided for @liveTypingHint.
  ///
  /// In en, this message translates to:
  /// **'In direct chats you see what the other person types, and they see what you type, if they turned this on too. Off: neither of you sees the other\'s text, only “typing…”.'**
  String get liveTypingHint;

  /// No description provided for @liveTypingNotice.
  ///
  /// In en, this message translates to:
  /// **'Live typing is on: in direct chats the other person sees your text as you type, if they have it on too. You can turn it off in Profile.'**
  String get liveTypingNotice;

  /// No description provided for @shareMyCode.
  ///
  /// In en, this message translates to:
  /// **'Share my code'**
  String get shareMyCode;

  /// No description provided for @tipPullNotch.
  ///
  /// In en, this message translates to:
  /// **'Pull down: games, YouTube and more'**
  String get tipPullNotch;

  /// No description provided for @tipSwipeReply.
  ///
  /// In en, this message translates to:
  /// **'Swipe a message to the right to reply to it'**
  String get tipSwipeReply;

  /// No description provided for @tipDoubleTapLike.
  ///
  /// In en, this message translates to:
  /// **'Double-tap a message to like it'**
  String get tipDoubleTapLike;

  /// No description provided for @tipHoldMenu.
  ///
  /// In en, this message translates to:
  /// **'Hold a message to copy, forward, pin or delete it'**
  String get tipHoldMenu;

  /// No description provided for @tipOf.
  ///
  /// In en, this message translates to:
  /// **'Tip {index} of {count}'**
  String tipOf(int index, int count);

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @profileSectionYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get profileSectionYou;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @chatIsCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'A chat is a six-letter code'**
  String get chatIsCodeTitle;

  /// No description provided for @chatIsCodeBody.
  ///
  /// In en, this message translates to:
  /// **'Got a code from a friend? Enter it to join. Give yours to others so they can message you.'**
  String get chatIsCodeBody;

  /// No description provided for @enterChatCode.
  ///
  /// In en, this message translates to:
  /// **'Enter a code'**
  String get enterChatCode;

  /// No description provided for @joinGroupHint.
  ///
  /// In en, this message translates to:
  /// **'Members will see your name and photo'**
  String get joinGroupHint;

  /// No description provided for @codeFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Chat or profile code'**
  String get codeFieldLabel;

  /// No description provided for @codeFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get codeFieldHint;

  /// No description provided for @codeKindsHint.
  ///
  /// In en, this message translates to:
  /// **'6 characters: a group. 8: a person\'s profile'**
  String get codeKindsHint;

  /// No description provided for @alreadyMember.
  ///
  /// In en, this message translates to:
  /// **'You\'re already in this chat'**
  String get alreadyMember;

  /// No description provided for @groupLabel.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get groupLabel;

  /// No description provided for @whoCanJoin.
  ///
  /// In en, this message translates to:
  /// **'Who can join'**
  String get whoCanJoin;

  /// No description provided for @privateGroup.
  ///
  /// In en, this message translates to:
  /// **'Private group'**
  String get privateGroup;

  /// No description provided for @privateGroupHint.
  ///
  /// In en, this message translates to:
  /// **'Only people you or an admin accept can join and read the messages'**
  String get privateGroupHint;

  /// No description provided for @openGroupHint.
  ///
  /// In en, this message translates to:
  /// **'Anyone with the code can read the messages and join'**
  String get openGroupHint;

  /// No description provided for @privateGroupGuestHint.
  ///
  /// In en, this message translates to:
  /// **'This group is private. Ask to join to see its messages'**
  String get privateGroupGuestHint;

  /// No description provided for @askToJoinHint.
  ///
  /// In en, this message translates to:
  /// **'The owner or an admin will see your request'**
  String get askToJoinHint;

  /// No description provided for @joinRequestSentHint.
  ///
  /// In en, this message translates to:
  /// **'Request sent. You\'ll be notified when you\'re let in'**
  String get joinRequestSentHint;

  /// No description provided for @joinRequestDeclinedHint.
  ///
  /// In en, this message translates to:
  /// **'Your request was declined. You can ask again in a day'**
  String get joinRequestDeclinedHint;

  /// No description provided for @cancelJoinRequest.
  ///
  /// In en, this message translates to:
  /// **'Request sent · Cancel'**
  String get cancelJoinRequest;

  /// No description provided for @requestToJoin.
  ///
  /// In en, this message translates to:
  /// **'Request to join'**
  String get requestToJoin;

  /// No description provided for @joinRequests.
  ///
  /// In en, this message translates to:
  /// **'Join requests'**
  String get joinRequests;

  /// No description provided for @noJoinRequests.
  ///
  /// In en, this message translates to:
  /// **'No requests'**
  String get noJoinRequests;

  /// No description provided for @joinRequestsWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} waiting} other{{count} waiting}}'**
  String joinRequestsWaiting(int count);

  /// No description provided for @joinRequestAccepted.
  ///
  /// In en, this message translates to:
  /// **'{name} is in the group now'**
  String joinRequestAccepted(String name);

  /// No description provided for @pinChat.
  ///
  /// In en, this message translates to:
  /// **'Pin to top'**
  String get pinChat;

  /// No description provided for @unpinChat.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get unpinChat;

  /// No description provided for @hideChat.
  ///
  /// In en, this message translates to:
  /// **'Hide chat'**
  String get hideChat;

  /// No description provided for @unhideChat.
  ///
  /// In en, this message translates to:
  /// **'Show in list'**
  String get unhideChat;

  /// No description provided for @hideChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Hide chat'**
  String get hideChatTitle;

  /// No description provided for @hideChatExplain.
  ///
  /// In en, this message translates to:
  /// **'Think of a password or a secret word. The chat leaves your list, folders and notifications; to find it, type the word in the chats search. The other people won\'t know.'**
  String get hideChatExplain;

  /// No description provided for @secretWordHint.
  ///
  /// In en, this message translates to:
  /// **'Secret word'**
  String get secretWordHint;

  /// No description provided for @chatHidden.
  ///
  /// In en, this message translates to:
  /// **'Chat hidden. Type your word in the search to find it'**
  String get chatHidden;

  /// No description provided for @chatUnhidden.
  ///
  /// In en, this message translates to:
  /// **'The chat is back in your list'**
  String get chatUnhidden;

  /// No description provided for @couldNotHideChat.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the chat'**
  String get couldNotHideChat;

  /// No description provided for @hiddenChat.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get hiddenChat;

  /// No description provided for @hiddenChatHint.
  ///
  /// In en, this message translates to:
  /// **'Shown only when its secret word is typed in the chats search'**
  String get hiddenChatHint;

  /// No description provided for @searchYoutube.
  ///
  /// In en, this message translates to:
  /// **'Search YouTube'**
  String get searchYoutube;

  /// No description provided for @searchYoutubeHint.
  ///
  /// In en, this message translates to:
  /// **'Type what to find and press Search on the keyboard'**
  String get searchYoutubeHint;

  /// No description provided for @continueOnYoutube.
  ///
  /// In en, this message translates to:
  /// **'Continuing on YouTube'**
  String get continueOnYoutube;

  /// No description provided for @openYoutube.
  ///
  /// In en, this message translates to:
  /// **'Open YouTube'**
  String get openYoutube;

  /// No description provided for @videoOnlyOnYoutube.
  ///
  /// In en, this message translates to:
  /// **'This video can only be watched on YouTube'**
  String get videoOnlyOnYoutube;

  /// No description provided for @liveNow.
  ///
  /// In en, this message translates to:
  /// **'LIVE'**
  String get liveNow;

  /// No description provided for @youtubeSite.
  ///
  /// In en, this message translates to:
  /// **'YouTube'**
  String get youtubeSite;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'de',
        'en',
        'es',
        'hy',
        'it',
        'ru',
        'uk'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'hy':
      return AppLocalizationsHy();
    case 'it':
      return AppLocalizationsIt();
    case 'ru':
      return AppLocalizationsRu();
    case 'uk':
      return AppLocalizationsUk();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
