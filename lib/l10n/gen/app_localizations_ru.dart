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
  String get appColors => 'Цвета приложения';

  @override
  String get noMessagesYet => 'Сообщений пока нет';

  @override
  String get newChat => 'Новый чат';

  @override
  String get newMessage => 'Новое сообщение';

  @override
  String get createChat => 'Создать чат';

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
    return 'Этот $what уже привязан к другому аккаунту Sinai. Если войти в него, он заменит ваш текущий аккаунт на этом телефоне, и его чаты здесь больше не будут доступны.';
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
      'Эта версия Sinai больше не работает. Обновите приложение, чтобы продолжить общение.';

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
  String get tapToPasteYoutube => 'Нажмите, чтобы вставить ссылку на YouTube';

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
      'Участник потеряет доступ к чату. Он сможет снова войти по коду.';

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
  String shareChatText(String name, String code) {
    return 'Заходи в мой чат «$name» в Sinai. Код чата: $code';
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
  String get joinChat => 'Войти в чат';

  @override
  String get joinChatCaption =>
      'Спросите у кого-нибудь из чата его код из 6 символов.';

  @override
  String get join => 'Войти';

  @override
  String get chatCode => 'Код чата';

  @override
  String get orMakeYourOwn => 'Или создайте свой';

  @override
  String get makeOwnCaption =>
      'Вы получите код, которым поделитесь с теми, кого хотите позвать.';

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
  String get accountCaption =>
      'Через это вы входите. После переустановки или на новом телефоне по нему вернутся ваше имя и чаты. Видно только вам.';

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
  String get welcome => 'Добро пожаловать в Sinai';

  @override
  String get onboardingText =>
      'Войдите, чтобы начать. Имя и чаты хранятся в вашем аккаунте — на любом телефоне.';

  @override
  String get continueWithGoogle => 'Продолжить с Google';

  @override
  String get couldNotOpenChat => 'Не удалось открыть чат';

  @override
  String get messageSomeone => 'Написать кому-то';

  @override
  String get messageSomeoneCaption =>
      'Спросите у человека его код. Он есть у него в профиле.';

  @override
  String get theirCode => 'Код человека';

  @override
  String get noOneHasCode =>
      'Ни у кого нет такого кода. Проверьте и попробуйте снова.';

  @override
  String get thisIsYou => 'Это вы';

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
      'Ваши чаты останутся в аккаунте. Войдите с тем же аккаунтом Google, чтобы вернуть их, или с другим.';

  @override
  String get nameSaved => 'Имя сохранено';

  @override
  String get noNameYet => 'Имя не указано';

  @override
  String get yourCode => 'Ваш код';

  @override
  String get yourCodeCaption =>
      'По этому коду вам пишут. Поделитесь им с теми, с кем хотите общаться.';

  @override
  String get yourName => 'Ваше имя';

  @override
  String get enterYourName => 'Введите имя';

  @override
  String get yourNameCaption =>
      'Это имя видно рядом с вашими новыми сообщениями. У уже отправленных останется старое.';

  @override
  String get appearance => 'Оформление';

  @override
  String get appearanceCaption =>
      'Цвета и язык всего приложения. У каждого чата могут быть свои цвета сообщений: чат → Цвета чата.';

  @override
  String get language => 'Язык';

  @override
  String get chatNameCaption =>
      'Его видят все в чате. Его можно изменить позже.';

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
  String get slotText => 'Текст';

  @override
  String get slotTextHint => 'Текст сообщений и заголовки в этом чате';

  @override
  String get languageSystem => 'Как на телефоне';

  @override
  String get languageCaption => 'Язык приложения. Сообщения не переводятся.';

  @override
  String get edited => 'изменено';

  @override
  String get owner => 'владелец';
}
