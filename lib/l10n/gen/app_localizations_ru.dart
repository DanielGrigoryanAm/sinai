// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get cancel => 'Отмена';

  @override
  String get save => 'Сохранить';

  @override
  String get delete => 'Удалить';

  @override
  String get close => 'Закрыть';

  @override
  String get back => 'Назад';

  @override
  String get clear => 'Очистить';

  @override
  String get paste => 'Вставить';

  @override
  String get reset => 'Сбросить';

  @override
  String get copy => 'Копировать';

  @override
  String get copied => 'Скопировано';

  @override
  String get share => 'Поделиться';

  @override
  String get edit => 'Изменить';

  @override
  String get done => 'Готово';

  @override
  String get remove => 'Удалить';

  @override
  String get signIn => 'Войти';

  @override
  String get signOut => 'Выйти';

  @override
  String get accept => 'Принять';

  @override
  String get decline => 'Отклонить';

  @override
  String get search => 'Поиск';

  @override
  String get noConnection => 'Нет соединения';

  @override
  String get someone => 'Кто-то';

  @override
  String get you => 'Вы';

  @override
  String get online => 'в сети';

  @override
  String get noName => 'Без имени';

  @override
  String get today => 'Сегодня';

  @override
  String get yesterday => 'Вчера';

  @override
  String get photo => 'Фото';

  @override
  String get voiceMessage => 'Голосовое сообщение';

  @override
  String get call => 'Звонок';

  @override
  String get videoCall => 'Видеозвонок';

  @override
  String get sending => 'Отправка…';

  @override
  String get chatCodeCaps => 'КОД ЧАТА';

  @override
  String get chatColors => 'Цвета чата';

  @override
  String get chatWallpaper => 'Узор фона';

  @override
  String get chatWallpaperHint =>
      'Узор поверх фона чата. Выберите готовый или создайте свой из смайликов: впишите смайлики и нажмите «Сгенерировать».';

  @override
  String get wallpaperEmojiHint => 'Впишите смайлики, например 🐱🌙⭐';

  @override
  String get wallpaperGenerate => 'Сгенерировать';

  @override
  String get wallpaperNeedEmoji => 'Добавьте хотя бы один смайлик';

  @override
  String get appColors => 'Цвета приложения';

  @override
  String get glassDesign => 'Стеклянный дизайн';

  @override
  String get glassDesignHint =>
      'Выключено: обычные белые панели без размытия. Попробуйте, если приложение тормозит.';

  @override
  String get colorSets => 'Наборы цветов';

  @override
  String get colorSetsHint =>
      'Нажмите на кружок, чтобы сменить акцент, фон и карточки сразу. Последний — свои цвета.';

  @override
  String get colorSetsCustomHint =>
      'Свои цвета: выберите каждый ниже или нажмите на набор.';

  @override
  String get noMessagesYet => 'Сообщений пока нет';

  @override
  String get newChat => 'Новый чат';

  @override
  String get newGroup => 'Новая группа';

  @override
  String get chatName => 'Название чата';

  @override
  String get profile => 'Профиль';

  @override
  String get removePhoto => 'Удалить фото';

  @override
  String get couldNotChangePhoto => 'Не удалось сменить фото';

  @override
  String get yourTurn => 'Ваш ход';

  @override
  String get theirTurn => 'Ход соперника';

  @override
  String get waitingForPlayer => 'Ждём второго игрока';

  @override
  String get watching => 'Вы наблюдаете';

  @override
  String get draw => 'Ничья';

  @override
  String get youWon => 'Вы победили! 🎉';

  @override
  String get youLost => 'Вы проиграли';

  @override
  String get ticTacToe => 'Крестики-нолики';

  @override
  String get pause => 'Пауза';

  @override
  String get play => 'Играть';

  @override
  String get callEnded => 'Звонок завершён';

  @override
  String get couldNotConnect => 'Не удалось соединиться';

  @override
  String get connectionLost => 'Связь потеряна';

  @override
  String get declined => 'Отклонён';

  @override
  String get canceled => 'Отменён';

  @override
  String get alreadyInCall => 'Вы уже в звонке';

  @override
  String typingName(String name) {
    return '$name печатает…';
  }

  @override
  String get allowPhotosToSave =>
      'Разрешите доступ к фото, чтобы сохранять картинки';

  @override
  String get couldNotSavePhoto => 'Не удалось сохранить фото';

  @override
  String get chatNotFoundGeneric => 'Чат не найден';

  @override
  String get waitStillSending => 'Подождите, сообщение ещё отправляется';

  @override
  String get googleNotSetUp =>
      'Вход через Google для этого приложения пока не настроен';

  @override
  String get switchAccountTitle => 'Сменить аккаунт?';

  @override
  String switchAccountMessage(String what) {
    return 'Этот $what уже привязан к другому аккаунту SKap. Если войти в него, он заменит ваш текущий аккаунт на этом телефоне, и его чаты здесь больше не будут доступны.';
  }

  @override
  String get couldNotSignIn => 'Не удалось войти. Проверьте интернет';

  @override
  String get newVersionAvailable => 'Доступна новая версия';

  @override
  String get update => 'Обновить';

  @override
  String get updateRequired => 'Нужно обновление';

  @override
  String get versionNoLongerWorks =>
      'Эта версия SKap больше не работает. Обновите приложение, чтобы продолжить общение.';

  @override
  String get previewHi => 'Привет! Как дела?';

  @override
  String get previewGreat => 'Отлично, спасибо! 😊';

  @override
  String get googleDidNotConfirm => 'Google не подтвердил аккаунт';

  @override
  String get couldNotSendCode => 'Не удалось отправить код';

  @override
  String get notSignedIn => 'Вы не вошли';

  @override
  String get errInvalidPhone => 'Неверный номер телефона';

  @override
  String get errWrongCode => 'Неверный код';

  @override
  String get errCodeExpired => 'Срок действия кода истёк. Запросите новый';

  @override
  String get errTooManyAttempts => 'Слишком много попыток. Попробуйте позже';

  @override
  String get errSmsLimit => 'Лимит SMS исчерпан. Попробуйте позже';

  @override
  String get errNoInternet => 'Нет подключения к интернету';

  @override
  String get errSignInNotEnabled =>
      'Этот способ входа для приложения пока не включён';

  @override
  String get errAccountDisabled => 'Этот аккаунт отключён';

  @override
  String get errAlreadyLinked => 'Уже добавлено в ваш аккаунт';

  @override
  String get errSomethingWrong => 'Что-то пошло не так';

  @override
  String forwardingTo(String title) {
    return 'Пересылаем в «$title»…';
  }

  @override
  String forwardedTo(String title) {
    return 'Переслано в «$title»';
  }

  @override
  String get couldNotForward => 'Не удалось переслать';

  @override
  String get forwardTo => 'Переслать в';

  @override
  String get checkmateWon => 'Мат — вы победили! 🎉';

  @override
  String get checkmateLost => 'Мат — вы проиграли';

  @override
  String get checkYourTurn => 'Шах! Ваш ход';

  @override
  String get promoteTo => 'Превратить в';

  @override
  String get keepTaking => 'Бейте дальше';

  @override
  String get releaseToStart => 'Отпустите, чтобы начать';

  @override
  String get pullToStartGame => 'Потяните, чтобы начать игру';

  @override
  String get originalDeleted => 'Исходное сообщение удалено';

  @override
  String get couldNotLoadOriginal => 'Не удалось загрузить исходное сообщение';

  @override
  String get couldNotFindOriginal => 'Не удалось найти исходное сообщение';

  @override
  String get deleteMessageTitle => 'Удалить сообщение?';

  @override
  String get deleteMessageBody => 'Оно удалится у всех в этом чате.';

  @override
  String get chat => 'Чат';

  @override
  String get latestMessages => 'Последние сообщения';

  @override
  String get typing => 'печатает…';

  @override
  String peopleTyping(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count человека печатают…',
      many: '$count человек печатают…',
      few: '$count человека печатают…',
      one: '$count человек печатает…',
    );
    return '$_temp0';
  }

  @override
  String get onlyYou => 'только вы';

  @override
  String membersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count участника',
      many: '$count участников',
      few: '$count участника',
      one: '$count участник',
    );
    return '$_temp0';
  }

  @override
  String membersOnline(String members, int online) {
    return '$members, $online в сети';
  }

  @override
  String get lastSeenJustNow => 'был(а) только что';

  @override
  String lastSeenMinutes(int minutes) {
    return 'был(а) $minutes мин назад';
  }

  @override
  String lastSeenToday(String time) {
    return 'был(а) сегодня в $time';
  }

  @override
  String lastSeenYesterday(String time) {
    return 'был(а) вчера в $time';
  }

  @override
  String lastSeenOn(String date) {
    return 'был(а) $date';
  }

  @override
  String get copyYoutubeFirst => 'Сначала скопируйте ссылку на YouTube';

  @override
  String get couldNotStartVideo => 'Не удалось запустить видео';

  @override
  String get exitFullScreen => 'Выйти из полноэкранного режима';

  @override
  String get stopWatching => 'Закончить просмотр';

  @override
  String get tapToJoin => 'Нажмите, чтобы присоединиться';

  @override
  String get restart => 'Заново';

  @override
  String get openingFullScreen => 'Открываем на весь экран…';

  @override
  String get pullForFullScreen => 'Потяните вниз для полного экрана';

  @override
  String get back10Seconds => 'Назад на 10 секунд';

  @override
  String get forward10Seconds => 'Вперёд на 10 секунд';

  @override
  String get playbackSpeed => 'Скорость воспроизведения';

  @override
  String get subtitles => 'Субтитры';

  @override
  String get noSubtitles => 'У этого видео нет субтитров';

  @override
  String get reply => 'Ответить';

  @override
  String get forward => 'Переслать';

  @override
  String get moreReactions => 'Другие реакции';

  @override
  String get games => 'Игры';

  @override
  String get chess => 'Шахматы';

  @override
  String get checkers => 'Шашки';

  @override
  String get seen => 'Прочитано';

  @override
  String get sent => 'Отправлено';

  @override
  String forwardedFrom(String name) {
    return 'Переслано от $name';
  }

  @override
  String get callOutgoing => 'Исходящий звонок';

  @override
  String get callIncoming => 'Входящий звонок';

  @override
  String get callDeclined => 'Отклонённый звонок';

  @override
  String get callCancelled => 'Отменённый звонок';

  @override
  String get callMissed => 'Пропущенный звонок';

  @override
  String get videoOutgoing => 'Исходящий видеозвонок';

  @override
  String get videoIncoming => 'Входящий видеозвонок';

  @override
  String get videoDeclined => 'Отклонённый видеозвонок';

  @override
  String get videoCancelled => 'Отменённый видеозвонок';

  @override
  String get videoMissed => 'Пропущенный видеозвонок';

  @override
  String get couldNotPlayVoice => 'Не удалось воспроизвести голосовое';

  @override
  String get watchTogether => 'Смотреть вместе';

  @override
  String get pickSlotThenEmoji => 'Выберите место, затем эмодзи';

  @override
  String get quickReactions => 'Быстрые реакции';

  @override
  String get savedToGallery => 'Сохранено в галерею';

  @override
  String get notEnoughSpace => 'Недостаточно места';

  @override
  String get saveToGallery => 'Сохранить в галерею';

  @override
  String removeMemberTitle(String name) {
    return 'Удалить $name?';
  }

  @override
  String get removeMemberBody =>
      'Участник потеряет доступ к чату и не сможет снова войти по коду, пока вы его не вернёте.';

  @override
  String get couldNotRemoveMember => 'Не удалось удалить участника';

  @override
  String get couldNotRenameChat => 'Не удалось переименовать чат';

  @override
  String get changeChatPhoto => 'Сменить фото чата';

  @override
  String get renameChat => 'Переименовать чат';

  @override
  String get copyCode => 'Копировать код';

  @override
  String get photosAndVoice => 'Фото и голосовые';

  @override
  String membersCaps(int count) {
    return 'УЧАСТНИКИ · $count';
  }

  @override
  String get deleteChat => 'Удалить чат';

  @override
  String get leaveChat => 'Покинуть чат';

  @override
  String get member => 'Участник';

  @override
  String nameYou(String name) {
    return '$name (вы)';
  }

  @override
  String removeName(String name) {
    return 'Удалить $name';
  }

  @override
  String sharePersonText(String link) {
    return 'Напиши мне в SKap: $link';
  }

  @override
  String shareChatText(String name, String link) {
    return 'Заходи в мой чат «$name» в SKap: $link';
  }

  @override
  String get chatReady => 'Ваш чат готов';

  @override
  String get shareCodeToInvite => 'Поделитесь кодом, чтобы пригласить других';

  @override
  String get enterChat => 'Войти в чат';

  @override
  String get searchMessages => 'Поиск сообщений';

  @override
  String get couldNotSearch => 'Не удалось выполнить поиск';

  @override
  String get checkInternetTryAgain => 'Проверьте интернет и попробуйте снова';

  @override
  String get searchThisChat => 'Поиск по чату';

  @override
  String get findByWord => 'Найдите любое сообщение по слову из него';

  @override
  String get nothingFound => 'Ничего не найдено';

  @override
  String get tryAnotherWord => 'Попробуйте другое слово';

  @override
  String get userNotAuthenticated => 'Вы не вошли в аккаунт';

  @override
  String get failedSaveName => 'Не удалось сохранить имя';

  @override
  String get failedCreateChat => 'Не удалось создать чат';

  @override
  String get failedSendPhoto => 'Не удалось отправить фото';

  @override
  String get failedSendVoice => 'Не удалось отправить голосовое';

  @override
  String get media => 'Медиа';

  @override
  String get photos => 'Фото';

  @override
  String get voice => 'Голосовые';

  @override
  String get noPhotosYet => 'Фото пока нет';

  @override
  String get noVoiceYet => 'Голосовых пока нет';

  @override
  String get couldNotLoad => 'Не удалось загрузить';

  @override
  String get ringing => 'Вызов…';

  @override
  String get connecting => 'Соединение…';

  @override
  String get reconnecting => 'Переподключение…';

  @override
  String get mute => 'Микрофон';

  @override
  String get camera => 'Камера';

  @override
  String get flip => 'Повернуть';

  @override
  String get speaker => 'Динамик';

  @override
  String get end => 'Завершить';

  @override
  String get allowMicForVoice =>
      'Разрешите доступ к микрофону, чтобы записывать голосовые';

  @override
  String get couldNotStartRecording => 'Не удалось начать запись';

  @override
  String get couldNotSaveRecording => 'Не удалось сохранить запись';

  @override
  String get chooseFromGallery => 'Выбрать из галереи';

  @override
  String get takePhoto => 'Сделать фото';

  @override
  String get upTo10Photos => 'Не больше 10 фото за раз';

  @override
  String get couldNotOpenPhoto => 'Не удалось открыть фото';

  @override
  String replyTo(String name) {
    return 'Ответ: $name';
  }

  @override
  String get editMessage => 'Редактирование';

  @override
  String get addCaption => 'Добавьте подпись...';

  @override
  String get messageHint => 'Сообщение...';

  @override
  String get attachPhoto => 'Прикрепить фото';

  @override
  String get send => 'Отправить';

  @override
  String get recordVoice => 'Записать голосовое';

  @override
  String get cancelRecording => 'Отменить запись';

  @override
  String get recording => 'Запись…';

  @override
  String get sendVoice => 'Отправить голосовое';

  @override
  String get join => 'Войти';

  @override
  String get tapAgainToExit => 'Нажмите ещё раз, чтобы выйти.';

  @override
  String get messages => 'Сообщения';

  @override
  String get searchChats => 'Поиск чатов...';

  @override
  String get noChatsYet => 'Чатов пока нет';

  @override
  String get noChatsHint => 'Нажмите +, чтобы начать чат или написать кому-то';

  @override
  String get refresh => 'Обновить';

  @override
  String get noChatsFound => 'Чаты не найдены';

  @override
  String get tryDifferentName => 'Попробуйте другое название или код';

  @override
  String get draftLabel => 'Черновик: ';

  @override
  String get unreadMessages => 'Непрочитанные сообщения';

  @override
  String unreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count непрочитанного сообщения',
      many: '$count непрочитанных сообщений',
      few: '$count непрочитанных сообщения',
      one: '$count непрочитанное сообщение',
    );
    return '$_temp0';
  }

  @override
  String get theyInAnotherCall => 'Собеседник уже в другом звонке';

  @override
  String get callsOnlyForTwo => 'Звонки есть только в чатах на двоих';

  @override
  String get couldNotCall => 'Не удалось позвонить';

  @override
  String get couldNotCallMic => 'Не удалось позвонить: разрешите микрофон';

  @override
  String get answeredElsewhere => 'Принят на другом устройстве';

  @override
  String get allowCameraForVideo => 'Разрешите камеру, чтобы показывать видео';

  @override
  String get noAnswer => 'Нет ответа';

  @override
  String get account => 'Аккаунт';

  @override
  String get addPhoneNumber => 'Добавить номер телефона';

  @override
  String get numberWord => 'номер';

  @override
  String get numberSavedEnterName => 'Номер сохранён. Теперь введите имя';

  @override
  String get phoneAdded => 'Номер телефона добавлен';

  @override
  String get restoreAccount => 'Восстановить аккаунт';

  @override
  String get phoneNumber => 'Номер телефона';

  @override
  String enterCodeSentTo(String phone) {
    return 'Введите код, который мы отправили на $phone';
  }

  @override
  String get restorePhoneHint =>
      'Введите номер, который вы добавили в аккаунт. Ваше имя и чаты вернутся.';

  @override
  String get addPhoneHint =>
      'Добавьте номер, чтобы сохранить имя и чаты при переустановке или смене телефона.';

  @override
  String get onlyYouSeeNumber => 'Ваш номер видите только вы.';

  @override
  String get invalidPhone => 'Неверный номер телефона';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get sendCode => 'Отправить код';

  @override
  String get changeNumber => 'Изменить номер';

  @override
  String resendIn(int seconds) {
    return 'Повторно через $seconds с';
  }

  @override
  String get resendCode => 'Отправить код ещё раз';

  @override
  String get welcome => 'Добро пожаловать в SKap';

  @override
  String get onboardingText =>
      'Войдите, чтобы начать. Имя и чаты хранятся в вашем аккаунте — на любом телефоне.';

  @override
  String get onboardingHeadline =>
      'Чаты, в которые входят\nпо коду из шести букв';

  @override
  String get onboardingPullHint => 'Потяните каплю вверх';

  @override
  String get continueWithGoogle => 'Продолжить с Google';

  @override
  String get continueWithApple => 'Продолжить с Apple';

  @override
  String get addGoogleAccount => 'Добавить аккаунт Google';

  @override
  String get googleInUseMessage =>
      'Этот аккаунт Google уже привязан к другому аккаунту SKap. Если войти в него, он заменит ваш текущий аккаунт на этом телефоне, и его чаты здесь больше не будут доступны.';

  @override
  String get errUseGoogle =>
      'С этой почтой уже есть аккаунт SKap. Войдите через Google';

  @override
  String get couldNotOpenChat => 'Не удалось открыть чат';

  @override
  String get noOneHasCode =>
      'Ни у кого нет такого кода. Проверьте и попробуйте снова.';

  @override
  String get message => 'Написать';

  @override
  String get chooseNewPhoto => 'Выбрать новое фото';

  @override
  String get couldNotRemovePhoto => 'Не удалось удалить фото';

  @override
  String get signOutTitle => 'Выйти?';

  @override
  String get signOutBody =>
      'Ваши чаты останутся в аккаунте. Войдите тем же способом, чтобы вернуть их, или с другим аккаунтом.';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountTitle => 'Удалить аккаунт?';

  @override
  String get deleteAccountBody =>
      'Ваш профиль, созданные вами чаты и все сообщения, фото и голосовые, которые вы отправили, удалятся у всех. Это нельзя отменить.';

  @override
  String get couldNotDeleteAccount =>
      'Не удалось удалить аккаунт. Проверьте интернет и попробуйте ещё раз.';

  @override
  String get privacyPolicy => 'Политика конфиденциальности';

  @override
  String get report => 'Пожаловаться';

  @override
  String get reportTitle => 'Что не так?';

  @override
  String get reportNote =>
      'Жалобу видим только мы: человеку о ней не сообщат. Мы рассматриваем жалобы в течение 24 часов.';

  @override
  String get reasonSpam => 'Спам или мошенничество';

  @override
  String get reasonHarassment => 'Оскорбления или травля';

  @override
  String get reasonHate => 'Язык вражды';

  @override
  String get reasonSexual => 'Сексуальный контент';

  @override
  String get reasonViolence => 'Насилие или угрозы';

  @override
  String get reasonSelfHarm => 'Самоповреждение';

  @override
  String get reasonIllegal => 'Что-то незаконное';

  @override
  String get reasonOther => 'Другое';

  @override
  String alsoBlock(String name) {
    return 'Также заблокировать $name';
  }

  @override
  String get reportSent => 'Спасибо. Рассмотрим в течение 24 часов.';

  @override
  String get couldNotReport =>
      'Не удалось отправить жалобу. Попробуйте ещё раз.';

  @override
  String get block => 'Заблокировать';

  @override
  String get unblock => 'Разблокировать';

  @override
  String blockTitle(String name) {
    return 'Заблокировать $name?';
  }

  @override
  String get blockBody =>
      'Вы не будете видеть сообщения этого человека и получать его звонки. Ему об этом не сообщат.';

  @override
  String blockedToast(String name) {
    return '$name заблокирован(а)';
  }

  @override
  String unblockedToast(String name) {
    return '$name разблокирован(а)';
  }

  @override
  String get couldNotBlock => 'Не удалось заблокировать. Попробуйте ещё раз.';

  @override
  String get couldNotUnblock =>
      'Не удалось разблокировать. Попробуйте ещё раз.';

  @override
  String get blockedPeople => 'Заблокированные';

  @override
  String get noBlockedPeople => 'Вы никого не блокировали';

  @override
  String get termsOfUse => 'Условия использования';

  @override
  String get termsLink => 'Условиями использования';

  @override
  String get privacyLink => 'Политикой конфиденциальности';

  @override
  String agreeToTerms(String terms, String privacy) {
    return 'Продолжая, вы соглашаетесь с $terms и $privacy.';
  }

  @override
  String get nameSaved => 'Имя сохранено';

  @override
  String get noNameYet => 'Имя не указано';

  @override
  String get yourCode => 'Ваш код';

  @override
  String get yourName => 'Ваше имя';

  @override
  String get enterYourName => 'Введите имя';

  @override
  String get appearance => 'Оформление';

  @override
  String get language => 'Язык';

  @override
  String get ringtone => 'Мелодия звонка';

  @override
  String get ringtoneSystem => 'Мелодия телефона';

  @override
  String get ringtoneFromPhone => 'Из мелодий телефона';

  @override
  String get ringtoneFromFile => 'Свой файл';

  @override
  String get ringtoneHint =>
      'Звонки из SKap будут звучать выбранной здесь мелодией, обычные звонки телефона — своей.';

  @override
  String get ringtoneIosHint =>
      'На iPhone звонки из SKap звучат мелодией, выбранной в Настройки → Звуки, тактильные сигналы.';

  @override
  String get messageSound => 'Звук сообщений';

  @override
  String get messageSoundSystem => 'Звук уведомлений телефона';

  @override
  String get messageSoundFromPhone => 'Из звуков телефона';

  @override
  String get messageSoundHint =>
      'Так будут звучать новые сообщения SKap, у других приложений звук останется своим.';

  @override
  String get messageSoundIosHint =>
      'Так будут звучать новые сообщения SKap, у других приложений звук останется своим. Файл обрезается до 30 секунд.';

  @override
  String get soundSent => 'Звук отправки';

  @override
  String get soundReceived => 'Звук новых сообщений';

  @override
  String get soundTyping => 'Звук «печатает»';

  @override
  String get create => 'Создать';

  @override
  String get enterChatName => 'Введите название чата';

  @override
  String get moveAndPinch => 'Двигайте и масштабируйте, чтобы вписать в круг';

  @override
  String get deleteChatTitle => 'Удалить чат?';

  @override
  String get leaveChatTitle => 'Покинуть чат?';

  @override
  String deleteChatBody(String title) {
    return '«$title» и все его сообщения будут удалены у всех. Это нельзя отменить.';
  }

  @override
  String leaveChatBody(String title) {
    return 'Вы покинете «$title». Вернуться можно по коду чата.';
  }

  @override
  String get leave => 'Покинуть';

  @override
  String get incomingCalls => 'Входящие звонки';

  @override
  String get missedCalls => 'Пропущенные звонки';

  @override
  String get callInProgress => 'Идёт звонок';

  @override
  String get hangUp => 'Завершить';

  @override
  String get slotAccent => 'Акцент';

  @override
  String get slotAccentHint => 'Кнопки, выделение, статус «в сети»';

  @override
  String get slotBackground => 'Фон';

  @override
  String get slotBackgroundHint => 'Под чатами и сообщениями';

  @override
  String get slotCards => 'Карточки';

  @override
  String get slotCardsHint => 'Пузыри, поля и панели';

  @override
  String get slotMyMessages => 'Мои сообщения';

  @override
  String get slotMyMessagesHint => 'Пузыри ваших сообщений';

  @override
  String get slotTheirMessages => 'Сообщения собеседника';

  @override
  String get slotTheirMessagesHint => 'Пузыри сообщений других участников';

  @override
  String get slotChatBackground => 'Цвет фона';

  @override
  String get slotChatBackgroundHint => 'За сообщениями в этом чате';

  @override
  String get colorPaletteTitle => 'Любой цвет';

  @override
  String get languageSystem => 'Как на телефоне';

  @override
  String get edited => 'изменено';

  @override
  String get owner => 'владелец';

  @override
  String get noMessagesHint => 'Напишите первое сообщение';

  @override
  String get noPhotosHint => 'Здесь будут фото из этого чата';

  @override
  String get noVoiceHint => 'Здесь будут голосовые из этого чата';

  @override
  String get noBlockedPeopleHint => 'Здесь будут люди, которых вы заблокируете';

  @override
  String get tryAgain => 'Повторить';

  @override
  String get watchingYouTube => 'Смотрят YouTube';

  @override
  String get scanQr => 'Сканировать QR';

  @override
  String get scanQrHint => 'Наведите камеру на QR-код SKap';

  @override
  String get notSinaiQr => 'Это не код SKap';

  @override
  String get ownQrCode => 'Это ваш собственный код';

  @override
  String get noCameraForQr =>
      'Нет доступа к камере. Разрешите его в настройках телефона.';

  @override
  String get qrCode => 'QR-код';

  @override
  String get todoList => 'Список дел';

  @override
  String get todoHint => 'Новое дело';

  @override
  String get todoTitle => 'Название (необязательно)';

  @override
  String get todoEmpty => 'Пока пусто';

  @override
  String get todoFailed => 'Не удалось изменить список';

  @override
  String get pin => 'Закрепить';

  @override
  String get unpin => 'Открепить';

  @override
  String get pinFailed => 'Не удалось изменить закреплённое сообщение';

  @override
  String get pinned => 'Закреплённые';

  @override
  String get pinnedEmpty => 'Пока ничего не закреплено';

  @override
  String get poll => 'Опрос';

  @override
  String get pollQuestion => 'Вопрос';

  @override
  String pollOption(int n) {
    return 'Вариант $n';
  }

  @override
  String get pollStart => 'Начать';

  @override
  String get pollNew => 'Новый опрос';

  @override
  String get pollEnd => 'Завершить';

  @override
  String pollVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count голоса',
      many: '$count голосов',
      few: '$count голоса',
      one: '$count голос',
      zero: 'Пока никто не голосовал',
    );
    return '$_temp0';
  }

  @override
  String get pollFailed => 'Не удалось изменить опрос';

  @override
  String get pollNeedsMore => 'Напишите вопрос и хотя бы два варианта';

  @override
  String get alarmMenu => 'Таймер и будильник';

  @override
  String get timer => 'Таймер';

  @override
  String get alarm => 'Будильник';

  @override
  String get alarmLabelHint => 'Надпись (необязательно)';

  @override
  String get alarmStart => 'Запустить';

  @override
  String get alarmCancel => 'Отменить';

  @override
  String get alarmClear => 'Убрать';

  @override
  String get alarmPickTime => 'Выбрать время';

  @override
  String alarmIn(String time) {
    return 'через $time';
  }

  @override
  String alarmRang(String time) {
    return 'Сработал в $time';
  }

  @override
  String get alarmTimeUp => 'Время вышло!';

  @override
  String get alarmStop => 'Выключить';

  @override
  String get alarmOpenChat => 'Открыть чат';

  @override
  String get alarmFailed => 'Не удалось поставить будильник';

  @override
  String get folderMain => 'Главная';

  @override
  String get newFolder => 'Создать папку';

  @override
  String get folderName => 'Название папки';

  @override
  String get folderChats => 'Чаты в папке';

  @override
  String get moveToFolder => 'В папку';

  @override
  String get deleteFolder => 'Удалить папку?';

  @override
  String get deleteFolderMessage => 'Чаты из неё вернутся в главный список.';

  @override
  String get folderFailed => 'Не удалось сохранить папку';

  @override
  String get folderEmpty => 'Здесь пока пусто';

  @override
  String get folderEmptyHint =>
      'Зажмите чат в главном списке и выберите эту папку';

  @override
  String get allInFolders => 'Все чаты разложены по папкам';

  @override
  String get attachPdf => 'Файл PDF';

  @override
  String get fileTooBig => 'Файл больше 5 МБ';

  @override
  String get sendingFile => 'Отправляю файл…';

  @override
  String get couldNotSendFile => 'Не удалось отправить файл';

  @override
  String get couldNotOpenFile => 'Не удалось открыть файл';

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
  String get reactionStyle => 'Реакции';

  @override
  String get reactionStyleHint =>
      'Как реакции выглядят в этом чате. Только у вас.';

  @override
  String get reactionsBackdrop => 'Фоном сообщения';

  @override
  String get reactionsChips => 'Кружком снизу';

  @override
  String get battleship => 'Морской бой';

  @override
  String get seaPlaceShips => 'Расставьте корабли';

  @override
  String get seaShuffle => 'Перемешать';

  @override
  String get seaReady => 'Готов';

  @override
  String get seaOpponentPlacing => 'Соперник расставляет корабли';

  @override
  String get seaMyField => 'Моё поле';

  @override
  String get seaTheirField => 'Соперник';

  @override
  String get blotTitle => 'Базар Блот';

  @override
  String get blotUs => 'Мы';

  @override
  String get blotThem => 'Они';

  @override
  String blotGoal(int points) {
    return 'до $points';
  }

  @override
  String get blotContra => 'Контра';

  @override
  String get blotPass => 'Пас';

  @override
  String get blotBid => 'Заказать';

  @override
  String get blotYourBid => 'Ваш заказ';

  @override
  String get blotCurrentBid => 'Ставка';

  @override
  String get blotNoBidYet => 'Ставок пока нет';

  @override
  String get blotCapot => 'Капут';

  @override
  String get blotNoTrump => 'БК';

  @override
  String get blotYourTurn => 'Ваш ход';

  @override
  String blotFollowSuit(String suit) {
    return 'в масть $suit';
  }

  @override
  String blotTrickTo(String name) {
    return 'Взятку берёт $name';
  }

  @override
  String get blotLastTrick => 'Прошлая взятка';

  @override
  String get blotTricks => 'Взятки';

  @override
  String get blotTableColors => 'Цвет стола';

  @override
  String get blotPaletteTiffany => 'Тиффани';

  @override
  String get blotPaletteFelt => 'Сукно';

  @override
  String get blotPaletteNight => 'Ночь';

  @override
  String get blotNewDeal => 'Новая раздача';

  @override
  String blotBidding(int n) {
    return 'Базар · раздача $n';
  }

  @override
  String get blotYourCall => 'Ваше слово';

  @override
  String get blotPartner => 'партнёр';

  @override
  String get blotPhraseNice => 'Хорош!';

  @override
  String get blotPhraseGo => 'Давай!';

  @override
  String get blotPhraseOops => 'Эх…';

  @override
  String get blotPhraseThink => 'Думай';

  @override
  String get blotBidLess => 'Меньше';

  @override
  String get blotBidMore => 'Больше';

  @override
  String get blotSpades => 'Пики';

  @override
  String get blotHearts => 'Червы';

  @override
  String get blotDiamonds => 'Бубны';

  @override
  String get blotClubs => 'Трефы';

  @override
  String get blotSettings => 'Настройки игры';

  @override
  String get blotRecontra => 'Реконтра';

  @override
  String get blotCapotShort => 'КП';

  @override
  String get blotCards => 'Карты';

  @override
  String get blotDeckEnglish => 'Английские';

  @override
  String get blotDeckFrench => 'Французские';

  @override
  String get blotDeckSimple => 'Простые';

  @override
  String get blotTerz => 'Терц';

  @override
  String get blotFour => '4 карты';

  @override
  String get blotBlot => 'Блот';

  @override
  String get blotDealMade => 'Заказ сыгран';

  @override
  String get blotDealFailed => 'Заказ не сыгран';

  @override
  String get blotScoreBid => 'Заказ';

  @override
  String get blotScorePoints => 'Очки';

  @override
  String get blotScoreTotal => 'Итого';

  @override
  String get blotGameOver => 'Игра окончена';

  @override
  String get blotNewGame => 'Новая игра';

  @override
  String get blotAllPassed => 'Все пас';

  @override
  String get blotAnnounce => 'Объявить:';

  @override
  String get blotPickSeat => 'Нажмите на свободное место';

  @override
  String get blotInProgress => 'Идёт игра в блот';

  @override
  String get blotOpenTable => 'Открыть стол';

  @override
  String get blotReady => 'Готов';

  @override
  String get blotJoin => 'Играю';

  @override
  String get blotRandomHint => 'Места распределятся случайно';

  @override
  String blotReadyCount(int n) {
    return 'Готовы: $n из 4';
  }

  @override
  String get blotSeatsPick => 'Выбор мест';

  @override
  String get blotSeatsRandom => 'Случайные места';

  @override
  String get blotDeclare => 'Объявить';

  @override
  String get blotNoDeclare => 'Не объявлять';

  @override
  String get blotEnded => 'Игра завершена';

  @override
  String blotYouHave(String combos) {
    return 'У вас: $combos';
  }

  @override
  String get removedFromChat => 'Владелец удалил вас из этого чата';

  @override
  String removedCaps(int count) {
    return 'УДАЛЁННЫЕ · $count';
  }

  @override
  String get letBack => 'Вернуть';

  @override
  String letBackDone(String name) {
    return '$name снова может войти по коду';
  }

  @override
  String get couldNotLetBack => 'Не удалось вернуть участника';

  @override
  String get accountBanned => 'Этот аккаунт заблокирован за нарушение правил';

  @override
  String get tryAgainInMinute => 'Попробуйте через минуту';

  @override
  String get notifications => 'Уведомления';

  @override
  String get unmute => 'Включить звук';

  @override
  String get muteFor1Hour => 'На 1 час';

  @override
  String get muteFor8Hours => 'На 8 часов';

  @override
  String get muteFor1Week => 'На неделю';

  @override
  String get muteForever => 'Навсегда';

  @override
  String get notificationsOn => 'Включены';

  @override
  String mutedUntil(String time) {
    return 'Выключены до $time';
  }

  @override
  String get mutedForever => 'Выключены';

  @override
  String get mutedChat => 'Без звука';

  @override
  String get couldNotMute => 'Не удалось изменить уведомления';

  @override
  String get pinnedChat => 'Закреплён';

  @override
  String get tooManyPinned => 'Закрепить можно до 5 чатов';

  @override
  String get couldNotPinChat => 'Не удалось закрепить чат';

  @override
  String get attachFile => 'Файл';

  @override
  String get shareTo => 'Отправить в…';

  @override
  String sentTo(String title) {
    return 'Отправлено в «$title»';
  }

  @override
  String get couldNotShare => 'Не удалось отправить';

  @override
  String get select => 'Выбрать';

  @override
  String selectedCount(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get deleteForMe => 'Удалить у меня';

  @override
  String get deleteForEveryone => 'Удалить у всех';

  @override
  String deleteMessagesTitle(int count) {
    return 'Удалить сообщения: $count?';
  }

  @override
  String get deleteForMeBody => 'Оно исчезнет только у вас.';

  @override
  String get markAsRead => 'Прочитано';

  @override
  String get admin => 'админ';

  @override
  String get makeAdmin => 'Сделать админом';

  @override
  String get removeAdmin => 'Снять права админа';

  @override
  String get removeFromChat => 'Удалить из чата';

  @override
  String get couldNotChangeAdmin => 'Не удалось изменить админов';

  @override
  String get groupDescription => 'Описание';

  @override
  String get addDescription => 'Добавить описание';

  @override
  String get couldNotSaveDescription => 'Не удалось сохранить описание';

  @override
  String get muteChat => 'Без звука';

  @override
  String get aboutYou => 'О себе';

  @override
  String get aboutHint => 'Пару слов о себе';

  @override
  String get aboutSaved => 'Сохранено';

  @override
  String get couldNotSaveAbout => 'Не удалось сохранить';

  @override
  String get chatSettings => 'Настройки чата';

  @override
  String get gameInProgress => 'Здесь уже играют двое других';

  @override
  String get callAction => 'Позвонить';

  @override
  String get videoAction => 'Видео';

  @override
  String get sharedMedia => 'Фото, голосовые и файлы';

  @override
  String groupsTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Вы вместе в $count группах',
      many: 'Вы вместе в $count группах',
      few: 'Вы вместе в $count группах',
      one: 'Вы вместе в $count группе',
    );
    return '$_temp0';
  }

  @override
  String get liveTyping => 'Живой набор';

  @override
  String get liveTypingHint =>
      'В личных чатах вы видите, что печатает собеседник, а он видит ваш текст, если он тоже включил это. Выключено: никто не видит чужой текст, только «печатает…».';

  @override
  String get liveTypingNotice =>
      'Живой набор включён: в личных чатах собеседник видит ваш текст, пока вы печатаете, если у него он тоже включён. Отключить можно в профиле.';

  @override
  String get shareMyCode => 'Поделиться своим кодом';

  @override
  String get tipPullNotch => 'Потяните вниз: игры, YouTube и другое';

  @override
  String get tipSwipeReply =>
      'Проведите по сообщению вправо, чтобы ответить на него';

  @override
  String get tipDoubleTapLike =>
      'Коснитесь сообщения дважды, чтобы поставить лайк';

  @override
  String get tipHoldMenu =>
      'Удерживайте сообщение, чтобы скопировать, переслать, закрепить или удалить его';

  @override
  String tipOf(int index, int count) {
    return 'Подсказка $index из $count';
  }

  @override
  String get gotIt => 'Понятно';

  @override
  String get profileSectionYou => 'Вы';

  @override
  String get privacy => 'Приватность';

  @override
  String get chatIsCodeTitle => 'Чат — это код из 6 букв';

  @override
  String get chatIsCodeBody =>
      'Получили код от друга — введите его, чтобы войти. Дайте свой код другим, чтобы вам могли написать.';

  @override
  String get enterChatCode => 'Войти по коду';

  @override
  String get joinGroupHint => 'Участники увидят ваше имя и фото';

  @override
  String get codeFieldLabel => 'Код чата или профиля';

  @override
  String get codeFieldHint => 'Код';

  @override
  String get codeKindsHint => '6 символов — группа, 8 — профиль человека';

  @override
  String get alreadyMember => 'Вы уже в этом чате';

  @override
  String get groupLabel => 'Группа';

  @override
  String get whoCanJoin => 'Кто может вступить';

  @override
  String get privateGroup => 'Приватная группа';

  @override
  String get privateGroupHint =>
      'Вступить и читать сообщения могут только те, кого примете вы или админ';

  @override
  String get openGroupHint => 'Любой с кодом может читать сообщения и вступить';

  @override
  String get privateGroupGuestHint =>
      'Это приватная группа. Попросите вступить, чтобы видеть сообщения';

  @override
  String get askToJoinHint => 'Владелец или админ увидит вашу заявку';

  @override
  String get joinRequestSentHint =>
      'Заявка отправлена. Вы получите уведомление, когда вас примут';

  @override
  String get joinRequestDeclinedHint =>
      'Заявку отклонили. Попросить снова можно через сутки';

  @override
  String get cancelJoinRequest => 'Заявка отправлена · Отменить';

  @override
  String get requestToJoin => 'Попросить вступить';

  @override
  String get joinRequests => 'Заявки на вступление';

  @override
  String get noJoinRequests => 'Заявок нет';

  @override
  String joinRequestsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ждут',
      many: '$count ждут',
      few: '$count ждут',
      one: '$count ждёт',
    );
    return '$_temp0';
  }

  @override
  String joinRequestAccepted(String name) {
    return '$name теперь в группе';
  }

  @override
  String get pinChat => 'Закрепить';

  @override
  String get unpinChat => 'Открепить';

  @override
  String get hideChat => 'Скрыть чат';

  @override
  String get unhideChat => 'Показывать в списке';

  @override
  String get hideChatTitle => 'Скрыть чат';

  @override
  String get hideChatExplain =>
      'Придумайте пароль или секретное слово. Чат пропадёт из списка, папок и уведомлений; чтобы найти его, введите это слово в поиске чатов. Собеседники ничего не узнают.';

  @override
  String get secretWordHint => 'Секретное слово';

  @override
  String get chatHidden => 'Чат скрыт. Введите слово в поиске, чтобы найти его';

  @override
  String get chatUnhidden => 'Чат снова в списке';

  @override
  String get couldNotHideChat => 'Не удалось изменить чат';

  @override
  String get hiddenChat => 'Скрыт';

  @override
  String get hiddenChatHint =>
      'Виден только по секретному слову в поиске чатов';

  @override
  String get searchYoutube => 'Поиск на YouTube';

  @override
  String get searchYoutubeHint =>
      'Напишите, что найти, и нажмите «Поиск» на клавиатуре';

  @override
  String get continueOnYoutube => 'Продолжаем на YouTube';

  @override
  String get openYoutube => 'Открыть YouTube';

  @override
  String get videoOnlyOnYoutube => 'Это видео можно смотреть только на YouTube';

  @override
  String get liveNow => 'ЭФИР';

  @override
  String get youtubeSite => 'YouTube';
}
