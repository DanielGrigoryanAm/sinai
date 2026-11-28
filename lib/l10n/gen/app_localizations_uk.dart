// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get cancel => 'Скасувати';

  @override
  String get save => 'Зберегти';

  @override
  String get delete => 'Видалити';

  @override
  String get close => 'Закрити';

  @override
  String get back => 'Назад';

  @override
  String get clear => 'Очистити';

  @override
  String get paste => 'Вставити';

  @override
  String get reset => 'Скинути';

  @override
  String get copy => 'Копіювати';

  @override
  String get copied => 'Скопійовано';

  @override
  String get share => 'Поділитися';

  @override
  String get edit => 'Змінити';

  @override
  String get done => 'Готово';

  @override
  String get remove => 'Видалити';

  @override
  String get signIn => 'Увійти';

  @override
  String get signOut => 'Вийти';

  @override
  String get accept => 'Прийняти';

  @override
  String get decline => 'Відхилити';

  @override
  String get search => 'Пошук';

  @override
  String get noConnection => 'Немає з\'єднання';

  @override
  String get someone => 'Хтось';

  @override
  String get you => 'Ви';

  @override
  String get online => 'у мережі';

  @override
  String get noName => 'Без імені';

  @override
  String get today => 'Сьогодні';

  @override
  String get yesterday => 'Учора';

  @override
  String get photo => 'Фото';

  @override
  String get voiceMessage => 'Голосове повідомлення';

  @override
  String get call => 'Дзвінок';

  @override
  String get videoCall => 'Відеодзвінок';

  @override
  String get sending => 'Надсилання…';

  @override
  String get chatCodeCaps => 'КОД ЧАТУ';

  @override
  String get chatColors => 'Кольори чату';

  @override
  String get appColors => 'Кольори застосунку';

  @override
  String get noMessagesYet => 'Повідомлень поки немає';

  @override
  String get newChat => 'Новий чат';

  @override
  String get newMessage => 'Нове повідомлення';

  @override
  String get createChat => 'Створити чат';

  @override
  String get chatName => 'Назва чату';

  @override
  String get profile => 'Профіль';

  @override
  String get removePhoto => 'Видалити фото';

  @override
  String get couldNotChangePhoto => 'Не вдалося змінити фото';

  @override
  String get yourTurn => 'Ваш хід';

  @override
  String get theirTurn => 'Хід суперника';

  @override
  String get waitingForPlayer => 'Чекаємо на другого гравця';

  @override
  String get watching => 'Ви спостерігаєте';

  @override
  String get draw => 'Нічия';

  @override
  String get youWon => 'Ви перемогли! 🎉';

  @override
  String get youLost => 'Ви програли';

  @override
  String get ticTacToe => 'Хрестики-нулики';

  @override
  String get pause => 'Пауза';

  @override
  String get play => 'Відтворити';

  @override
  String get callEnded => 'Дзвінок завершено';

  @override
  String get couldNotConnect => 'Не вдалося з\'єднатися';

  @override
  String get connectionLost => 'Зв\'язок втрачено';

  @override
  String get declined => 'Відхилено';

  @override
  String get canceled => 'Скасовано';

  @override
  String get alreadyInCall => 'Ви вже в дзвінку';

  @override
  String typingName(String name) {
    return '$name друкує…';
  }

  @override
  String get allowPhotosToSave =>
      'Дозвольте доступ до фото, щоб зберігати зображення';

  @override
  String get couldNotSavePhoto => 'Не вдалося зберегти фото';

  @override
  String get chatNotFoundGeneric => 'Чат не знайдено';

  @override
  String get waitStillSending => 'Зачекайте, повідомлення ще надсилається';

  @override
  String get googleNotSetUp =>
      'Вхід через Google для цього застосунку ще не налаштовано';

  @override
  String get switchAccountTitle => 'Змінити акаунт?';

  @override
  String switchAccountMessage(String what) {
    return 'Цей $what вже належить іншому акаунту Sinai. Вхід у нього замінить ваш поточний акаунт на цьому телефоні, і його чати тут більше не будуть доступні.';
  }

  @override
  String get couldNotSignIn => 'Не вдалося увійти. Перевірте інтернет';

  @override
  String get newVersionAvailable => 'Доступна нова версія';

  @override
  String get update => 'Оновити';

  @override
  String get updateRequired => 'Потрібне оновлення';

  @override
  String get versionNoLongerWorks =>
      'Ця версія Sinai більше не працює. Оновіть застосунок, щоб продовжити спілкування.';

  @override
  String get previewHi => 'Привіт! Як справи?';

  @override
  String get previewGreat => 'Чудово, дякую! 😊';

  @override
  String get googleDidNotConfirm => 'Google не підтвердив акаунт';

  @override
  String get couldNotSendCode => 'Не вдалося надіслати код';

  @override
  String get notSignedIn => 'Ви не ввійшли';

  @override
  String get errInvalidPhone => 'Неправильний номер телефону';

  @override
  String get errWrongCode => 'Неправильний код';

  @override
  String get errCodeExpired => 'Термін дії коду минув. Надішліть новий';

  @override
  String get errTooManyAttempts => 'Забагато спроб. Спробуйте пізніше';

  @override
  String get errSmsLimit => 'Ліміт SMS вичерпано. Спробуйте пізніше';

  @override
  String get errNoInternet => 'Немає підключення до інтернету';

  @override
  String get errSignInNotEnabled =>
      'Цей спосіб входу для застосунку ще не ввімкнено';

  @override
  String get errAccountDisabled => 'Цей акаунт вимкнено';

  @override
  String get errAlreadyLinked => 'Вже додано до вашого акаунта';

  @override
  String get errSomethingWrong => 'Щось пішло не так';

  @override
  String forwardingTo(String title) {
    return 'Пересилаємо в «$title»…';
  }

  @override
  String forwardedTo(String title) {
    return 'Переслано в «$title»';
  }

  @override
  String get couldNotForward => 'Не вдалося переслати';

  @override
  String get forwardTo => 'Переслати в';

  @override
  String get checkmateWon => 'Мат — ви перемогли! 🎉';

  @override
  String get checkmateLost => 'Мат — ви програли';

  @override
  String get checkYourTurn => 'Шах! Ваш хід';

  @override
  String get promoteTo => 'Перетворити на';

  @override
  String get keepTaking => 'Бийте далі';

  @override
  String get releaseToStart => 'Відпустіть, щоб почати';

  @override
  String get pullToStartGame => 'Потягніть, щоб почати гру';

  @override
  String get originalDeleted => 'Початкове повідомлення видалено';

  @override
  String get couldNotLoadOriginal =>
      'Не вдалося завантажити початкове повідомлення';

  @override
  String get couldNotFindOriginal => 'Не вдалося знайти початкове повідомлення';

  @override
  String get deleteMessageTitle => 'Видалити повідомлення?';

  @override
  String get deleteMessageBody => 'Його буде видалено для всіх у цьому чаті.';

  @override
  String get chat => 'Чат';

  @override
  String get latestMessages => 'Останні повідомлення';

  @override
  String get typing => 'друкує…';

  @override
  String peopleTyping(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count людини друкують…',
      many: '$count людей друкують…',
      few: '$count людини друкують…',
      one: '$count людина друкує…',
    );
    return '$_temp0';
  }

  @override
  String get onlyYou => 'тільки ви';

  @override
  String membersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count учасника',
      many: '$count учасників',
      few: '$count учасники',
      one: '$count учасник',
    );
    return '$_temp0';
  }

  @override
  String membersOnline(String members, int online) {
    return '$members, $online у мережі';
  }

  @override
  String get lastSeenJustNow => 'був(ла) щойно';

  @override
  String lastSeenMinutes(int minutes) {
    return 'був(ла) $minutes хв тому';
  }

  @override
  String lastSeenToday(String time) {
    return 'був(ла) сьогодні о $time';
  }

  @override
  String lastSeenYesterday(String time) {
    return 'був(ла) учора о $time';
  }

  @override
  String lastSeenOn(String date) {
    return 'був(ла) $date';
  }

  @override
  String get copyYoutubeFirst => 'Спершу скопіюйте посилання на YouTube';

  @override
  String get couldNotStartVideo => 'Не вдалося запустити відео';

  @override
  String get tapToPasteYoutube =>
      'Торкніться, щоб вставити посилання на YouTube';

  @override
  String get exitFullScreen => 'Вийти з повноекранного режиму';

  @override
  String get stopWatching => 'Завершити перегляд';

  @override
  String get tapToJoin => 'Торкніться, щоб приєднатися';

  @override
  String get restart => 'Заново';

  @override
  String get openingFullScreen => 'Відкриваємо на весь екран…';

  @override
  String get pullForFullScreen => 'Потягніть униз для повного екрана';

  @override
  String get reply => 'Відповісти';

  @override
  String get forward => 'Переслати';

  @override
  String get moreReactions => 'Інші реакції';

  @override
  String get games => 'Ігри';

  @override
  String get chess => 'Шахи';

  @override
  String get checkers => 'Шашки';

  @override
  String get seen => 'Прочитано';

  @override
  String get sent => 'Надіслано';

  @override
  String forwardedFrom(String name) {
    return 'Переслано від $name';
  }

  @override
  String get callOutgoing => 'Вихідний дзвінок';

  @override
  String get callIncoming => 'Вхідний дзвінок';

  @override
  String get callDeclined => 'Відхилений дзвінок';

  @override
  String get callCancelled => 'Скасований дзвінок';

  @override
  String get callMissed => 'Пропущений дзвінок';

  @override
  String get videoOutgoing => 'Вихідний відеодзвінок';

  @override
  String get videoIncoming => 'Вхідний відеодзвінок';

  @override
  String get videoDeclined => 'Відхилений відеодзвінок';

  @override
  String get videoCancelled => 'Скасований відеодзвінок';

  @override
  String get videoMissed => 'Пропущений відеодзвінок';

  @override
  String get couldNotPlayVoice => 'Не вдалося відтворити голосове';

  @override
  String get watchTogether => 'Дивитися разом';

  @override
  String get pickSlotThenEmoji => 'Виберіть місце, потім емодзі';

  @override
  String get quickReactions => 'Швидкі реакції';

  @override
  String get savedToGallery => 'Збережено в галерею';

  @override
  String get notEnoughSpace => 'Недостатньо місця';

  @override
  String get saveToGallery => 'Зберегти в галерею';

  @override
  String removeMemberTitle(String name) {
    return 'Видалити $name?';
  }

  @override
  String get removeMemberBody =>
      'Учасник втратить доступ до чату. Він зможе знову приєднатися за кодом.';

  @override
  String get couldNotRemoveMember => 'Не вдалося видалити учасника';

  @override
  String get couldNotRenameChat => 'Не вдалося перейменувати чат';

  @override
  String get changeChatPhoto => 'Змінити фото чату';

  @override
  String get renameChat => 'Перейменувати чат';

  @override
  String get copyCode => 'Копіювати код';

  @override
  String get photosAndVoice => 'Фото й голосові';

  @override
  String membersCaps(int count) {
    return 'УЧАСНИКИ · $count';
  }

  @override
  String get deleteChat => 'Видалити чат';

  @override
  String get leaveChat => 'Вийти з чату';

  @override
  String get member => 'Учасник';

  @override
  String nameYou(String name) {
    return '$name (ви)';
  }

  @override
  String removeName(String name) {
    return 'Видалити $name';
  }

  @override
  String shareChatText(String name, String code) {
    return 'Приєднуйся до мого чату «$name» у Sinai. Код чату: $code';
  }

  @override
  String get chatReady => 'Ваш чат готовий';

  @override
  String get shareCodeToInvite => 'Поділіться кодом, щоб запросити інших';

  @override
  String get enterChat => 'Увійти в чат';

  @override
  String get searchMessages => 'Пошук повідомлень';

  @override
  String get couldNotSearch => 'Не вдалося виконати пошук';

  @override
  String get checkInternetTryAgain => 'Перевірте інтернет і спробуйте знову';

  @override
  String get searchThisChat => 'Пошук у чаті';

  @override
  String get findByWord => 'Знайдіть будь-яке повідомлення за словом із нього';

  @override
  String get nothingFound => 'Нічого не знайдено';

  @override
  String get tryAnotherWord => 'Спробуйте інше слово';

  @override
  String get userNotAuthenticated => 'Ви не ввійшли в акаунт';

  @override
  String get failedSaveName => 'Не вдалося зберегти ім\'я';

  @override
  String get failedCreateChat => 'Не вдалося створити чат';

  @override
  String get failedSendPhoto => 'Не вдалося надіслати фото';

  @override
  String get failedSendVoice => 'Не вдалося надіслати голосове';

  @override
  String get media => 'Медіа';

  @override
  String get photos => 'Фото';

  @override
  String get voice => 'Голосові';

  @override
  String get noPhotosYet => 'Фото поки немає';

  @override
  String get noVoiceYet => 'Голосових поки немає';

  @override
  String get couldNotLoad => 'Не вдалося завантажити';

  @override
  String get ringing => 'Виклик…';

  @override
  String get connecting => 'З\'єднання…';

  @override
  String get reconnecting => 'Перепідключення…';

  @override
  String get mute => 'Мікрофон';

  @override
  String get camera => 'Камера';

  @override
  String get flip => 'Повернути';

  @override
  String get speaker => 'Динамік';

  @override
  String get end => 'Завершити';

  @override
  String get allowMicForVoice =>
      'Дозвольте доступ до мікрофона, щоб записувати голосові';

  @override
  String get couldNotStartRecording => 'Не вдалося почати запис';

  @override
  String get couldNotSaveRecording => 'Не вдалося зберегти запис';

  @override
  String get chooseFromGallery => 'Вибрати з галереї';

  @override
  String get takePhoto => 'Зробити фото';

  @override
  String get upTo10Photos => 'Не більше 10 фото за раз';

  @override
  String get couldNotOpenPhoto => 'Не вдалося відкрити фото';

  @override
  String replyTo(String name) {
    return 'Відповідь: $name';
  }

  @override
  String get editMessage => 'Редагування';

  @override
  String get addCaption => 'Додайте підпис...';

  @override
  String get messageHint => 'Повідомлення...';

  @override
  String get attachPhoto => 'Прикріпити фото';

  @override
  String get send => 'Надіслати';

  @override
  String get recordVoice => 'Записати голосове';

  @override
  String get cancelRecording => 'Скасувати запис';

  @override
  String get recording => 'Запис…';

  @override
  String get sendVoice => 'Надіслати голосове';

  @override
  String get joinChat => 'Приєднатися до чату';

  @override
  String get joinChatCaption =>
      'Попросіть когось із чату його код із 6 символів.';

  @override
  String get join => 'Увійти';

  @override
  String get chatCode => 'Код чату';

  @override
  String get orMakeYourOwn => 'Або створіть свій';

  @override
  String get makeOwnCaption =>
      'Ви отримаєте код, яким поділитеся з тими, кого хочете запросити.';

  @override
  String get tapAgainToExit => 'Натисніть ще раз, щоб вийти.';

  @override
  String get messages => 'Повідомлення';

  @override
  String get searchChats => 'Пошук чатів...';

  @override
  String get noChatsYet => 'Чатів поки немає';

  @override
  String get noChatsHint => 'Натисніть +, щоб почати чат або написати комусь';

  @override
  String get refresh => 'Оновити';

  @override
  String get noChatsFound => 'Чатів не знайдено';

  @override
  String get tryDifferentName => 'Спробуйте іншу назву або код';

  @override
  String get draftLabel => 'Чернетка: ';

  @override
  String get unreadMessages => 'Непрочитані повідомлення';

  @override
  String unreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count непрочитаного повідомлення',
      many: '$count непрочитаних повідомлень',
      few: '$count непрочитані повідомлення',
      one: '$count непрочитане повідомлення',
    );
    return '$_temp0';
  }

  @override
  String get theyInAnotherCall => 'Співрозмовник уже в іншому дзвінку';

  @override
  String get callsOnlyForTwo => 'Дзвінки є лише в чатах на двох';

  @override
  String get couldNotCall => 'Не вдалося зателефонувати';

  @override
  String get couldNotCallMic => 'Не вдалося зателефонувати: дозвольте мікрофон';

  @override
  String get answeredElsewhere => 'Прийнято на іншому пристрої';

  @override
  String get allowCameraForVideo => 'Дозвольте камеру, щоб показувати відео';

  @override
  String get noAnswer => 'Немає відповіді';

  @override
  String get account => 'Акаунт';

  @override
  String get accountCaption =>
      'Через це ви входите. Після перевстановлення або на новому телефоні так повернуться ваше ім\'я та чати. Бачите лише ви.';

  @override
  String get addPhoneNumber => 'Додати номер телефону';

  @override
  String get numberWord => 'номер';

  @override
  String get numberSavedEnterName => 'Номер збережено. Тепер введіть ім\'я';

  @override
  String get phoneAdded => 'Номер телефону додано';

  @override
  String get restoreAccount => 'Відновити акаунт';

  @override
  String get phoneNumber => 'Номер телефону';

  @override
  String enterCodeSentTo(String phone) {
    return 'Введіть код, який ми надіслали на $phone';
  }

  @override
  String get restorePhoneHint =>
      'Введіть номер, який ви додали до акаунта. Ваше ім\'я та чати повернуться.';

  @override
  String get addPhoneHint =>
      'Додайте номер, щоб зберегти ім\'я та чати після перевстановлення чи зміни телефону.';

  @override
  String get onlyYouSeeNumber => 'Ваш номер бачите лише ви.';

  @override
  String get invalidPhone => 'Неправильний номер телефону';

  @override
  String get confirm => 'Підтвердити';

  @override
  String get sendCode => 'Надіслати код';

  @override
  String get changeNumber => 'Змінити номер';

  @override
  String resendIn(int seconds) {
    return 'Повторно через $seconds с';
  }

  @override
  String get resendCode => 'Надіслати код ще раз';

  @override
  String get welcome => 'Ласкаво просимо до Sinai';

  @override
  String get onboardingText =>
      'Увійдіть, щоб почати. Ім\'я та чати зберігаються у вашому акаунті — на будь-якому телефоні.';

  @override
  String get continueWithGoogle => 'Продовжити з Google';

  @override
  String get couldNotOpenChat => 'Не вдалося відкрити чат';

  @override
  String get messageSomeone => 'Написати комусь';

  @override
  String get messageSomeoneCaption =>
      'Попросіть у людини її код. Він є в її профілі.';

  @override
  String get theirCode => 'Код людини';

  @override
  String get noOneHasCode =>
      'Ні в кого немає такого коду. Перевірте й спробуйте знову.';

  @override
  String get thisIsYou => 'Це ви';

  @override
  String get message => 'Написати';

  @override
  String get chooseNewPhoto => 'Вибрати нове фото';

  @override
  String get couldNotRemovePhoto => 'Не вдалося видалити фото';

  @override
  String get signOutTitle => 'Вийти?';

  @override
  String get signOutBody =>
      'Ваші чати залишаться в акаунті. Увійдіть із тим самим акаунтом Google, щоб повернути їх, або з іншим.';

  @override
  String get nameSaved => 'Ім\'я збережено';

  @override
  String get noNameYet => 'Ім\'я не вказано';

  @override
  String get yourCode => 'Ваш код';

  @override
  String get yourCodeCaption =>
      'За цим кодом вам пишуть. Поділіться ним із тими, з ким хочете спілкуватися.';

  @override
  String get yourName => 'Ваше ім\'я';

  @override
  String get enterYourName => 'Введіть ім\'я';

  @override
  String get yourNameCaption =>
      'Це ім\'я видно біля ваших нових повідомлень. У вже надісланих залишиться старе.';

  @override
  String get appearance => 'Оформлення';

  @override
  String get appearanceCaption =>
      'Кольори та мова всього застосунку. У кожного чату можуть бути свої кольори повідомлень: чат → Кольори чату.';

  @override
  String get language => 'Мова';

  @override
  String get chatNameCaption =>
      'Її бачать усі в чаті. Її можна змінити пізніше.';

  @override
  String get create => 'Створити';

  @override
  String get enterChatName => 'Введіть назву чату';

  @override
  String get moveAndPinch => 'Рухайте й масштабуйте, щоб вписати в коло';

  @override
  String get deleteChatTitle => 'Видалити чат?';

  @override
  String get leaveChatTitle => 'Вийти з чату?';

  @override
  String deleteChatBody(String title) {
    return '«$title» і всі його повідомлення буде видалено для всіх. Це не можна скасувати.';
  }

  @override
  String leaveChatBody(String title) {
    return 'Ви вийдете з «$title». Повернутися можна за кодом чату.';
  }

  @override
  String get leave => 'Вийти';

  @override
  String get incomingCalls => 'Вхідні дзвінки';

  @override
  String get missedCalls => 'Пропущені дзвінки';

  @override
  String get callInProgress => 'Триває дзвінок';

  @override
  String get hangUp => 'Завершити';

  @override
  String get slotAccent => 'Акцент';

  @override
  String get slotAccentHint => 'Кнопки, виділення, статус «у мережі»';

  @override
  String get slotBackground => 'Фон';

  @override
  String get slotBackgroundHint => 'Під чатами й повідомленнями';

  @override
  String get slotCards => 'Картки';

  @override
  String get slotCardsHint => 'Бульбашки, поля й панелі';

  @override
  String get slotMyMessages => 'Мої повідомлення';

  @override
  String get slotMyMessagesHint => 'Бульбашки ваших повідомлень';

  @override
  String get slotText => 'Текст';

  @override
  String get slotTextHint => 'Текст повідомлень і заголовки в цьому чаті';

  @override
  String get languageSystem => 'Як на телефоні';

  @override
  String get languageCaption =>
      'Мова застосунку. Повідомлення не перекладаються.';

  @override
  String get edited => 'змінено';

  @override
  String get owner => 'власник';
}
