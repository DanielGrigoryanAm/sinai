// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get clear => 'Clear';

  @override
  String get paste => 'Paste';

  @override
  String get reset => 'Reset';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get share => 'Share';

  @override
  String get edit => 'Edit';

  @override
  String get done => 'Done';

  @override
  String get remove => 'Remove';

  @override
  String get signIn => 'Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String get accept => 'Accept';

  @override
  String get decline => 'Decline';

  @override
  String get search => 'Search';

  @override
  String get noConnection => 'No connection';

  @override
  String get someone => 'Someone';

  @override
  String get you => 'You';

  @override
  String get online => 'online';

  @override
  String get noName => 'No name';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get photo => 'Photo';

  @override
  String get voiceMessage => 'Voice message';

  @override
  String get call => 'Call';

  @override
  String get videoCall => 'Video call';

  @override
  String get sending => 'Sending…';

  @override
  String get chatCodeCaps => 'CHAT CODE';

  @override
  String get chatColors => 'Chat colors';

  @override
  String get chatWallpaper => 'Background pattern';

  @override
  String get chatWallpaperHint =>
      'A pattern over the chat background. Pick a ready one or make your own from emoji: type a few emoji and tap Generate.';

  @override
  String get wallpaperEmojiHint => 'Type emoji, e.g. 🐱🌙⭐';

  @override
  String get wallpaperGenerate => 'Generate';

  @override
  String get wallpaperNeedEmoji => 'Add at least one emoji';

  @override
  String get appColors => 'App colors';

  @override
  String get glassDesign => 'Glass design';

  @override
  String get glassDesignHint =>
      'Off: plain white panels without blur. Try it if the app is slow on your phone.';

  @override
  String get colorSets => 'Color sets';

  @override
  String get colorSetsHint =>
      'Tap a circle to change the accent, background and cards at once. The last one is your own colors.';

  @override
  String get colorSetsCustomHint =>
      'Your own colors: pick each one below, or tap a set.';

  @override
  String get noMessagesYet => 'No messages yet';

  @override
  String get newChat => 'New chat';

  @override
  String get newGroup => 'New group';

  @override
  String get chatName => 'Chat name';

  @override
  String get profile => 'Profile';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get couldNotChangePhoto => 'Could not change the photo';

  @override
  String get yourTurn => 'Your turn';

  @override
  String get theirTurn => 'Their turn';

  @override
  String get waitingForPlayer => 'Waiting for a player';

  @override
  String get watching => 'Watching';

  @override
  String get draw => 'Draw';

  @override
  String get youWon => 'You won! 🎉';

  @override
  String get youLost => 'You lost';

  @override
  String get ticTacToe => 'Tic-tac-toe';

  @override
  String get pause => 'Pause';

  @override
  String get play => 'Play';

  @override
  String get callEnded => 'Call ended';

  @override
  String get couldNotConnect => 'Could not connect';

  @override
  String get connectionLost => 'Connection lost';

  @override
  String get declined => 'Declined';

  @override
  String get canceled => 'Canceled';

  @override
  String get alreadyInCall => 'You are already in a call';

  @override
  String typingName(String name) {
    return '$name is typing…';
  }

  @override
  String get allowPhotosToSave => 'Allow access to photos to save pictures';

  @override
  String get couldNotSavePhoto => 'Could not save the photo';

  @override
  String get chatNotFoundGeneric => 'Chat not found';

  @override
  String get waitStillSending => 'Wait a moment, it is still sending';

  @override
  String get googleNotSetUp => 'Google sign-in is not set up for this app yet';

  @override
  String get switchAccountTitle => 'Switch account?';

  @override
  String switchAccountMessage(String what) {
    return 'This $what already belongs to another SKap account. Signing in to it replaces your current account on this phone, and its chats will no longer be available here.';
  }

  @override
  String get couldNotSignIn => 'Could not sign in. Check the internet';

  @override
  String get newVersionAvailable => 'A new version is available';

  @override
  String get update => 'Update';

  @override
  String get updateRequired => 'Update required';

  @override
  String get versionNoLongerWorks =>
      'This version of SKap no longer works. Update the app to keep chatting.';

  @override
  String get previewHi => 'Hi! How are you?';

  @override
  String get previewGreat => 'Great, thanks! 😊';

  @override
  String get googleDidNotConfirm => 'Google did not confirm the account';

  @override
  String get couldNotSendCode => 'Could not send code';

  @override
  String get notSignedIn => 'Not signed in';

  @override
  String get errInvalidPhone => 'This phone number is not valid';

  @override
  String get errWrongCode => 'Wrong code';

  @override
  String get errCodeExpired => 'The code has expired. Send a new one';

  @override
  String get errTooManyAttempts => 'Too many attempts. Try again later';

  @override
  String get errSmsLimit => 'SMS limit reached. Try again later';

  @override
  String get errNoInternet => 'No internet connection';

  @override
  String get errSignInNotEnabled =>
      'This way of signing in is not enabled for this app yet';

  @override
  String get errAccountDisabled => 'This account is turned off';

  @override
  String get errAlreadyLinked => 'Already added to your account';

  @override
  String get errSomethingWrong => 'Something went wrong';

  @override
  String forwardingTo(String title) {
    return 'Forwarding to $title…';
  }

  @override
  String forwardedTo(String title) {
    return 'Forwarded to $title';
  }

  @override
  String get couldNotForward => 'Could not forward';

  @override
  String get forwardTo => 'Forward to';

  @override
  String get checkmateWon => 'Checkmate — you won! 🎉';

  @override
  String get checkmateLost => 'Checkmate — you lost';

  @override
  String get checkYourTurn => 'Check! Your turn';

  @override
  String get promoteTo => 'Promote to';

  @override
  String get keepTaking => 'Keep taking';

  @override
  String get releaseToStart => 'Release to start';

  @override
  String get pullToStartGame => 'Pull to start a game';

  @override
  String get originalDeleted => 'The original message was deleted';

  @override
  String get couldNotLoadOriginal => 'Could not load the original message';

  @override
  String get couldNotFindOriginal => 'Could not find the original message';

  @override
  String get deleteMessageTitle => 'Delete message?';

  @override
  String get deleteMessageBody =>
      'It will be deleted for everyone in this chat.';

  @override
  String get chat => 'Chat';

  @override
  String get latestMessages => 'Latest messages';

  @override
  String get typing => 'typing…';

  @override
  String peopleTyping(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people are typing…',
      one: '$count person is typing…',
    );
    return '$_temp0';
  }

  @override
  String get onlyYou => 'only you';

  @override
  String membersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '$count member',
    );
    return '$_temp0';
  }

  @override
  String membersOnline(String members, int online) {
    return '$members, $online online';
  }

  @override
  String get lastSeenJustNow => 'last seen just now';

  @override
  String lastSeenMinutes(int minutes) {
    return 'last seen $minutes min ago';
  }

  @override
  String lastSeenToday(String time) {
    return 'last seen today at $time';
  }

  @override
  String lastSeenYesterday(String time) {
    return 'last seen yesterday at $time';
  }

  @override
  String lastSeenOn(String date) {
    return 'last seen on $date';
  }

  @override
  String get copyYoutubeFirst => 'Copy a YouTube link first';

  @override
  String get couldNotStartVideo => 'Could not start the video';

  @override
  String get exitFullScreen => 'Exit full screen';

  @override
  String get stopWatching => 'Stop watching';

  @override
  String get tapToJoin => 'Tap to join';

  @override
  String get restart => 'Restart';

  @override
  String get openingFullScreen => 'Opening full screen…';

  @override
  String get pullForFullScreen => 'Pull down for full screen';

  @override
  String get back10Seconds => 'Back 10 seconds';

  @override
  String get forward10Seconds => 'Forward 10 seconds';

  @override
  String get playbackSpeed => 'Playback speed';

  @override
  String get subtitles => 'Subtitles';

  @override
  String get noSubtitles => 'This video has no subtitles';

  @override
  String get reply => 'Reply';

  @override
  String get forward => 'Forward';

  @override
  String get moreReactions => 'More reactions';

  @override
  String get games => 'Games';

  @override
  String get chess => 'Chess';

  @override
  String get checkers => 'Checkers';

  @override
  String get seen => 'Seen';

  @override
  String get sent => 'Sent';

  @override
  String forwardedFrom(String name) {
    return 'Forwarded from $name';
  }

  @override
  String get callOutgoing => 'Outgoing call';

  @override
  String get callIncoming => 'Incoming call';

  @override
  String get callDeclined => 'Declined call';

  @override
  String get callCancelled => 'Cancelled call';

  @override
  String get callMissed => 'Missed call';

  @override
  String get videoOutgoing => 'Outgoing video call';

  @override
  String get videoIncoming => 'Incoming video call';

  @override
  String get videoDeclined => 'Declined video call';

  @override
  String get videoCancelled => 'Cancelled video call';

  @override
  String get videoMissed => 'Missed video call';

  @override
  String get couldNotPlayVoice => 'Could not play the voice message';

  @override
  String get watchTogether => 'Watch together';

  @override
  String get pickSlotThenEmoji => 'Pick a slot, then an emoji';

  @override
  String get quickReactions => 'Quick reactions';

  @override
  String get savedToGallery => 'Saved to gallery';

  @override
  String get notEnoughSpace => 'Not enough storage space';

  @override
  String get saveToGallery => 'Save to gallery';

  @override
  String removeMemberTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get removeMemberBody =>
      'They will lose access to this chat and can\'t join again with its code until you let them back in.';

  @override
  String get couldNotRemoveMember => 'Could not remove the member';

  @override
  String get couldNotRenameChat => 'Could not rename the chat';

  @override
  String get changeChatPhoto => 'Change chat photo';

  @override
  String get renameChat => 'Rename chat';

  @override
  String get copyCode => 'Copy code';

  @override
  String get photosAndVoice => 'Photos & voice messages';

  @override
  String membersCaps(int count) {
    return 'MEMBERS · $count';
  }

  @override
  String get deleteChat => 'Delete chat';

  @override
  String get leaveChat => 'Leave chat';

  @override
  String get member => 'Member';

  @override
  String nameYou(String name) {
    return '$name (you)';
  }

  @override
  String removeName(String name) {
    return 'Remove $name';
  }

  @override
  String sharePersonText(String link) {
    return 'Message me in SKap: $link';
  }

  @override
  String shareChatText(String name, String link) {
    return 'Join my chat \"$name\" in SKap: $link';
  }

  @override
  String get chatReady => 'Your chat is ready';

  @override
  String get shareCodeToInvite => 'Share this code to invite others';

  @override
  String get enterChat => 'Enter Chat';

  @override
  String get searchMessages => 'Search messages';

  @override
  String get couldNotSearch => 'Could not search';

  @override
  String get checkInternetTryAgain => 'Check the internet and try again';

  @override
  String get searchThisChat => 'Search this chat';

  @override
  String get findByWord => 'Find any message by a word in it';

  @override
  String get nothingFound => 'Nothing found';

  @override
  String get tryAnotherWord => 'Try another word';

  @override
  String get userNotAuthenticated => 'User not authenticated';

  @override
  String get failedSaveName => 'Failed to save user name';

  @override
  String get failedCreateChat => 'Failed to create chat';

  @override
  String get failedSendPhoto => 'Failed to send the photo';

  @override
  String get failedSendVoice => 'Failed to send the voice message';

  @override
  String get media => 'Media';

  @override
  String get photos => 'Photos';

  @override
  String get voice => 'Voice';

  @override
  String get noPhotosYet => 'No photos yet';

  @override
  String get noVoiceYet => 'No voice messages yet';

  @override
  String get couldNotLoad => 'Could not load';

  @override
  String get ringing => 'Ringing…';

  @override
  String get connecting => 'Connecting…';

  @override
  String get reconnecting => 'Reconnecting…';

  @override
  String get mute => 'Mute';

  @override
  String get camera => 'Camera';

  @override
  String get flip => 'Flip';

  @override
  String get speaker => 'Speaker';

  @override
  String get end => 'End';

  @override
  String get allowMicForVoice =>
      'Allow microphone access to record voice messages';

  @override
  String get couldNotStartRecording => 'Could not start recording';

  @override
  String get couldNotSaveRecording => 'Could not save the recording';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get upTo10Photos => 'Up to 10 photos at a time';

  @override
  String get couldNotOpenPhoto => 'Could not open the photo';

  @override
  String replyTo(String name) {
    return 'Reply to $name';
  }

  @override
  String get editMessage => 'Edit message';

  @override
  String get addCaption => 'Add a caption...';

  @override
  String get messageHint => 'Message...';

  @override
  String get attachPhoto => 'Attach photo';

  @override
  String get send => 'Send';

  @override
  String get recordVoice => 'Record voice message';

  @override
  String get cancelRecording => 'Cancel recording';

  @override
  String get recording => 'Recording…';

  @override
  String get sendVoice => 'Send voice message';

  @override
  String get join => 'Join';

  @override
  String get tapAgainToExit => 'Tap again to exit the app.';

  @override
  String get messages => 'Messages';

  @override
  String get searchChats => 'Search chats...';

  @override
  String get noChatsYet => 'No chats yet';

  @override
  String get noChatsHint => 'Tap + to start a new chat or message';

  @override
  String get refresh => 'Refresh';

  @override
  String get noChatsFound => 'No chats found';

  @override
  String get tryDifferentName => 'Try a different name or code';

  @override
  String get draftLabel => 'Draft: ';

  @override
  String get unreadMessages => 'Unread messages';

  @override
  String unreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread messages',
      one: '$count unread message',
    );
    return '$_temp0';
  }

  @override
  String get theyInAnotherCall => 'They are in another call';

  @override
  String get callsOnlyForTwo => 'Calls are only for chats of two';

  @override
  String get couldNotCall => 'Could not call';

  @override
  String get couldNotCallMic => 'Could not call: allow the microphone';

  @override
  String get answeredElsewhere => 'Answered elsewhere';

  @override
  String get allowCameraForVideo => 'Allow the camera to show your video';

  @override
  String get noAnswer => 'No answer';

  @override
  String get account => 'Account';

  @override
  String get addPhoneNumber => 'Add phone number';

  @override
  String get numberWord => 'number';

  @override
  String get numberSavedEnterName => 'Number saved. Now enter your name';

  @override
  String get phoneAdded => 'Phone number added';

  @override
  String get restoreAccount => 'Restore account';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String enterCodeSentTo(String phone) {
    return 'Enter the code we sent to $phone';
  }

  @override
  String get restorePhoneHint =>
      'Enter the number you added to your account. Your name and chats will come back.';

  @override
  String get addPhoneHint =>
      'Add your number to keep your name and chats if you reinstall the app or change phone.';

  @override
  String get onlyYouSeeNumber => 'Only you can see your number.';

  @override
  String get invalidPhone => 'Invalid phone number';

  @override
  String get confirm => 'Confirm';

  @override
  String get sendCode => 'Send code';

  @override
  String get changeNumber => 'Change number';

  @override
  String resendIn(int seconds) {
    return 'Resend in $seconds s';
  }

  @override
  String get resendCode => 'Resend code';

  @override
  String get welcome => 'Welcome to SKap';

  @override
  String get onboardingText =>
      'Sign in to start. Your name and chats stay with your account, on any phone.';

  @override
  String get onboardingHeadline => 'Chats you join\nwith a six-letter code';

  @override
  String get onboardingPullHint => 'Pull the drop up';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get addGoogleAccount => 'Add a Google account';

  @override
  String get googleInUseMessage =>
      'This Google account already belongs to another SKap account. Signing in to it replaces your current account on this phone, and its chats will no longer be available here.';

  @override
  String get errUseGoogle =>
      'This email already has an SKap account. Sign in with Google';

  @override
  String get couldNotOpenChat => 'Could not open the chat';

  @override
  String get noOneHasCode => 'No one has this code. Check it and try again.';

  @override
  String get message => 'Message';

  @override
  String get chooseNewPhoto => 'Choose a new photo';

  @override
  String get couldNotRemovePhoto => 'Could not remove the photo';

  @override
  String get signOutTitle => 'Sign out?';

  @override
  String get signOutBody =>
      'Your chats stay with your account. Sign in the same way to get them back, or with another account.';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountBody =>
      'Your profile, the chats you created and every message, photo and voice message you sent will be deleted for everyone. This can\'t be undone.';

  @override
  String get couldNotDeleteAccount =>
      'Could not delete the account. Check the connection and try again.';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get report => 'Report';

  @override
  String get reportTitle => 'What\'s wrong?';

  @override
  String get reportNote =>
      'Only we see your report: the person isn\'t told. We review reports within 24 hours.';

  @override
  String get reasonSpam => 'Spam or scam';

  @override
  String get reasonHarassment => 'Harassment or bullying';

  @override
  String get reasonHate => 'Hate speech';

  @override
  String get reasonSexual => 'Sexual content';

  @override
  String get reasonViolence => 'Violence or threats';

  @override
  String get reasonSelfHarm => 'Self-harm';

  @override
  String get reasonIllegal => 'Something illegal';

  @override
  String get reasonOther => 'Something else';

  @override
  String alsoBlock(String name) {
    return 'Also block $name';
  }

  @override
  String get reportSent => 'Thanks. We\'ll review it within 24 hours.';

  @override
  String get couldNotReport => 'Could not send the report. Try again.';

  @override
  String get block => 'Block';

  @override
  String get unblock => 'Unblock';

  @override
  String blockTitle(String name) {
    return 'Block $name?';
  }

  @override
  String get blockBody =>
      'You won\'t see their messages or get their calls. They won\'t be told.';

  @override
  String blockedToast(String name) {
    return '$name is blocked';
  }

  @override
  String unblockedToast(String name) {
    return '$name is unblocked';
  }

  @override
  String get couldNotBlock => 'Could not block. Try again.';

  @override
  String get couldNotUnblock => 'Could not unblock. Try again.';

  @override
  String get blockedPeople => 'Blocked people';

  @override
  String get noBlockedPeople => 'You haven\'t blocked anyone';

  @override
  String get termsOfUse => 'Terms of use';

  @override
  String get termsLink => 'Terms of Use';

  @override
  String get privacyLink => 'Privacy Policy';

  @override
  String agreeToTerms(String terms, String privacy) {
    return 'By continuing, you agree to the $terms and the $privacy.';
  }

  @override
  String get nameSaved => 'Name saved';

  @override
  String get noNameYet => 'No name yet';

  @override
  String get yourCode => 'Your code';

  @override
  String get yourName => 'Your name';

  @override
  String get enterYourName => 'Enter your name';

  @override
  String get appearance => 'Appearance';

  @override
  String get language => 'Language';

  @override
  String get ringtone => 'Call ringtone';

  @override
  String get ringtoneSystem => 'Phone\'s ringtone';

  @override
  String get ringtoneFromPhone => 'Phone\'s ringtones';

  @override
  String get ringtoneFromFile => 'Own file';

  @override
  String get ringtoneHint =>
      'Calls from SKap ring with the melody picked here; the phone\'s other calls keep theirs.';

  @override
  String get ringtoneIosHint =>
      'On iPhone, calls from SKap ring with the ringtone set in Settings → Sounds & Haptics.';

  @override
  String get messageSound => 'Message sound';

  @override
  String get messageSoundSystem => 'Phone\'s notification sound';

  @override
  String get messageSoundFromPhone => 'Phone\'s notification sounds';

  @override
  String get messageSoundHint =>
      'New messages in SKap sound like this; other apps keep their own sounds.';

  @override
  String get messageSoundIosHint =>
      'New messages in SKap sound like this; other apps keep their own sounds. The file is cut to 30 seconds.';

  @override
  String get soundSent => 'Sound when sending';

  @override
  String get soundReceived => 'Sound of new messages';

  @override
  String get soundTyping => 'Sound when someone types';

  @override
  String get create => 'Create';

  @override
  String get enterChatName => 'Enter chat name';

  @override
  String get moveAndPinch => 'Move and pinch to fit the circle';

  @override
  String get deleteChatTitle => 'Delete chat?';

  @override
  String get leaveChatTitle => 'Leave chat?';

  @override
  String deleteChatBody(String title) {
    return '\"$title\" and all its messages will be deleted for everyone. This can\'t be undone.';
  }

  @override
  String leaveChatBody(String title) {
    return 'You will leave \"$title\". You can join again with its code.';
  }

  @override
  String get leave => 'Leave';

  @override
  String get incomingCalls => 'Incoming calls';

  @override
  String get missedCalls => 'Missed calls';

  @override
  String get callInProgress => 'Call in progress';

  @override
  String get hangUp => 'Hang up';

  @override
  String get slotAccent => 'Accent';

  @override
  String get slotAccentHint => 'Buttons, highlights, online status';

  @override
  String get slotBackground => 'Background';

  @override
  String get slotBackgroundHint => 'Behind chats and messages';

  @override
  String get slotCards => 'Cards';

  @override
  String get slotCardsHint => 'Bubbles, fields and sheets';

  @override
  String get slotMyMessages => 'My messages';

  @override
  String get slotMyMessagesHint => 'Bubbles of your own messages';

  @override
  String get slotTheirMessages => 'Their messages';

  @override
  String get slotTheirMessagesHint => 'Bubbles of the other people\'s messages';

  @override
  String get slotChatBackground => 'Background colour';

  @override
  String get slotChatBackgroundHint => 'Behind the messages in this chat';

  @override
  String get colorPaletteTitle => 'Any colour';

  @override
  String get languageSystem => 'As on the phone';

  @override
  String get edited => 'edited';

  @override
  String get owner => 'owner';

  @override
  String get noMessagesHint => 'Say hi: send the first message';

  @override
  String get noPhotosHint => 'Photos sent in this chat show up here';

  @override
  String get noVoiceHint => 'Voice messages from this chat show up here';

  @override
  String get noBlockedPeopleHint => 'People you block show up here';

  @override
  String get tryAgain => 'Try again';

  @override
  String get watchingYouTube => 'Watching YouTube';

  @override
  String get scanQr => 'Scan QR code';

  @override
  String get scanQrHint => 'Point the camera at an SKap QR code';

  @override
  String get notSinaiQr => 'That\'s not an SKap code';

  @override
  String get ownQrCode => 'That\'s your own code';

  @override
  String get noCameraForQr =>
      'No access to the camera. Allow it in the phone\'s settings.';

  @override
  String get qrCode => 'QR code';

  @override
  String get todoList => 'To-do list';

  @override
  String get todoHint => 'New item';

  @override
  String get todoTitle => 'Title (optional)';

  @override
  String get todoEmpty => 'Nothing here yet';

  @override
  String get todoFailed => 'Couldn\'t update the list';

  @override
  String get pin => 'Pin';

  @override
  String get unpin => 'Unpin';

  @override
  String get pinFailed => 'Couldn\'t change the pinned message';

  @override
  String get pinned => 'Pinned';

  @override
  String get pinnedEmpty => 'No pinned messages yet';

  @override
  String get poll => 'Poll';

  @override
  String get pollQuestion => 'Question';

  @override
  String pollOption(int n) {
    return 'Option $n';
  }

  @override
  String get pollStart => 'Start';

  @override
  String get pollNew => 'New poll';

  @override
  String get pollEnd => 'End poll';

  @override
  String pollVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count votes',
      one: '1 vote',
      zero: 'No votes yet',
    );
    return '$_temp0';
  }

  @override
  String get pollFailed => 'Couldn\'t update the poll';

  @override
  String get pollNeedsMore => 'Write a question and at least two options';

  @override
  String get alarmMenu => 'Timer & alarm';

  @override
  String get timer => 'Timer';

  @override
  String get alarm => 'Alarm';

  @override
  String get alarmLabelHint => 'Label (optional)';

  @override
  String get alarmStart => 'Start';

  @override
  String get alarmCancel => 'Cancel';

  @override
  String get alarmClear => 'Take down';

  @override
  String get alarmPickTime => 'Pick a time';

  @override
  String alarmIn(String time) {
    return 'in $time';
  }

  @override
  String alarmRang(String time) {
    return 'Rang at $time';
  }

  @override
  String get alarmTimeUp => 'Time\'s up!';

  @override
  String get alarmStop => 'Turn off';

  @override
  String get alarmOpenChat => 'Open chat';

  @override
  String get alarmFailed => 'Couldn\'t set the alarm';

  @override
  String get folderMain => 'Main';

  @override
  String get newFolder => 'New folder';

  @override
  String get folderName => 'Folder name';

  @override
  String get folderChats => 'Chats in the folder';

  @override
  String get moveToFolder => 'Move to folder';

  @override
  String get deleteFolder => 'Delete the folder?';

  @override
  String get deleteFolderMessage => 'Its chats go back to the main list.';

  @override
  String get folderFailed => 'Couldn\'t save the folder';

  @override
  String get folderEmpty => 'Nothing here yet';

  @override
  String get folderEmptyHint =>
      'Hold a chat in the main list and pick this folder';

  @override
  String get allInFolders => 'Every chat is in a folder';

  @override
  String get attachPdf => 'PDF file';

  @override
  String get fileTooBig => 'The file is over 5 MB';

  @override
  String get sendingFile => 'Sending the file…';

  @override
  String get couldNotSendFile => 'Couldn\'t send the file';

  @override
  String get couldNotOpenFile => 'Couldn\'t open the file';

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
  String get attachPhotos => 'Photos';

  @override
  String get cameraUnavailable => 'Camera unavailable';

  @override
  String get reactionStyle => 'Reactions';

  @override
  String get reactionStyleHint =>
      'How reactions look in this chat. Only for you.';

  @override
  String get reactionsBackdrop => 'Fill the message';

  @override
  String get reactionsChips => 'Under the message';

  @override
  String get battleship => 'Battleship';

  @override
  String get seaPlaceShips => 'Place your ships';

  @override
  String get seaShuffle => 'Shuffle';

  @override
  String get seaReady => 'Ready';

  @override
  String get seaOpponentPlacing => 'Opponent is placing ships';

  @override
  String get seaMyField => 'My field';

  @override
  String get seaTheirField => 'Opponent';

  @override
  String get blotTitle => 'Bazar Blot';

  @override
  String get blotUs => 'We';

  @override
  String get blotThem => 'They';

  @override
  String blotGoal(int points) {
    return 'to $points';
  }

  @override
  String get blotContra => 'Contra';

  @override
  String get blotPass => 'Pass';

  @override
  String get blotBid => 'Bid';

  @override
  String get blotYourBid => 'Your bid';

  @override
  String get blotCurrentBid => 'Current bid';

  @override
  String get blotNoBidYet => 'No bids yet';

  @override
  String get blotCapot => 'Capot';

  @override
  String get blotNoTrump => 'NT';

  @override
  String get blotYourTurn => 'Your turn';

  @override
  String blotFollowSuit(String suit) {
    return 'follow $suit';
  }

  @override
  String blotTrickTo(String name) {
    return '$name takes the trick';
  }

  @override
  String get blotLastTrick => 'Last trick';

  @override
  String get blotTricks => 'Tricks';

  @override
  String get blotTableColors => 'Table colours';

  @override
  String get blotPaletteTiffany => 'Tiffany';

  @override
  String get blotPaletteFelt => 'Felt';

  @override
  String get blotPaletteNight => 'Night';

  @override
  String get blotNewDeal => 'New deal';

  @override
  String blotBidding(int n) {
    return 'Bidding · deal $n';
  }

  @override
  String get blotYourCall => 'Your call';

  @override
  String get blotPartner => 'partner';

  @override
  String get blotPhraseNice => 'Nice!';

  @override
  String get blotPhraseGo => 'Come on!';

  @override
  String get blotPhraseOops => 'Oh no…';

  @override
  String get blotPhraseThink => 'Think!';

  @override
  String get blotBidLess => 'Lower';

  @override
  String get blotBidMore => 'Higher';

  @override
  String get blotSpades => 'Spades';

  @override
  String get blotHearts => 'Hearts';

  @override
  String get blotDiamonds => 'Diamonds';

  @override
  String get blotClubs => 'Clubs';

  @override
  String get blotSettings => 'Game settings';

  @override
  String get blotRecontra => 'Recontra';

  @override
  String get blotCapotShort => 'CP';

  @override
  String get blotCards => 'Cards';

  @override
  String get blotDeckEnglish => 'English';

  @override
  String get blotDeckFrench => 'French';

  @override
  String get blotDeckSimple => 'Simple';

  @override
  String get blotTerz => 'Terz';

  @override
  String get blotFour => 'Four of a kind';

  @override
  String get blotBlot => 'Belote';

  @override
  String get blotDealMade => 'Bid made';

  @override
  String get blotDealFailed => 'Bid lost';

  @override
  String get blotScoreBid => 'Bid';

  @override
  String get blotScorePoints => 'Points';

  @override
  String get blotScoreTotal => 'Total';

  @override
  String get blotGameOver => 'Game over';

  @override
  String get blotNewGame => 'New game';

  @override
  String get blotAllPassed => 'All passed';

  @override
  String get blotAnnounce => 'Announce:';

  @override
  String get blotPickSeat => 'Tap a free seat';

  @override
  String get blotInProgress => 'Blot is on';

  @override
  String get blotOpenTable => 'Open the table';

  @override
  String get blotReady => 'Ready';

  @override
  String get blotJoin => 'Join';

  @override
  String get blotRandomHint => 'Places will be drawn at random';

  @override
  String blotReadyCount(int n) {
    return 'Ready: $n of 4';
  }

  @override
  String get blotSeatsPick => 'Pick places';

  @override
  String get blotSeatsRandom => 'Random places';

  @override
  String get blotDeclare => 'Announce';

  @override
  String get blotNoDeclare => 'Don\'t announce';

  @override
  String get blotEnded => 'Game ended';

  @override
  String blotYouHave(String combos) {
    return 'You have: $combos';
  }

  @override
  String get removedFromChat => 'The owner removed you from this chat';

  @override
  String removedCaps(int count) {
    return 'REMOVED · $count';
  }

  @override
  String get letBack => 'Let back in';

  @override
  String letBackDone(String name) {
    return '$name can join again with the code';
  }

  @override
  String get couldNotLetBack => 'Could not let them back in';

  @override
  String get accountBanned => 'This account was blocked for breaking the rules';

  @override
  String get tryAgainInMinute => 'Try again in a minute';

  @override
  String get notifications => 'Notifications';

  @override
  String get unmute => 'Unmute';

  @override
  String get muteFor1Hour => 'For 1 hour';

  @override
  String get muteFor8Hours => 'For 8 hours';

  @override
  String get muteFor1Week => 'For 1 week';

  @override
  String get muteForever => 'Always';

  @override
  String get notificationsOn => 'On';

  @override
  String mutedUntil(String time) {
    return 'Off until $time';
  }

  @override
  String get mutedForever => 'Off';

  @override
  String get mutedChat => 'Muted';

  @override
  String get couldNotMute => 'Couldn\'t change notifications';

  @override
  String get pinnedChat => 'Pinned';

  @override
  String get tooManyPinned => 'You can pin up to 5 chats';

  @override
  String get couldNotPinChat => 'Couldn\'t pin the chat';

  @override
  String get attachFile => 'File';

  @override
  String get shareTo => 'Send to…';

  @override
  String sentTo(String title) {
    return 'Sent to $title';
  }

  @override
  String get couldNotShare => 'Couldn\'t send it';

  @override
  String get select => 'Select';

  @override
  String selectedCount(int count) {
    return 'Selected: $count';
  }

  @override
  String get deleteForMe => 'Delete for me';

  @override
  String get deleteForEveryone => 'Delete for everyone';

  @override
  String deleteMessagesTitle(int count) {
    return 'Delete messages: $count?';
  }

  @override
  String get deleteForMeBody => 'It will disappear only for you.';

  @override
  String get markAsRead => 'Mark as read';

  @override
  String get admin => 'admin';

  @override
  String get makeAdmin => 'Make admin';

  @override
  String get removeAdmin => 'Remove admin rights';

  @override
  String get removeFromChat => 'Remove from chat';

  @override
  String get couldNotChangeAdmin => 'Couldn\'t change admins';

  @override
  String get groupDescription => 'Description';

  @override
  String get addDescription => 'Add a description';

  @override
  String get couldNotSaveDescription => 'Couldn\'t save the description';

  @override
  String get muteChat => 'Mute';

  @override
  String get aboutYou => 'About you';

  @override
  String get aboutHint => 'A few words about yourself';

  @override
  String get aboutSaved => 'Saved';

  @override
  String get couldNotSaveAbout => 'Couldn\'t save it';

  @override
  String get chatSettings => 'Chat settings';

  @override
  String get gameInProgress => 'Two others are already playing a game here';

  @override
  String get callAction => 'Call';

  @override
  String get videoAction => 'Video';

  @override
  String get sharedMedia => 'Photos, voice & files';

  @override
  String groupsTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You\'re in $count groups together',
      one: 'You\'re in 1 group together',
    );
    return '$_temp0';
  }

  @override
  String get liveTyping => 'Live typing';

  @override
  String get liveTypingHint =>
      'In direct chats you see what the other person types, and they see what you type, if they turned this on too. Off: neither of you sees the other\'s text, only “typing…”.';

  @override
  String get liveTypingNotice =>
      'Live typing is on: in direct chats the other person sees your text as you type, if they have it on too. You can turn it off in Profile.';

  @override
  String get shareMyCode => 'Share my code';

  @override
  String get tipPullNotch => 'Pull down: games, YouTube and more';

  @override
  String get tipSwipeReply => 'Swipe a message to the right to reply to it';

  @override
  String get tipDoubleTapLike => 'Double-tap a message to like it';

  @override
  String get tipHoldMenu => 'Hold a message to copy, forward, pin or delete it';

  @override
  String tipOf(int index, int count) {
    return 'Tip $index of $count';
  }

  @override
  String get gotIt => 'Got it';

  @override
  String get profileSectionYou => 'You';

  @override
  String get privacy => 'Privacy';

  @override
  String get chatIsCodeTitle => 'A chat is a six-letter code';

  @override
  String get chatIsCodeBody =>
      'Got a code from a friend? Enter it to join. Give yours to others so they can message you.';

  @override
  String get enterChatCode => 'Enter a code';

  @override
  String get joinGroupHint => 'Members will see your name and photo';

  @override
  String get codeFieldLabel => 'Chat or profile code';

  @override
  String get codeFieldHint => 'Code';

  @override
  String get codeKindsHint => '6 characters: a group. 8: a person\'s profile';

  @override
  String get alreadyMember => 'You\'re already in this chat';

  @override
  String get groupLabel => 'Group';

  @override
  String get whoCanJoin => 'Who can join';

  @override
  String get privateGroup => 'Private group';

  @override
  String get privateGroupHint =>
      'Only people you or an admin accept can join and read the messages';

  @override
  String get openGroupHint =>
      'Anyone with the code can read the messages and join';

  @override
  String get privateGroupGuestHint =>
      'This group is private. Ask to join to see its messages';

  @override
  String get askToJoinHint => 'The owner or an admin will see your request';

  @override
  String get joinRequestSentHint =>
      'Request sent. You\'ll be notified when you\'re let in';

  @override
  String get joinRequestDeclinedHint =>
      'Your request was declined. You can ask again in a day';

  @override
  String get cancelJoinRequest => 'Request sent · Cancel';

  @override
  String get requestToJoin => 'Request to join';

  @override
  String get joinRequests => 'Join requests';

  @override
  String get noJoinRequests => 'No requests';

  @override
  String joinRequestsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waiting',
      one: '$count waiting',
    );
    return '$_temp0';
  }

  @override
  String joinRequestAccepted(String name) {
    return '$name is in the group now';
  }

  @override
  String get pinChat => 'Pin to top';

  @override
  String get unpinChat => 'Unpin';

  @override
  String get hideChat => 'Hide chat';

  @override
  String get unhideChat => 'Show in list';

  @override
  String get hideChatTitle => 'Hide chat';

  @override
  String get hideChatExplain =>
      'Think of a password or a secret word. The chat leaves your list, folders and notifications; to find it, type the word in the chats search. The other people won\'t know.';

  @override
  String get secretWordHint => 'Secret word';

  @override
  String get chatHidden =>
      'Chat hidden. Type your word in the search to find it';

  @override
  String get chatUnhidden => 'The chat is back in your list';

  @override
  String get couldNotHideChat => 'Couldn\'t change the chat';

  @override
  String get hiddenChat => 'Hidden';

  @override
  String get hiddenChatHint =>
      'Shown only when its secret word is typed in the chats search';

  @override
  String get searchYoutube => 'Search YouTube';

  @override
  String get searchYoutubeHint =>
      'Type what to find and press Search on the keyboard';

  @override
  String get continueOnYoutube => 'Continuing on YouTube';

  @override
  String get openYoutube => 'Open YouTube';

  @override
  String get videoOnlyOnYoutube => 'This video can only be watched on YouTube';

  @override
  String get liveNow => 'LIVE';

  @override
  String get youtubeSite => 'YouTube';
}
