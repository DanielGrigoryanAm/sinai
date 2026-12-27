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
  String get chatWallpaper => 'Візерунок фону';

  @override
  String get chatWallpaperHint =>
      'Візерунок поверх фону чату. Оберіть готовий або створіть свій зі смайликів: впишіть смайлики й натисніть «Згенерувати».';

  @override
  String get wallpaperEmojiHint => 'Впишіть смайлики, наприклад 🐱🌙⭐';

  @override
  String get wallpaperGenerate => 'Згенерувати';

  @override
  String get wallpaperNeedEmoji => 'Додайте хоча б один смайлик';

  @override
  String get appColors => 'Кольори застосунку';

  @override
  String get glassDesign => 'Скляний дизайн';

  @override
  String get glassDesignHint =>
      'Вимкнено: звичайні білі панелі без розмиття. Спробуйте, якщо застосунок гальмує.';

  @override
  String get colorSets => 'Набори кольорів';

  @override
  String get colorSetsHint =>
      'Натисніть на кружечок, щоб змінити акцент, фон і картки одразу. Останній — свої кольори.';

  @override
  String get colorSetsCustomHint =>
      'Свої кольори: виберіть кожен нижче або натисніть на набір.';

  @override
  String get noMessagesYet => 'Повідомлень поки немає';

  @override
  String get newChat => 'Новий чат';

  @override
  String get newGroup => 'Нова група';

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
    return 'Цей $what вже належить іншому акаунту SKap. Вхід у нього замінить ваш поточний акаунт на цьому телефоні, і його чати тут більше не будуть доступні.';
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
      'Ця версія SKap більше не працює. Оновіть застосунок, щоб продовжити спілкування.';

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
  String get back10Seconds => 'Назад на 10 секунд';

  @override
  String get forward10Seconds => 'Уперед на 10 секунд';

  @override
  String get playbackSpeed => 'Швидкість відтворення';

  @override
  String get subtitles => 'Субтитри';

  @override
  String get noSubtitles => 'Це відео не має субтитрів';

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
      'Учасник втратить доступ до чату й не зможе знову приєднатися за кодом, доки ви його не повернете.';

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
  String sharePersonText(String link) {
    return 'Напиши мені в SKap: $link';
  }

  @override
  String shareChatText(String name, String link) {
    return 'Приєднуйся до мого чату «$name» у SKap: $link';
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
  String get join => 'Увійти';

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
  String get welcome => 'Ласкаво просимо до SKap';

  @override
  String get onboardingText =>
      'Увійдіть, щоб почати. Ім\'я та чати зберігаються у вашому акаунті — на будь-якому телефоні.';

  @override
  String get onboardingHeadline =>
      'Чати, до яких входять\nза кодом із шести літер';

  @override
  String get onboardingPullHint => 'Потягніть краплю вгору';

  @override
  String get continueWithGoogle => 'Продовжити з Google';

  @override
  String get continueWithApple => 'Продовжити з Apple';

  @override
  String get addGoogleAccount => 'Додати акаунт Google';

  @override
  String get googleInUseMessage =>
      'Цей акаунт Google вже належить іншому акаунту SKap. Вхід у нього замінить ваш поточний акаунт на цьому телефоні, і його чати тут більше не будуть доступні.';

  @override
  String get errUseGoogle =>
      'З цією поштою вже є акаунт SKap. Увійдіть через Google';

  @override
  String get couldNotOpenChat => 'Не вдалося відкрити чат';

  @override
  String get noOneHasCode =>
      'Ні в кого немає такого коду. Перевірте й спробуйте знову.';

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
      'Ваші чати залишаться в акаунті. Увійдіть тим самим способом, щоб повернути їх, або з іншим акаунтом.';

  @override
  String get deleteAccount => 'Видалити акаунт';

  @override
  String get deleteAccountTitle => 'Видалити акаунт?';

  @override
  String get deleteAccountBody =>
      'Ваш профіль, створені вами чати та всі повідомлення, фото й голосові, які ви надіслали, буде видалено для всіх. Це не можна скасувати.';

  @override
  String get couldNotDeleteAccount =>
      'Не вдалося видалити акаунт. Перевірте з’єднання і спробуйте ще раз.';

  @override
  String get privacyPolicy => 'Політика конфіденційності';

  @override
  String get report => 'Поскаржитися';

  @override
  String get reportTitle => 'Що не так?';

  @override
  String get reportNote =>
      'Скаргу бачимо лише ми: людині про неї не повідомлять. Ми розглядаємо скарги протягом 24 годин.';

  @override
  String get reasonSpam => 'Спам або шахрайство';

  @override
  String get reasonHarassment => 'Образи або цькування';

  @override
  String get reasonHate => 'Мова ворожнечі';

  @override
  String get reasonSexual => 'Сексуальний контент';

  @override
  String get reasonViolence => 'Насильство або погрози';

  @override
  String get reasonSelfHarm => 'Самоушкодження';

  @override
  String get reasonIllegal => 'Щось незаконне';

  @override
  String get reasonOther => 'Інше';

  @override
  String alsoBlock(String name) {
    return 'Також заблокувати $name';
  }

  @override
  String get reportSent => 'Дякуємо. Розглянемо протягом 24 годин.';

  @override
  String get couldNotReport => 'Не вдалося надіслати скаргу. Спробуйте ще раз.';

  @override
  String get block => 'Заблокувати';

  @override
  String get unblock => 'Розблокувати';

  @override
  String blockTitle(String name) {
    return 'Заблокувати $name?';
  }

  @override
  String get blockBody =>
      'Ви не бачитимете повідомлень цієї людини й не отримуватимете її дзвінків. Їй про це не повідомлять.';

  @override
  String blockedToast(String name) {
    return '$name заблоковано';
  }

  @override
  String unblockedToast(String name) {
    return '$name розблоковано';
  }

  @override
  String get couldNotBlock => 'Не вдалося заблокувати. Спробуйте ще раз.';

  @override
  String get couldNotUnblock => 'Не вдалося розблокувати. Спробуйте ще раз.';

  @override
  String get blockedPeople => 'Заблоковані';

  @override
  String get noBlockedPeople => 'Ви нікого не блокували';

  @override
  String get termsOfUse => 'Умови використання';

  @override
  String get termsLink => 'Умовами використання';

  @override
  String get privacyLink => 'Політикою конфіденційності';

  @override
  String agreeToTerms(String terms, String privacy) {
    return 'Продовжуючи, ви погоджуєтеся з $terms і $privacy.';
  }

  @override
  String get nameSaved => 'Ім\'я збережено';

  @override
  String get noNameYet => 'Ім\'я не вказано';

  @override
  String get yourCode => 'Ваш код';

  @override
  String get yourName => 'Ваше ім\'я';

  @override
  String get enterYourName => 'Введіть ім\'я';

  @override
  String get appearance => 'Оформлення';

  @override
  String get language => 'Мова';

  @override
  String get ringtone => 'Мелодія дзвінка';

  @override
  String get ringtoneSystem => 'Мелодія телефону';

  @override
  String get ringtoneFromPhone => 'З мелодій телефону';

  @override
  String get ringtoneFromFile => 'Власний файл';

  @override
  String get ringtoneHint =>
      'Дзвінки з SKap звучатимуть вибраною тут мелодією, звичайні дзвінки телефону — своєю.';

  @override
  String get ringtoneIosHint =>
      'На iPhone дзвінки з SKap звучать мелодією, вибраною в Параметри → Звуки й чуттєвий зворотний звʼязок.';

  @override
  String get messageSound => 'Звук повідомлень';

  @override
  String get messageSoundSystem => 'Звук сповіщень телефону';

  @override
  String get messageSoundFromPhone => 'Зі звуків телефону';

  @override
  String get messageSoundHint =>
      'Так звучатимуть нові повідомлення SKap, інші застосунки залишать свій звук.';

  @override
  String get messageSoundIosHint =>
      'Так звучатимуть нові повідомлення SKap, інші застосунки залишать свій звук. Файл обрізається до 30 секунд.';

  @override
  String get soundSent => 'Звук надсилання';

  @override
  String get soundReceived => 'Звук нових повідомлень';

  @override
  String get soundTyping => 'Звук «друкує»';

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
  String get slotTheirMessages => 'Повідомлення співрозмовника';

  @override
  String get slotTheirMessagesHint => 'Бульбашки повідомлень інших учасників';

  @override
  String get slotChatBackground => 'Колір фону';

  @override
  String get slotChatBackgroundHint => 'За повідомленнями в цьому чаті';

  @override
  String get colorPaletteTitle => 'Будь-який колір';

  @override
  String get languageSystem => 'Як на телефоні';

  @override
  String get edited => 'змінено';

  @override
  String get owner => 'власник';

  @override
  String get noMessagesHint => 'Напишіть перше повідомлення';

  @override
  String get noPhotosHint => 'Тут будуть фото з цього чату';

  @override
  String get noVoiceHint => 'Тут будуть голосові з цього чату';

  @override
  String get noBlockedPeopleHint => 'Тут будуть люди, яких ви заблокуєте';

  @override
  String get tryAgain => 'Повторити';

  @override
  String get watchingYouTube => 'Дивляться YouTube';

  @override
  String get scanQr => 'Сканувати QR';

  @override
  String get scanQrHint => 'Наведіть камеру на QR-код SKap';

  @override
  String get notSinaiQr => 'Це не код SKap';

  @override
  String get ownQrCode => 'Це ваш власний код';

  @override
  String get noCameraForQr =>
      'Немає доступу до камери. Дозвольте його в налаштуваннях телефона.';

  @override
  String get qrCode => 'QR-код';

  @override
  String get todoList => 'Список справ';

  @override
  String get todoHint => 'Нова справа';

  @override
  String get todoTitle => 'Назва (необов’язково)';

  @override
  String get todoEmpty => 'Поки порожньо';

  @override
  String get todoFailed => 'Не вдалося змінити список';

  @override
  String get pin => 'Закріпити';

  @override
  String get unpin => 'Відкріпити';

  @override
  String get pinFailed => 'Не вдалося змінити закріплене повідомлення';

  @override
  String get pinned => 'Закріплені';

  @override
  String get pinnedEmpty => 'Поки нічого не закріплено';

  @override
  String get poll => 'Опитування';

  @override
  String get pollQuestion => 'Питання';

  @override
  String pollOption(int n) {
    return 'Варіант $n';
  }

  @override
  String get pollStart => 'Почати';

  @override
  String get pollNew => 'Нове опитування';

  @override
  String get pollEnd => 'Завершити';

  @override
  String pollVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count голосу',
      many: '$count голосів',
      few: '$count голоси',
      one: '$count голос',
      zero: 'Поки ніхто не голосував',
    );
    return '$_temp0';
  }

  @override
  String get pollFailed => 'Не вдалося змінити опитування';

  @override
  String get pollNeedsMore => 'Напишіть питання і щонайменше два варіанти';

  @override
  String get alarmMenu => 'Таймер і будильник';

  @override
  String get timer => 'Таймер';

  @override
  String get alarm => 'Будильник';

  @override
  String get alarmLabelHint => 'Напис (необов\'язково)';

  @override
  String get alarmStart => 'Запустити';

  @override
  String get alarmCancel => 'Скасувати';

  @override
  String get alarmClear => 'Прибрати';

  @override
  String get alarmPickTime => 'Вибрати час';

  @override
  String alarmIn(String time) {
    return 'через $time';
  }

  @override
  String alarmRang(String time) {
    return 'Спрацював о $time';
  }

  @override
  String get alarmTimeUp => 'Час вийшов!';

  @override
  String get alarmStop => 'Вимкнути';

  @override
  String get alarmOpenChat => 'Відкрити чат';

  @override
  String get alarmFailed => 'Не вдалося поставити будильник';

  @override
  String get folderMain => 'Головна';

  @override
  String get newFolder => 'Створити папку';

  @override
  String get folderName => 'Назва папки';

  @override
  String get folderChats => 'Чати в папці';

  @override
  String get moveToFolder => 'У папку';

  @override
  String get deleteFolder => 'Видалити папку?';

  @override
  String get deleteFolderMessage =>
      'Чати з неї повернуться до головного списку.';

  @override
  String get folderFailed => 'Не вдалося зберегти папку';

  @override
  String get folderEmpty => 'Тут поки порожньо';

  @override
  String get folderEmptyHint =>
      'Затисніть чат у головному списку й виберіть цю папку';

  @override
  String get allInFolders => 'Усі чати розкладено по папках';

  @override
  String get attachPdf => 'Файл PDF';

  @override
  String get fileTooBig => 'Файл більший за 5 МБ';

  @override
  String get sendingFile => 'Надсилаю файл…';

  @override
  String get couldNotSendFile => 'Не вдалося надіслати файл';

  @override
  String get couldNotOpenFile => 'Не вдалося відкрити файл';

  @override
  String get fileMessage => 'Файл';

  @override
  String sizeKb(String n) {
    return '$n КБ';
  }

  @override
  String sizeMb(String n) {
    return '$n МБ';
  }

  @override
  String get attachPhotos => 'Фото';

  @override
  String get cameraUnavailable => 'Камера недоступна';

  @override
  String get reactionStyle => 'Реакції';

  @override
  String get reactionStyleHint =>
      'Як реакції виглядають у цьому чаті. Лише у вас.';

  @override
  String get reactionsBackdrop => 'Фоном повідомлення';

  @override
  String get reactionsChips => 'Кружечком знизу';

  @override
  String get battleship => 'Морський бій';

  @override
  String get seaPlaceShips => 'Розставте кораблі';

  @override
  String get seaShuffle => 'Перемішати';

  @override
  String get seaReady => 'Готово';

  @override
  String get seaOpponentPlacing => 'Суперник розставляє кораблі';

  @override
  String get seaMyField => 'Моє поле';

  @override
  String get seaTheirField => 'Суперник';

  @override
  String get blotTitle => 'Базар Блот';

  @override
  String get blotUs => 'Ми';

  @override
  String get blotThem => 'Вони';

  @override
  String blotGoal(int points) {
    return 'до $points';
  }

  @override
  String get blotContra => 'Контра';

  @override
  String get blotPass => 'Пас';

  @override
  String get blotBid => 'Замовити';

  @override
  String get blotYourBid => 'Ваше замовлення';

  @override
  String get blotCurrentBid => 'Ставка';

  @override
  String get blotNoBidYet => 'Ставок поки немає';

  @override
  String get blotCapot => 'Капут';

  @override
  String get blotNoTrump => 'БК';

  @override
  String get blotYourTurn => 'Ваш хід';

  @override
  String blotFollowSuit(String suit) {
    return 'у масть $suit';
  }

  @override
  String blotTrickTo(String name) {
    return 'Взяток бере $name';
  }

  @override
  String get blotLastTrick => 'Минулий взяток';

  @override
  String get blotTricks => 'Взятки';

  @override
  String get blotTableColors => 'Колір столу';

  @override
  String get blotPaletteTiffany => 'Тіффані';

  @override
  String get blotPaletteFelt => 'Сукно';

  @override
  String get blotPaletteNight => 'Ніч';

  @override
  String get blotNewDeal => 'Нова роздача';

  @override
  String blotBidding(int n) {
    return 'Базар · роздача $n';
  }

  @override
  String get blotYourCall => 'Ваше слово';

  @override
  String get blotPartner => 'партнер';

  @override
  String get blotPhraseNice => 'Гарно!';

  @override
  String get blotPhraseGo => 'Давай!';

  @override
  String get blotPhraseOops => 'Ех…';

  @override
  String get blotPhraseThink => 'Думай';

  @override
  String get blotBidLess => 'Менше';

  @override
  String get blotBidMore => 'Більше';

  @override
  String get blotSpades => 'Піки';

  @override
  String get blotHearts => 'Чирви';

  @override
  String get blotDiamonds => 'Бубни';

  @override
  String get blotClubs => 'Трефи';

  @override
  String get blotSettings => 'Налаштування гри';

  @override
  String get blotRecontra => 'Реконтра';

  @override
  String get blotCapotShort => 'КП';

  @override
  String get blotCards => 'Карти';

  @override
  String get blotDeckEnglish => 'Англійські';

  @override
  String get blotDeckFrench => 'Французькі';

  @override
  String get blotDeckSimple => 'Прості';

  @override
  String get blotTerz => 'Терц';

  @override
  String get blotFour => '4 карти';

  @override
  String get blotBlot => 'Блот';

  @override
  String get blotDealMade => 'Замовлення зіграно';

  @override
  String get blotDealFailed => 'Замовлення не зіграно';

  @override
  String get blotScoreBid => 'Замовлення';

  @override
  String get blotScorePoints => 'Очки';

  @override
  String get blotScoreTotal => 'Разом';

  @override
  String get blotGameOver => 'Гру завершено';

  @override
  String get blotNewGame => 'Нова гра';

  @override
  String get blotAllPassed => 'Усі пас';

  @override
  String get blotAnnounce => 'Оголосити:';

  @override
  String get blotPickSeat => 'Натисніть на вільне місце';

  @override
  String get blotInProgress => 'Триває гра в блот';

  @override
  String get blotOpenTable => 'Відкрити стіл';

  @override
  String get blotReady => 'Готовий';

  @override
  String get blotJoin => 'Граю';

  @override
  String get blotRandomHint => 'Місця розподіляться випадково';

  @override
  String blotReadyCount(int n) {
    return 'Готові: $n з 4';
  }

  @override
  String get blotSeatsPick => 'Вибір місць';

  @override
  String get blotSeatsRandom => 'Випадкові місця';

  @override
  String get blotDeclare => 'Оголосити';

  @override
  String get blotNoDeclare => 'Не оголошувати';

  @override
  String get blotEnded => 'Гру завершено';

  @override
  String blotYouHave(String combos) {
    return 'У вас: $combos';
  }

  @override
  String get removedFromChat => 'Власник видалив вас із цього чату';

  @override
  String removedCaps(int count) {
    return 'ВИДАЛЕНІ · $count';
  }

  @override
  String get letBack => 'Повернути';

  @override
  String letBackDone(String name) {
    return '$name знову може приєднатися за кодом';
  }

  @override
  String get couldNotLetBack => 'Не вдалося повернути учасника';

  @override
  String get accountBanned => 'Цей акаунт заблоковано за порушення правил';

  @override
  String get tryAgainInMinute => 'Спробуйте за хвилину';

  @override
  String get notifications => 'Сповіщення';

  @override
  String get unmute => 'Увімкнути звук';

  @override
  String get muteFor1Hour => 'На 1 годину';

  @override
  String get muteFor8Hours => 'На 8 годин';

  @override
  String get muteFor1Week => 'На тиждень';

  @override
  String get muteForever => 'Назавжди';

  @override
  String get notificationsOn => 'Увімкнені';

  @override
  String mutedUntil(String time) {
    return 'Вимкнені до $time';
  }

  @override
  String get mutedForever => 'Вимкнені';

  @override
  String get mutedChat => 'Без звуку';

  @override
  String get couldNotMute => 'Не вдалося змінити сповіщення';

  @override
  String get pinnedChat => 'Закріплений';

  @override
  String get tooManyPinned => 'Закріпити можна до 5 чатів';

  @override
  String get couldNotPinChat => 'Не вдалося закріпити чат';

  @override
  String get attachFile => 'Файл';

  @override
  String get shareTo => 'Надіслати в…';

  @override
  String sentTo(String title) {
    return 'Надіслано в «$title»';
  }

  @override
  String get couldNotShare => 'Не вдалося надіслати';

  @override
  String get select => 'Вибрати';

  @override
  String selectedCount(int count) {
    return 'Вибрано: $count';
  }

  @override
  String get deleteForMe => 'Видалити в мене';

  @override
  String get deleteForEveryone => 'Видалити в усіх';

  @override
  String deleteMessagesTitle(int count) {
    return 'Видалити повідомлення: $count?';
  }

  @override
  String get deleteForMeBody => 'Воно зникне лише у вас.';

  @override
  String get markAsRead => 'Прочитано';

  @override
  String get admin => 'адмін';

  @override
  String get makeAdmin => 'Зробити адміном';

  @override
  String get removeAdmin => 'Зняти права адміна';

  @override
  String get removeFromChat => 'Видалити з чату';

  @override
  String get couldNotChangeAdmin => 'Не вдалося змінити адмінів';

  @override
  String get groupDescription => 'Опис';

  @override
  String get addDescription => 'Додати опис';

  @override
  String get couldNotSaveDescription => 'Не вдалося зберегти опис';

  @override
  String get muteChat => 'Без звуку';

  @override
  String get aboutYou => 'Про себе';

  @override
  String get aboutHint => 'Кілька слів про себе';

  @override
  String get aboutSaved => 'Збережено';

  @override
  String get couldNotSaveAbout => 'Не вдалося зберегти';

  @override
  String get chatSettings => 'Налаштування чату';

  @override
  String get gameInProgress => 'Тут уже грають двоє інших';

  @override
  String get callAction => 'Подзвонити';

  @override
  String get videoAction => 'Відео';

  @override
  String get sharedMedia => 'Фото, голосові та файли';

  @override
  String groupsTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ви разом у $count групах',
      many: 'Ви разом у $count групах',
      few: 'Ви разом у $count групах',
      one: 'Ви разом у $count групі',
    );
    return '$_temp0';
  }

  @override
  String get liveTyping => 'Живий набір';

  @override
  String get liveTypingHint =>
      'В особистих чатах ви бачите, що друкує співрозмовник, а він бачить ваш текст, якщо теж увімкнув це. Вимкнено: ніхто не бачить чужий текст, лише «друкує…».';

  @override
  String get liveTypingNotice =>
      'Живий набір увімкнено: в особистих чатах співрозмовник бачить ваш текст, поки ви друкуєте, якщо в нього він теж увімкнений. Вимкнути можна в профілі.';

  @override
  String get shareMyCode => 'Поділитися своїм кодом';

  @override
  String get tipPullNotch => 'Потягніть вниз: ігри, YouTube та інше';

  @override
  String get tipSwipeReply =>
      'Проведіть по повідомленню вправо, щоб відповісти на нього';

  @override
  String get tipDoubleTapLike =>
      'Торкніться повідомлення двічі, щоб поставити лайк';

  @override
  String get tipHoldMenu =>
      'Утримуйте повідомлення, щоб скопіювати, переслати, закріпити чи видалити його';

  @override
  String tipOf(int index, int count) {
    return 'Підказка $index з $count';
  }

  @override
  String get gotIt => 'Зрозуміло';

  @override
  String get profileSectionYou => 'Ви';

  @override
  String get privacy => 'Приватність';

  @override
  String get chatIsCodeTitle => 'Чат — це код із 6 літер';

  @override
  String get chatIsCodeBody =>
      'Отримали код від друга — введіть його, щоб увійти. Дайте свій код іншим, щоб вам могли написати.';

  @override
  String get enterChatCode => 'Увійти за кодом';

  @override
  String get joinGroupHint => 'Учасники побачать ваше ім’я та фото';

  @override
  String get codeFieldLabel => 'Код чату або профілю';

  @override
  String get codeFieldHint => 'Код';

  @override
  String get codeKindsHint => '6 символів — група, 8 — профіль людини';

  @override
  String get alreadyMember => 'Ви вже в цьому чаті';

  @override
  String get groupLabel => 'Група';

  @override
  String get whoCanJoin => 'Хто може вступити';

  @override
  String get privateGroup => 'Приватна група';

  @override
  String get privateGroupHint =>
      'Вступити й читати повідомлення можуть лише ті, кого приймете ви або адмін';

  @override
  String get openGroupHint =>
      'Будь-хто з кодом може читати повідомлення й вступити';

  @override
  String get privateGroupGuestHint =>
      'Це приватна група. Попросіть вступити, щоб бачити повідомлення';

  @override
  String get askToJoinHint => 'Власник або адмін побачить вашу заявку';

  @override
  String get joinRequestSentHint =>
      'Заявку надіслано. Ви отримаєте сповіщення, коли вас приймуть';

  @override
  String get joinRequestDeclinedHint =>
      'Заявку відхилили. Попросити знову можна через добу';

  @override
  String get cancelJoinRequest => 'Заявку надіслано · Скасувати';

  @override
  String get requestToJoin => 'Попросити вступити';

  @override
  String get joinRequests => 'Заявки на вступ';

  @override
  String get noJoinRequests => 'Заявок немає';

  @override
  String joinRequestsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count чекають',
      many: '$count чекають',
      few: '$count чекають',
      one: '$count чекає',
    );
    return '$_temp0';
  }

  @override
  String joinRequestAccepted(String name) {
    return '$name тепер у групі';
  }

  @override
  String get pinChat => 'Закріпити';

  @override
  String get unpinChat => 'Відкріпити';

  @override
  String get hideChat => 'Приховати чат';

  @override
  String get unhideChat => 'Показувати у списку';

  @override
  String get hideChatTitle => 'Приховати чат';

  @override
  String get hideChatExplain =>
      'Придумайте пароль або секретне слово. Чат зникне зі списку, папок і сповіщень; щоб знайти його, введіть це слово в пошуку чатів. Співрозмовники нічого не дізнаються.';

  @override
  String get secretWordHint => 'Секретне слово';

  @override
  String get chatHidden =>
      'Чат приховано. Введіть слово в пошуку, щоб знайти його';

  @override
  String get chatUnhidden => 'Чат знову у списку';

  @override
  String get couldNotHideChat => 'Не вдалося змінити чат';

  @override
  String get hiddenChat => 'Прихований';

  @override
  String get hiddenChatHint => 'Видно лише за секретним словом у пошуку чатів';

  @override
  String get searchYoutube => 'Пошук на YouTube';

  @override
  String get searchYoutubeHint =>
      'Напишіть, що знайти, і натисніть «Пошук» на клавіатурі';

  @override
  String get continueOnYoutube => 'Продовжуємо на YouTube';

  @override
  String get openYoutube => 'Відкрити YouTube';

  @override
  String get videoOnlyOnYoutube => 'Це відео можна дивитися лише на YouTube';

  @override
  String get liveNow => 'ЕФІР';

  @override
  String get youtubeSite => 'YouTube';
}
