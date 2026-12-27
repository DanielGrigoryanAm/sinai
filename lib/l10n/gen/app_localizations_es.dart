// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get close => 'Cerrar';

  @override
  String get back => 'Atrás';

  @override
  String get clear => 'Borrar';

  @override
  String get paste => 'Pegar';

  @override
  String get reset => 'Restablecer';

  @override
  String get copy => 'Copiar';

  @override
  String get copied => 'Copiado';

  @override
  String get share => 'Compartir';

  @override
  String get edit => 'Editar';

  @override
  String get done => 'Listo';

  @override
  String get remove => 'Quitar';

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get accept => 'Aceptar';

  @override
  String get decline => 'Rechazar';

  @override
  String get search => 'Buscar';

  @override
  String get noConnection => 'Sin conexión';

  @override
  String get someone => 'Alguien';

  @override
  String get you => 'Tú';

  @override
  String get online => 'en línea';

  @override
  String get noName => 'Sin nombre';

  @override
  String get today => 'Hoy';

  @override
  String get yesterday => 'Ayer';

  @override
  String get photo => 'Foto';

  @override
  String get voiceMessage => 'Mensaje de voz';

  @override
  String get call => 'Llamada';

  @override
  String get videoCall => 'Videollamada';

  @override
  String get sending => 'Enviando…';

  @override
  String get chatCodeCaps => 'CÓDIGO DEL CHAT';

  @override
  String get chatColors => 'Colores del chat';

  @override
  String get chatWallpaper => 'Patrón de fondo';

  @override
  String get chatWallpaperHint =>
      'Un dibujo sobre el fondo del chat. Elige uno listo o crea el tuyo con emojis: escribe algunos emojis y toca Generar.';

  @override
  String get wallpaperEmojiHint => 'Escribe emojis, p. ej. 🐱🌙⭐';

  @override
  String get wallpaperGenerate => 'Generar';

  @override
  String get wallpaperNeedEmoji => 'Añade al menos un emoji';

  @override
  String get appColors => 'Colores de la app';

  @override
  String get glassDesign => 'Diseño de cristal';

  @override
  String get glassDesignHint =>
      'Desactivado: paneles blancos sencillos, sin desenfoque. Pruébalo si la app va lenta.';

  @override
  String get colorSets => 'Juegos de colores';

  @override
  String get colorSetsHint =>
      'Toca un círculo para cambiar a la vez el acento, el fondo y las tarjetas. El último es para tus propios colores.';

  @override
  String get colorSetsCustomHint =>
      'Tus propios colores: elige cada uno abajo o toca un juego.';

  @override
  String get noMessagesYet => 'Aún no hay mensajes';

  @override
  String get newChat => 'Nuevo chat';

  @override
  String get newGroup => 'Nuevo grupo';

  @override
  String get chatName => 'Nombre del chat';

  @override
  String get profile => 'Perfil';

  @override
  String get removePhoto => 'Quitar foto';

  @override
  String get couldNotChangePhoto => 'No se pudo cambiar la foto';

  @override
  String get yourTurn => 'Tu turno';

  @override
  String get theirTurn => 'Turno del rival';

  @override
  String get waitingForPlayer => 'Esperando a un jugador';

  @override
  String get watching => 'Estás mirando';

  @override
  String get draw => 'Empate';

  @override
  String get youWon => '¡Has ganado! 🎉';

  @override
  String get youLost => 'Has perdido';

  @override
  String get ticTacToe => 'Tres en raya';

  @override
  String get pause => 'Pausa';

  @override
  String get play => 'Reproducir';

  @override
  String get callEnded => 'Llamada finalizada';

  @override
  String get couldNotConnect => 'No se pudo conectar';

  @override
  String get connectionLost => 'Conexión perdida';

  @override
  String get declined => 'Rechazada';

  @override
  String get canceled => 'Cancelada';

  @override
  String get alreadyInCall => 'Ya estás en una llamada';

  @override
  String typingName(String name) {
    return '$name está escribiendo…';
  }

  @override
  String get allowPhotosToSave =>
      'Permite el acceso a las fotos para guardar imágenes';

  @override
  String get couldNotSavePhoto => 'No se pudo guardar la foto';

  @override
  String get chatNotFoundGeneric => 'Chat no encontrado';

  @override
  String get waitStillSending => 'Espera un momento, aún se está enviando';

  @override
  String get googleNotSetUp =>
      'El inicio de sesión con Google aún no está configurado para esta app';

  @override
  String get switchAccountTitle => '¿Cambiar de cuenta?';

  @override
  String switchAccountMessage(String what) {
    return 'Este $what ya pertenece a otra cuenta de SKap. Al iniciar sesión con ella, reemplazará tu cuenta actual en este teléfono y sus chats dejarán de estar disponibles aquí.';
  }

  @override
  String get couldNotSignIn => 'No se pudo iniciar sesión. Revisa la conexión';

  @override
  String get newVersionAvailable => 'Hay una nueva versión disponible';

  @override
  String get update => 'Actualizar';

  @override
  String get updateRequired => 'Actualización necesaria';

  @override
  String get versionNoLongerWorks =>
      'Esta versión de SKap ya no funciona. Actualiza la app para seguir chateando.';

  @override
  String get previewHi => '¡Hola! ¿Qué tal?';

  @override
  String get previewGreat => '¡Genial, gracias! 😊';

  @override
  String get googleDidNotConfirm => 'Google no confirmó la cuenta';

  @override
  String get couldNotSendCode => 'No se pudo enviar el código';

  @override
  String get notSignedIn => 'No has iniciado sesión';

  @override
  String get errInvalidPhone => 'Este número de teléfono no es válido';

  @override
  String get errWrongCode => 'Código incorrecto';

  @override
  String get errCodeExpired => 'El código ha caducado. Pide uno nuevo';

  @override
  String get errTooManyAttempts => 'Demasiados intentos. Inténtalo más tarde';

  @override
  String get errSmsLimit => 'Límite de SMS alcanzado. Inténtalo más tarde';

  @override
  String get errNoInternet => 'Sin conexión a Internet';

  @override
  String get errSignInNotEnabled =>
      'Este método de inicio de sesión aún no está activado para esta app';

  @override
  String get errAccountDisabled => 'Esta cuenta está desactivada';

  @override
  String get errAlreadyLinked => 'Ya está añadido a tu cuenta';

  @override
  String get errSomethingWrong => 'Algo salió mal';

  @override
  String forwardingTo(String title) {
    return 'Reenviando a $title…';
  }

  @override
  String forwardedTo(String title) {
    return 'Reenviado a $title';
  }

  @override
  String get couldNotForward => 'No se pudo reenviar';

  @override
  String get forwardTo => 'Reenviar a';

  @override
  String get checkmateWon => 'Jaque mate — ¡has ganado! 🎉';

  @override
  String get checkmateLost => 'Jaque mate — has perdido';

  @override
  String get checkYourTurn => '¡Jaque! Tu turno';

  @override
  String get promoteTo => 'Coronar como';

  @override
  String get keepTaking => 'Sigue comiendo';

  @override
  String get releaseToStart => 'Suelta para empezar';

  @override
  String get pullToStartGame => 'Desliza para empezar una partida';

  @override
  String get originalDeleted => 'El mensaje original fue eliminado';

  @override
  String get couldNotLoadOriginal => 'No se pudo cargar el mensaje original';

  @override
  String get couldNotFindOriginal => 'No se encontró el mensaje original';

  @override
  String get deleteMessageTitle => '¿Eliminar el mensaje?';

  @override
  String get deleteMessageBody => 'Se eliminará para todos en este chat.';

  @override
  String get chat => 'Chat';

  @override
  String get latestMessages => 'Últimos mensajes';

  @override
  String get typing => 'escribiendo…';

  @override
  String peopleTyping(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas están escribiendo…',
      one: '$count persona está escribiendo…',
    );
    return '$_temp0';
  }

  @override
  String get onlyYou => 'solo tú';

  @override
  String membersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miembros',
      one: '$count miembro',
    );
    return '$_temp0';
  }

  @override
  String membersOnline(String members, int online) {
    return '$members, $online en línea';
  }

  @override
  String get lastSeenJustNow => 'visto hace un momento';

  @override
  String lastSeenMinutes(int minutes) {
    return 'visto hace $minutes min';
  }

  @override
  String lastSeenToday(String time) {
    return 'visto hoy a las $time';
  }

  @override
  String lastSeenYesterday(String time) {
    return 'visto ayer a las $time';
  }

  @override
  String lastSeenOn(String date) {
    return 'visto el $date';
  }

  @override
  String get copyYoutubeFirst => 'Primero copia un enlace de YouTube';

  @override
  String get couldNotStartVideo => 'No se pudo iniciar el vídeo';

  @override
  String get exitFullScreen => 'Salir de pantalla completa';

  @override
  String get stopWatching => 'Dejar de ver';

  @override
  String get tapToJoin => 'Toca para unirte';

  @override
  String get restart => 'Reiniciar';

  @override
  String get openingFullScreen => 'Abriendo en pantalla completa…';

  @override
  String get pullForFullScreen => 'Desliza hacia abajo para pantalla completa';

  @override
  String get back10Seconds => 'Atrás 10 segundos';

  @override
  String get forward10Seconds => 'Adelante 10 segundos';

  @override
  String get playbackSpeed => 'Velocidad de reproducción';

  @override
  String get subtitles => 'Subtítulos';

  @override
  String get noSubtitles => 'Este vídeo no tiene subtítulos';

  @override
  String get reply => 'Responder';

  @override
  String get forward => 'Reenviar';

  @override
  String get moreReactions => 'Más reacciones';

  @override
  String get games => 'Juegos';

  @override
  String get chess => 'Ajedrez';

  @override
  String get checkers => 'Damas';

  @override
  String get seen => 'Visto';

  @override
  String get sent => 'Enviado';

  @override
  String forwardedFrom(String name) {
    return 'Reenviado de $name';
  }

  @override
  String get callOutgoing => 'Llamada saliente';

  @override
  String get callIncoming => 'Llamada entrante';

  @override
  String get callDeclined => 'Llamada rechazada';

  @override
  String get callCancelled => 'Llamada cancelada';

  @override
  String get callMissed => 'Llamada perdida';

  @override
  String get videoOutgoing => 'Videollamada saliente';

  @override
  String get videoIncoming => 'Videollamada entrante';

  @override
  String get videoDeclined => 'Videollamada rechazada';

  @override
  String get videoCancelled => 'Videollamada cancelada';

  @override
  String get videoMissed => 'Videollamada perdida';

  @override
  String get couldNotPlayVoice => 'No se pudo reproducir el mensaje de voz';

  @override
  String get watchTogether => 'Ver juntos';

  @override
  String get pickSlotThenEmoji => 'Elige un lugar y luego un emoji';

  @override
  String get quickReactions => 'Reacciones rápidas';

  @override
  String get savedToGallery => 'Guardada en la galería';

  @override
  String get notEnoughSpace => 'No hay suficiente espacio';

  @override
  String get saveToGallery => 'Guardar en la galería';

  @override
  String removeMemberTitle(String name) {
    return '¿Quitar a $name?';
  }

  @override
  String get removeMemberBody =>
      'Perderá el acceso a este chat y no podrá volver a unirse con su código hasta que lo readmitas.';

  @override
  String get couldNotRemoveMember => 'No se pudo quitar al miembro';

  @override
  String get couldNotRenameChat => 'No se pudo renombrar el chat';

  @override
  String get changeChatPhoto => 'Cambiar foto del chat';

  @override
  String get renameChat => 'Renombrar chat';

  @override
  String get copyCode => 'Copiar código';

  @override
  String get photosAndVoice => 'Fotos y mensajes de voz';

  @override
  String membersCaps(int count) {
    return 'MIEMBROS · $count';
  }

  @override
  String get deleteChat => 'Eliminar chat';

  @override
  String get leaveChat => 'Salir del chat';

  @override
  String get member => 'Miembro';

  @override
  String nameYou(String name) {
    return '$name (tú)';
  }

  @override
  String removeName(String name) {
    return 'Quitar a $name';
  }

  @override
  String sharePersonText(String link) {
    return 'Escríbeme en SKap: $link';
  }

  @override
  String shareChatText(String name, String link) {
    return 'Únete a mi chat \"$name\" en SKap: $link';
  }

  @override
  String get chatReady => 'Tu chat está listo';

  @override
  String get shareCodeToInvite => 'Comparte este código para invitar a otros';

  @override
  String get enterChat => 'Entrar al chat';

  @override
  String get searchMessages => 'Buscar mensajes';

  @override
  String get couldNotSearch => 'No se pudo buscar';

  @override
  String get checkInternetTryAgain => 'Revisa la conexión e inténtalo de nuevo';

  @override
  String get searchThisChat => 'Buscar en este chat';

  @override
  String get findByWord =>
      'Encuentra cualquier mensaje por una palabra que contenga';

  @override
  String get nothingFound => 'No se encontró nada';

  @override
  String get tryAnotherWord => 'Prueba otra palabra';

  @override
  String get userNotAuthenticated => 'No has iniciado sesión';

  @override
  String get failedSaveName => 'No se pudo guardar el nombre';

  @override
  String get failedCreateChat => 'No se pudo crear el chat';

  @override
  String get failedSendPhoto => 'No se pudo enviar la foto';

  @override
  String get failedSendVoice => 'No se pudo enviar el mensaje de voz';

  @override
  String get media => 'Multimedia';

  @override
  String get photos => 'Fotos';

  @override
  String get voice => 'Voz';

  @override
  String get noPhotosYet => 'Aún no hay fotos';

  @override
  String get noVoiceYet => 'Aún no hay mensajes de voz';

  @override
  String get couldNotLoad => 'No se pudo cargar';

  @override
  String get ringing => 'Llamando…';

  @override
  String get connecting => 'Conectando…';

  @override
  String get reconnecting => 'Reconectando…';

  @override
  String get mute => 'Silenciar';

  @override
  String get camera => 'Cámara';

  @override
  String get flip => 'Girar';

  @override
  String get speaker => 'Altavoz';

  @override
  String get end => 'Colgar';

  @override
  String get allowMicForVoice =>
      'Permite el acceso al micrófono para grabar mensajes de voz';

  @override
  String get couldNotStartRecording => 'No se pudo empezar a grabar';

  @override
  String get couldNotSaveRecording => 'No se pudo guardar la grabación';

  @override
  String get chooseFromGallery => 'Elegir de la galería';

  @override
  String get takePhoto => 'Hacer una foto';

  @override
  String get upTo10Photos => 'Hasta 10 fotos a la vez';

  @override
  String get couldNotOpenPhoto => 'No se pudo abrir la foto';

  @override
  String replyTo(String name) {
    return 'Respuesta a $name';
  }

  @override
  String get editMessage => 'Editar mensaje';

  @override
  String get addCaption => 'Añade un pie de foto...';

  @override
  String get messageHint => 'Mensaje...';

  @override
  String get attachPhoto => 'Adjuntar foto';

  @override
  String get send => 'Enviar';

  @override
  String get recordVoice => 'Grabar mensaje de voz';

  @override
  String get cancelRecording => 'Cancelar grabación';

  @override
  String get recording => 'Grabando…';

  @override
  String get sendVoice => 'Enviar mensaje de voz';

  @override
  String get join => 'Unirse';

  @override
  String get tapAgainToExit => 'Toca otra vez para salir de la app.';

  @override
  String get messages => 'Mensajes';

  @override
  String get searchChats => 'Buscar chats...';

  @override
  String get noChatsYet => 'Aún no hay chats';

  @override
  String get noChatsHint => 'Toca + para empezar un chat o un mensaje';

  @override
  String get refresh => 'Actualizar';

  @override
  String get noChatsFound => 'No se encontraron chats';

  @override
  String get tryDifferentName => 'Prueba otro nombre o código';

  @override
  String get draftLabel => 'Borrador: ';

  @override
  String get unreadMessages => 'Mensajes no leídos';

  @override
  String unreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensajes no leídos',
      one: '$count mensaje no leído',
    );
    return '$_temp0';
  }

  @override
  String get theyInAnotherCall => 'Está en otra llamada';

  @override
  String get callsOnlyForTwo => 'Las llamadas son solo para chats de dos';

  @override
  String get couldNotCall => 'No se pudo llamar';

  @override
  String get couldNotCallMic => 'No se pudo llamar: permite el micrófono';

  @override
  String get answeredElsewhere => 'Respondida en otro dispositivo';

  @override
  String get allowCameraForVideo => 'Permite la cámara para mostrar tu vídeo';

  @override
  String get noAnswer => 'Sin respuesta';

  @override
  String get account => 'Cuenta';

  @override
  String get addPhoneNumber => 'Añadir número de teléfono';

  @override
  String get numberWord => 'número';

  @override
  String get numberSavedEnterName => 'Número guardado. Ahora escribe tu nombre';

  @override
  String get phoneAdded => 'Número de teléfono añadido';

  @override
  String get restoreAccount => 'Restaurar cuenta';

  @override
  String get phoneNumber => 'Número de teléfono';

  @override
  String enterCodeSentTo(String phone) {
    return 'Escribe el código que enviamos a $phone';
  }

  @override
  String get restorePhoneHint =>
      'Escribe el número que añadiste a tu cuenta. Tu nombre y tus chats volverán.';

  @override
  String get addPhoneHint =>
      'Añade tu número para conservar tu nombre y tus chats si reinstalas la app o cambias de teléfono.';

  @override
  String get onlyYouSeeNumber => 'Solo tú ves tu número.';

  @override
  String get invalidPhone => 'Número de teléfono no válido';

  @override
  String get confirm => 'Confirmar';

  @override
  String get sendCode => 'Enviar código';

  @override
  String get changeNumber => 'Cambiar número';

  @override
  String resendIn(int seconds) {
    return 'Reenviar en $seconds s';
  }

  @override
  String get resendCode => 'Reenviar código';

  @override
  String get welcome => 'Bienvenido an SKap';

  @override
  String get onboardingText =>
      'Inicia sesión para empezar. Tu nombre y tus chats se quedan en tu cuenta, en cualquier teléfono.';

  @override
  String get onboardingHeadline =>
      'Chats a los que se entra\ncon un código de seis letras';

  @override
  String get onboardingPullHint => 'Arrastra la gota hacia arriba';

  @override
  String get continueWithGoogle => 'Continuar con Google';

  @override
  String get continueWithApple => 'Continuar con Apple';

  @override
  String get addGoogleAccount => 'Añadir cuenta de Google';

  @override
  String get googleInUseMessage =>
      'Esta cuenta de Google ya pertenece a otra cuenta de SKap. Al iniciar sesión con ella, reemplazará tu cuenta actual en este teléfono y sus chats dejarán de estar disponibles aquí.';

  @override
  String get errUseGoogle =>
      'Este correo ya tiene una cuenta de SKap. Inicia sesión con Google';

  @override
  String get couldNotOpenChat => 'No se pudo abrir el chat';

  @override
  String get noOneHasCode =>
      'Nadie tiene este código. Revísalo e inténtalo de nuevo.';

  @override
  String get message => 'Escribir';

  @override
  String get chooseNewPhoto => 'Elegir una foto nueva';

  @override
  String get couldNotRemovePhoto => 'No se pudo quitar la foto';

  @override
  String get signOutTitle => '¿Cerrar sesión?';

  @override
  String get signOutBody =>
      'Tus chats se quedan en tu cuenta. Inicia sesión de la misma forma para recuperarlos, o con otra cuenta.';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get deleteAccountTitle => '¿Eliminar tu cuenta?';

  @override
  String get deleteAccountBody =>
      'Tu perfil, los chats que creaste y todos los mensajes, fotos y notas de voz que enviaste se eliminarán para todos. No se puede deshacer.';

  @override
  String get couldNotDeleteAccount =>
      'No se pudo eliminar la cuenta. Revisa la conexión e inténtalo de nuevo.';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get report => 'Denunciar';

  @override
  String get reportTitle => '¿Qué pasa?';

  @override
  String get reportNote =>
      'Solo nosotros vemos tu denuncia: no se le avisa a la persona. Revisamos las denuncias en 24 horas.';

  @override
  String get reasonSpam => 'Spam o estafa';

  @override
  String get reasonHarassment => 'Acoso o bullying';

  @override
  String get reasonHate => 'Discurso de odio';

  @override
  String get reasonSexual => 'Contenido sexual';

  @override
  String get reasonViolence => 'Violencia o amenazas';

  @override
  String get reasonSelfHarm => 'Autolesiones';

  @override
  String get reasonIllegal => 'Algo ilegal';

  @override
  String get reasonOther => 'Otra cosa';

  @override
  String alsoBlock(String name) {
    return 'Bloquear también a $name';
  }

  @override
  String get reportSent => 'Gracias. Lo revisaremos en 24 horas.';

  @override
  String get couldNotReport =>
      'No se pudo enviar la denuncia. Inténtalo de nuevo.';

  @override
  String get block => 'Bloquear';

  @override
  String get unblock => 'Desbloquear';

  @override
  String blockTitle(String name) {
    return '¿Bloquear a $name?';
  }

  @override
  String get blockBody =>
      'No verás sus mensajes ni recibirás sus llamadas. No se le avisará.';

  @override
  String blockedToast(String name) {
    return '$name está bloqueado';
  }

  @override
  String unblockedToast(String name) {
    return '$name está desbloqueado';
  }

  @override
  String get couldNotBlock => 'No se pudo bloquear. Inténtalo de nuevo.';

  @override
  String get couldNotUnblock => 'No se pudo desbloquear. Inténtalo de nuevo.';

  @override
  String get blockedPeople => 'Personas bloqueadas';

  @override
  String get noBlockedPeople => 'No has bloqueado a nadie';

  @override
  String get termsOfUse => 'Términos de uso';

  @override
  String get termsLink => 'Términos de uso';

  @override
  String get privacyLink => 'Política de privacidad';

  @override
  String agreeToTerms(String terms, String privacy) {
    return 'Al continuar, aceptas los $terms y la $privacy.';
  }

  @override
  String get nameSaved => 'Nombre guardado';

  @override
  String get noNameYet => 'Aún sin nombre';

  @override
  String get yourCode => 'Tu código';

  @override
  String get yourName => 'Tu nombre';

  @override
  String get enterYourName => 'Escribe tu nombre';

  @override
  String get appearance => 'Apariencia';

  @override
  String get language => 'Idioma';

  @override
  String get ringtone => 'Tono de llamada';

  @override
  String get ringtoneSystem => 'Tono del teléfono';

  @override
  String get ringtoneFromPhone => 'Tonos del teléfono';

  @override
  String get ringtoneFromFile => 'Archivo propio';

  @override
  String get ringtoneHint =>
      'Las llamadas de SKap sonarán con la melodía elegida aquí; las demás llamadas del teléfono, con la suya.';

  @override
  String get ringtoneIosHint =>
      'En el iPhone, las llamadas de SKap suenan con el tono elegido en Ajustes → Sonidos y vibraciones.';

  @override
  String get messageSound => 'Sonido de mensajes';

  @override
  String get messageSoundSystem => 'Sonido de notificación del teléfono';

  @override
  String get messageSoundFromPhone => 'Sonidos del teléfono';

  @override
  String get messageSoundHint =>
      'Los mensajes nuevos de SKap sonarán así; las demás apps mantienen sus sonidos.';

  @override
  String get messageSoundIosHint =>
      'Los mensajes nuevos de SKap sonarán así; las demás apps mantienen sus sonidos. El archivo se recorta a 30 segundos.';

  @override
  String get soundSent => 'Sonido al enviar';

  @override
  String get soundReceived => 'Sonido de mensajes nuevos';

  @override
  String get soundTyping => 'Sonido al escribir alguien';

  @override
  String get create => 'Crear';

  @override
  String get enterChatName => 'Escribe el nombre del chat';

  @override
  String get moveAndPinch => 'Mueve y pellizca para ajustar al círculo';

  @override
  String get deleteChatTitle => '¿Eliminar el chat?';

  @override
  String get leaveChatTitle => '¿Salir del chat?';

  @override
  String deleteChatBody(String title) {
    return '\"$title\" y todos sus mensajes se eliminarán para todos. No se puede deshacer.';
  }

  @override
  String leaveChatBody(String title) {
    return 'Saldrás de \"$title\". Puedes volver a unirte con su código.';
  }

  @override
  String get leave => 'Salir';

  @override
  String get incomingCalls => 'Llamadas entrantes';

  @override
  String get missedCalls => 'Llamadas perdidas';

  @override
  String get callInProgress => 'Llamada en curso';

  @override
  String get hangUp => 'Colgar';

  @override
  String get slotAccent => 'Acento';

  @override
  String get slotAccentHint => 'Botones, resaltados, estado en línea';

  @override
  String get slotBackground => 'Fondo';

  @override
  String get slotBackgroundHint => 'Detrás de chats y mensajes';

  @override
  String get slotCards => 'Tarjetas';

  @override
  String get slotCardsHint => 'Burbujas, campos y paneles';

  @override
  String get slotMyMessages => 'Mis mensajes';

  @override
  String get slotMyMessagesHint => 'Burbujas de tus propios mensajes';

  @override
  String get slotTheirMessages => 'Mensajes de los demás';

  @override
  String get slotTheirMessagesHint => 'Burbujas de los mensajes de los demás';

  @override
  String get slotChatBackground => 'Color de fondo';

  @override
  String get slotChatBackgroundHint => 'Detrás de los mensajes en este chat';

  @override
  String get colorPaletteTitle => 'Cualquier color';

  @override
  String get languageSystem => 'Como en el teléfono';

  @override
  String get edited => 'editado';

  @override
  String get owner => 'propietario';

  @override
  String get noMessagesHint => 'Escribe el primer mensaje';

  @override
  String get noPhotosHint => 'Aquí aparecerán las fotos de este chat';

  @override
  String get noVoiceHint => 'Aquí aparecerán los mensajes de voz de este chat';

  @override
  String get noBlockedPeopleHint => 'Aquí aparecerán las personas que bloquees';

  @override
  String get tryAgain => 'Reintentar';

  @override
  String get watchingYouTube => 'Viendo YouTube';

  @override
  String get scanQr => 'Escanear QR';

  @override
  String get scanQrHint => 'Apunta la cámara a un código QR de SKap';

  @override
  String get notSinaiQr => 'Ese no es un código de SKap';

  @override
  String get ownQrCode => 'Ese es tu propio código';

  @override
  String get noCameraForQr =>
      'Sin acceso a la cámara. Permítelo en los ajustes del teléfono.';

  @override
  String get qrCode => 'Código QR';

  @override
  String get todoList => 'Lista de tareas';

  @override
  String get todoHint => 'Nueva tarea';

  @override
  String get todoTitle => 'Título (opcional)';

  @override
  String get todoEmpty => 'Aún no hay nada';

  @override
  String get todoFailed => 'No se pudo actualizar la lista';

  @override
  String get pin => 'Fijar';

  @override
  String get unpin => 'Desfijar';

  @override
  String get pinFailed => 'No se pudo cambiar el mensaje fijado';

  @override
  String get pinned => 'Fijados';

  @override
  String get pinnedEmpty => 'Aún no hay mensajes fijados';

  @override
  String get poll => 'Encuesta';

  @override
  String get pollQuestion => 'Pregunta';

  @override
  String pollOption(int n) {
    return 'Opción $n';
  }

  @override
  String get pollStart => 'Empezar';

  @override
  String get pollNew => 'Nueva encuesta';

  @override
  String get pollEnd => 'Terminar';

  @override
  String pollVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count votos',
      one: '1 voto',
      zero: 'Aún no hay votos',
    );
    return '$_temp0';
  }

  @override
  String get pollFailed => 'No se pudo actualizar la encuesta';

  @override
  String get pollNeedsMore => 'Escribe una pregunta y al menos dos opciones';

  @override
  String get alarmMenu => 'Temporizador y alarma';

  @override
  String get timer => 'Temporizador';

  @override
  String get alarm => 'Alarma';

  @override
  String get alarmLabelHint => 'Etiqueta (opcional)';

  @override
  String get alarmStart => 'Iniciar';

  @override
  String get alarmCancel => 'Cancelar';

  @override
  String get alarmClear => 'Quitar';

  @override
  String get alarmPickTime => 'Elegir hora';

  @override
  String alarmIn(String time) {
    return 'en $time';
  }

  @override
  String alarmRang(String time) {
    return 'Sonó a las $time';
  }

  @override
  String get alarmTimeUp => '¡Se acabó el tiempo!';

  @override
  String get alarmStop => 'Apagar';

  @override
  String get alarmOpenChat => 'Abrir chat';

  @override
  String get alarmFailed => 'No se pudo poner la alarma';

  @override
  String get folderMain => 'Principal';

  @override
  String get newFolder => 'Nueva carpeta';

  @override
  String get folderName => 'Nombre de la carpeta';

  @override
  String get folderChats => 'Chats en la carpeta';

  @override
  String get moveToFolder => 'Mover a carpeta';

  @override
  String get deleteFolder => '¿Eliminar la carpeta?';

  @override
  String get deleteFolderMessage => 'Sus chats vuelven a la lista principal.';

  @override
  String get folderFailed => 'No se pudo guardar la carpeta';

  @override
  String get folderEmpty => 'Aún no hay nada aquí';

  @override
  String get folderEmptyHint =>
      'Mantén pulsado un chat en la lista principal y elige esta carpeta';

  @override
  String get allInFolders => 'Todos los chats están en carpetas';

  @override
  String get attachPdf => 'Archivo PDF';

  @override
  String get fileTooBig => 'El archivo supera los 5 MB';

  @override
  String get sendingFile => 'Enviando el archivo…';

  @override
  String get couldNotSendFile => 'No se pudo enviar el archivo';

  @override
  String get couldNotOpenFile => 'No se pudo abrir el archivo';

  @override
  String get fileMessage => 'Archivo';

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
  String get cameraUnavailable => 'Cámara no disponible';

  @override
  String get reactionStyle => 'Reacciones';

  @override
  String get reactionStyleHint =>
      'Cómo se ven las reacciones en este chat. Solo para ti.';

  @override
  String get reactionsBackdrop => 'De fondo';

  @override
  String get reactionsChips => 'Debajo del mensaje';

  @override
  String get battleship => 'Hundir la flota';

  @override
  String get seaPlaceShips => 'Coloca tus barcos';

  @override
  String get seaShuffle => 'Mezclar';

  @override
  String get seaReady => 'Listo';

  @override
  String get seaOpponentPlacing => 'El rival coloca sus barcos';

  @override
  String get seaMyField => 'Mi campo';

  @override
  String get seaTheirField => 'Rival';

  @override
  String get blotTitle => 'Bazar Blot';

  @override
  String get blotUs => 'Nosotros';

  @override
  String get blotThem => 'Ellos';

  @override
  String blotGoal(int points) {
    return 'a $points';
  }

  @override
  String get blotContra => 'Contra';

  @override
  String get blotPass => 'Paso';

  @override
  String get blotBid => 'Cantar';

  @override
  String get blotYourBid => 'Tu apuesta';

  @override
  String get blotCurrentBid => 'Apuesta actual';

  @override
  String get blotNoBidYet => 'Aún no hay apuestas';

  @override
  String get blotCapot => 'Capote';

  @override
  String get blotNoTrump => 'ST';

  @override
  String get blotYourTurn => 'Tu turno';

  @override
  String blotFollowSuit(String suit) {
    return 'sigue $suit';
  }

  @override
  String blotTrickTo(String name) {
    return '$name se lleva la baza';
  }

  @override
  String get blotLastTrick => 'Última baza';

  @override
  String get blotTricks => 'Bazas';

  @override
  String get blotTableColors => 'Color de la mesa';

  @override
  String get blotPaletteTiffany => 'Tiffany';

  @override
  String get blotPaletteFelt => 'Tapete';

  @override
  String get blotPaletteNight => 'Noche';

  @override
  String get blotNewDeal => 'Nueva mano';

  @override
  String blotBidding(int n) {
    return 'Subasta · mano $n';
  }

  @override
  String get blotYourCall => 'Te toca';

  @override
  String get blotPartner => 'compañero';

  @override
  String get blotPhraseNice => '¡Bien!';

  @override
  String get blotPhraseGo => '¡Vamos!';

  @override
  String get blotPhraseOops => 'Ay…';

  @override
  String get blotPhraseThink => '¡Piensa!';

  @override
  String get blotBidLess => 'Menos';

  @override
  String get blotBidMore => 'Más';

  @override
  String get blotSpades => 'Picas';

  @override
  String get blotHearts => 'Corazones';

  @override
  String get blotDiamonds => 'Diamantes';

  @override
  String get blotClubs => 'Tréboles';

  @override
  String get blotSettings => 'Ajustes del juego';

  @override
  String get blotRecontra => 'Recontra';

  @override
  String get blotCapotShort => 'CP';

  @override
  String get blotCards => 'Cartas';

  @override
  String get blotDeckEnglish => 'Inglesas';

  @override
  String get blotDeckFrench => 'Francesas';

  @override
  String get blotDeckSimple => 'Sencillas';

  @override
  String get blotTerz => 'Terna';

  @override
  String get blotFour => 'Póker';

  @override
  String get blotBlot => 'Belote';

  @override
  String get blotDealMade => 'Contrato cumplido';

  @override
  String get blotDealFailed => 'Contrato perdido';

  @override
  String get blotScoreBid => 'Contrato';

  @override
  String get blotScorePoints => 'Puntos';

  @override
  String get blotScoreTotal => 'Total';

  @override
  String get blotGameOver => 'Fin de la partida';

  @override
  String get blotNewGame => 'Nueva partida';

  @override
  String get blotAllPassed => 'Todos pasan';

  @override
  String get blotAnnounce => 'Cantar:';

  @override
  String get blotPickSeat => 'Toca un asiento libre';

  @override
  String get blotInProgress => 'Partida de blot en curso';

  @override
  String get blotOpenTable => 'Abrir la mesa';

  @override
  String get blotReady => 'Listo';

  @override
  String get blotJoin => 'Juego';

  @override
  String get blotRandomHint => 'Los asientos se sortearán';

  @override
  String blotReadyCount(int n) {
    return 'Listos: $n de 4';
  }

  @override
  String get blotSeatsPick => 'Elegir asientos';

  @override
  String get blotSeatsRandom => 'Asientos al azar';

  @override
  String get blotDeclare => 'Declarar';

  @override
  String get blotNoDeclare => 'No declarar';

  @override
  String get blotEnded => 'Partida terminada';

  @override
  String blotYouHave(String combos) {
    return 'Tienes: $combos';
  }

  @override
  String get removedFromChat => 'El propietario te eliminó de este chat';

  @override
  String removedCaps(int count) {
    return 'ELIMINADOS · $count';
  }

  @override
  String get letBack => 'Readmitir';

  @override
  String letBackDone(String name) {
    return '$name puede volver a unirse con el código';
  }

  @override
  String get couldNotLetBack => 'No se pudo readmitir';

  @override
  String get accountBanned =>
      'Esta cuenta fue bloqueada por incumplir las normas';

  @override
  String get tryAgainInMinute => 'Inténtalo de nuevo en un minuto';

  @override
  String get notifications => 'Notificaciones';

  @override
  String get unmute => 'Activar sonido';

  @override
  String get muteFor1Hour => 'Durante 1 hora';

  @override
  String get muteFor8Hours => 'Durante 8 horas';

  @override
  String get muteFor1Week => 'Durante 1 semana';

  @override
  String get muteForever => 'Siempre';

  @override
  String get notificationsOn => 'Activadas';

  @override
  String mutedUntil(String time) {
    return 'Desactivadas hasta $time';
  }

  @override
  String get mutedForever => 'Desactivadas';

  @override
  String get mutedChat => 'Silenciado';

  @override
  String get couldNotMute => 'No se pudieron cambiar las notificaciones';

  @override
  String get pinnedChat => 'Fijado';

  @override
  String get tooManyPinned => 'Puedes fijar hasta 5 chats';

  @override
  String get couldNotPinChat => 'No se pudo fijar el chat';

  @override
  String get attachFile => 'Archivo';

  @override
  String get shareTo => 'Enviar a…';

  @override
  String sentTo(String title) {
    return 'Enviado a $title';
  }

  @override
  String get couldNotShare => 'No se pudo enviar';

  @override
  String get select => 'Seleccionar';

  @override
  String selectedCount(int count) {
    return 'Seleccionados: $count';
  }

  @override
  String get deleteForMe => 'Eliminar para mí';

  @override
  String get deleteForEveryone => 'Eliminar para todos';

  @override
  String deleteMessagesTitle(int count) {
    return '¿Eliminar mensajes: $count?';
  }

  @override
  String get deleteForMeBody => 'Desaparecerá solo para ti.';

  @override
  String get markAsRead => 'Marcar como leído';

  @override
  String get admin => 'admin';

  @override
  String get makeAdmin => 'Hacer admin';

  @override
  String get removeAdmin => 'Quitar derechos de admin';

  @override
  String get removeFromChat => 'Quitar del chat';

  @override
  String get couldNotChangeAdmin => 'No se pudieron cambiar los admins';

  @override
  String get groupDescription => 'Descripción';

  @override
  String get addDescription => 'Añadir una descripción';

  @override
  String get couldNotSaveDescription => 'No se pudo guardar la descripción';

  @override
  String get muteChat => 'Silenciar';

  @override
  String get aboutYou => 'Sobre ti';

  @override
  String get aboutHint => 'Unas palabras sobre ti';

  @override
  String get aboutSaved => 'Guardado';

  @override
  String get couldNotSaveAbout => 'No se pudo guardar';

  @override
  String get chatSettings => 'Ajustes del chat';

  @override
  String get gameInProgress => 'Aquí ya están jugando otros dos';

  @override
  String get callAction => 'Llamar';

  @override
  String get videoAction => 'Vídeo';

  @override
  String get sharedMedia => 'Fotos, audios y archivos';

  @override
  String groupsTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Estáis juntos en $count grupos',
      one: 'Estáis juntos en 1 grupo',
    );
    return '$_temp0';
  }

  @override
  String get liveTyping => 'Escritura en vivo';

  @override
  String get liveTypingHint =>
      'En los chats privados ves lo que escribe la otra persona y ella ve tu texto, si también lo activó. Desactivado: nadie ve el texto del otro, solo «escribiendo…».';

  @override
  String get liveTypingNotice =>
      'La escritura en vivo está activada: en los chats privados la otra persona ve tu texto mientras escribes, si también la tiene activada. Puedes desactivarla en el perfil.';

  @override
  String get shareMyCode => 'Compartir mi código';

  @override
  String get tipPullNotch => 'Desliza hacia abajo: juegos, YouTube y más';

  @override
  String get tipSwipeReply =>
      'Desliza un mensaje a la derecha para responderlo';

  @override
  String get tipDoubleTapLike =>
      'Toca dos veces un mensaje para darle me gusta';

  @override
  String get tipHoldMenu =>
      'Mantén pulsado un mensaje para copiarlo, reenviarlo, fijarlo o eliminarlo';

  @override
  String tipOf(int index, int count) {
    return 'Consejo $index de $count';
  }

  @override
  String get gotIt => 'Entendido';

  @override
  String get profileSectionYou => 'Tú';

  @override
  String get privacy => 'Privacidad';

  @override
  String get chatIsCodeTitle => 'Un chat es un código de 6 caracteres';

  @override
  String get chatIsCodeBody =>
      '¿Un amigo te dio un código? Escríbelo para entrar. Da tu código a otros para que puedan escribirte.';

  @override
  String get enterChatCode => 'Entrar con un código';

  @override
  String get joinGroupHint => 'Los miembros verán tu nombre y tu foto';

  @override
  String get codeFieldLabel => 'Código de chat o de perfil';

  @override
  String get codeFieldHint => 'Código';

  @override
  String get codeKindsHint =>
      '6 caracteres: un grupo, 8: el perfil de una persona';

  @override
  String get alreadyMember => 'Ya estás en este chat';

  @override
  String get groupLabel => 'Grupo';

  @override
  String get whoCanJoin => 'Quién puede unirse';

  @override
  String get privateGroup => 'Grupo privado';

  @override
  String get privateGroupHint =>
      'Solo pueden unirse y leer los mensajes las personas que aceptes tú o un admin';

  @override
  String get openGroupHint =>
      'Cualquiera con el código puede leer los mensajes y unirse';

  @override
  String get privateGroupGuestHint =>
      'Este grupo es privado. Pide unirte para ver sus mensajes';

  @override
  String get askToJoinHint => 'El propietario o un admin verá tu solicitud';

  @override
  String get joinRequestSentHint =>
      'Solicitud enviada. Recibirás un aviso cuando te acepten';

  @override
  String get joinRequestDeclinedHint =>
      'Tu solicitud fue rechazada. Puedes volver a pedirlo en un día';

  @override
  String get cancelJoinRequest => 'Solicitud enviada · Cancelar';

  @override
  String get requestToJoin => 'Pedir unirse';

  @override
  String get joinRequests => 'Solicitudes para unirse';

  @override
  String get noJoinRequests => 'No hay solicitudes';

  @override
  String joinRequestsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esperando',
      one: '$count esperando',
    );
    return '$_temp0';
  }

  @override
  String joinRequestAccepted(String name) {
    return '$name ya está en el grupo';
  }

  @override
  String get pinChat => 'Fijar arriba';

  @override
  String get unpinChat => 'Desfijar';

  @override
  String get hideChat => 'Ocultar chat';

  @override
  String get unhideChat => 'Mostrar en la lista';

  @override
  String get hideChatTitle => 'Ocultar chat';

  @override
  String get hideChatExplain =>
      'Piensa una contraseña o una palabra secreta. El chat desaparece de tu lista, de las carpetas y de las notificaciones; para encontrarlo, escribe la palabra en la búsqueda de chats. Los demás no lo sabrán.';

  @override
  String get secretWordHint => 'Palabra secreta';

  @override
  String get chatHidden =>
      'Chat oculto. Escribe tu palabra en la búsqueda para encontrarlo';

  @override
  String get chatUnhidden => 'El chat vuelve a estar en tu lista';

  @override
  String get couldNotHideChat => 'No se pudo cambiar el chat';

  @override
  String get hiddenChat => 'Oculto';

  @override
  String get hiddenChatHint =>
      'Solo se ve al escribir su palabra secreta en la búsqueda de chats';

  @override
  String get searchYoutube => 'Buscar en YouTube';

  @override
  String get searchYoutubeHint =>
      'Escribe qué buscar y pulsa Buscar en el teclado';

  @override
  String get continueOnYoutube => 'Seguimos en YouTube';

  @override
  String get openYoutube => 'Abrir YouTube';

  @override
  String get videoOnlyOnYoutube => 'Este vídeo solo se puede ver en YouTube';

  @override
  String get liveNow => 'EN VIVO';

  @override
  String get youtubeSite => 'YouTube';
}
