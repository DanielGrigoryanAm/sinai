import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sinai/features/chat/chat_sounds.dart';
import 'package:sinai/features/chats/plus_place.dart';
import 'package:sinai/features/call/ringtones.dart';
import 'package:sinai/features/chat/widgets/alarm_ringer.dart';
import 'package:sinai/api/api_client.dart';
import 'package:sinai/api/auth_api.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/api/live_socket.dart';
import 'package:sinai/api/outbox.dart';
import 'package:sinai/features/call/call_screen.dart';
import 'package:sinai/features/call/call_service.dart';
import 'package:sinai/features/call/system_call.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:sinai/common/onboarding_prefs.dart';
import 'package:sinai/features/chat/draft_store.dart';
import 'package:sinai/features/update/app_update.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/notifications/notification_service.dart';
import 'package:sinai/features/share/share_intake.dart';
import 'package:sinai/notifications/message_notifications.dart';
import 'package:sinai/router/app_router.dart';
import 'package:sinai/features/invite/invite_links.dart';
import 'package:sinai/theme/color_theme.dart';
import 'package:sinai/theme/text_theme.dart';
import 'package:sinai/theme/theme_store.dart';
import 'package:sinai/theme/glass_store.dart';
import 'package:sinai/theme/chat_colors_store.dart';
import 'package:sinai/theme/chat_wallpaper.dart';
import 'package:sinai/theme/reaction_style_store.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'firebase_options.dart';
import 'package:sinai/features/blot/blot_palette.dart';

late final AppRouter appRouter;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Portrait only; the watch-together player turns to landscape itself.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Crash reports go to Crashlytics from release builds only: errors in
  // Flutter's build/layout/paint and uncaught ones from async code.
  await FirebaseCrashlytics.instance
      .setCrashlyticsCollectionEnabled(!kDebugMode);
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  // Calls ring by silent pushes while the app is closed or in the
  // background (`system_call.dart`).
  FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
  unawaited(FlutterCallkitIncoming.onBackgroundMessage(callkitBackgroundHandler)
      .catchError((Object e) => debugPrint('Call handler: $e')));

  // Doesn't hold up the start; the banner or block appears when it knows.
  unawaited(AppUpdate.instance.start());

  // Sessions signed out here while offline are ended on the backend now.
  unawaited(ApiClient.instance.sendPendingLogouts());

  // There are no anonymous accounts: everyone signs in with Google on
  // onboarding. One left from older versions is signed out here.
  if (FirebaseAuth.instance.currentUser?.isAnonymous ?? false) {
    if (await ApiClient.instance.restore()) {
      // Its chats must stop pushing to this phone.
      await NotificationService.instance.removeTokenFromCurrentUser();
      await AuthApi.instance.signOut();
    }
    await FirebaseAuth.instance.signOut();
  }
  // A debug build against a local backend signs in as its test user
  // first, even when a Google account is still signed in here.
  final hasAccount =
      await _devSignIn() || FirebaseAuth.instance.currentUser != null;

  // The backend may end the session (e.g. a refresh token used twice, as
  // when two copies of the app renewed it): start a new one from the
  // Firebase account, which is still signed in, instead of leaving the app
  // with every request refused.
  ApiClient.instance.recover = () async {
    if (FirebaseAuth.instance.currentUser == null) {
      throw StateError('Not signed in to Firebase');
    }
    await AuthApi.instance.signInWithFirebase();
    debugPrint('Backend session ended; started a new one');
  };

  // The backend session comes from the Firebase account.
  // Offline at start: keep trying in the background; the socket connects
  // as soon as there is a session.
  if (hasAccount && !await _signIn()) {
    unawaited(() async {
      while (!await _signIn()) {
        await Future<void>.delayed(const Duration(seconds: 5));
      }
    }());
  }
  // Being online is having the live socket open.
  LiveSocket.instance
    ..start()
    ..followAppLifecycle();
  CallService.instance.start();
  AlarmRinger.instance.start();

  await DraftStore.instance.load();
  // What the user did offline last time goes out as soon as it can.
  if (hasAccount) await Outbox.instance.load();
  await LocaleStore.instance.load();
  await ThemeStore.instance.load();
  await GlassStore.instance.load();
  await Ringtones.instance.load();
  await Ringtones.messages.load();
  await ChatSounds.instance.load();
  await PlusPlace.instance.load();
  await ChatColorsStore.instance.load();
  await ChatWallpaperStore.instance.load();
  await ReactionStyleStore.instance.load();

  final signedIn = hasAccount && await OnboardingPrefs.isSignedIn();
  // `--dart-define=SHOW_ONBOARDING=true` (debug only): the onboarding even
  // when signed in, to look at it without signing out.
  const forceOnboarding = kDebugMode && bool.fromEnvironment('SHOW_ONBOARDING');
  appRouter = AppRouter(showOnboarding: !signedIn || forceOnboarding);
  toastOverlay = () => appRouter.navigatorKey.currentState?.overlay;
  // sinaisar.app/u/… and /c/… links open the chat.
  InviteLinks.instance.start(appRouter);
  ShareIntake.instance.start(appRouter);

  MessageNotifications.onOpenChat = (chatCode, chatName) async {
    // A tap may have started the app: wait for the navigator.
    for (var i = 0; i < 40; i++) {
      if (appRouter.navigatorKey.currentContext != null) break;
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
    appRouter.push(ChatRoute(chatCode: chatCode, chatName: chatName));
  };
  unawaited(MessageNotifications.start());
  NotificationService.instance.onOpenChat = (chatCode, chatName) {
    appRouter.push(ChatRoute(chatCode: chatCode, chatName: chatName));
  };

  registerBlotLicenses();
  // An iPhone starts the app for a call with no screen; everything above
  // is what the call needs, and the widgets wait for a screen to fill.
  if (defaultTargetPlatform == TargetPlatform.iOS) await _screenReady();
  runApp(const MyApp());
}

Future<void> _screenReady() async {
  bool empty() =>
      PlatformDispatcher.instance.implicitView?.physicalSize.isEmpty ?? true;
  if (!empty()) return;
  while (empty()) {
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
  // Said at the start, when there was no screen to hear it.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        ThemeStore.instance,
        GlassStore.instance,
        LocaleStore.instance,
      ]),
      builder: (context, _) => MaterialApp.router(
        // No ribbon in debug builds: store screenshots are taken from one.
        debugShowCheckedModeBanner: false,
        locale: LocaleStore.instance.locale,
        supportedLocales: [for (final l in appLanguages) Locale(l.code)],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        // The app only has a light design so far; a system dark theme would
        // lack the typography extension every screen relies on.
        themeMode: ThemeMode.light,
        routerConfig: appRouter.config(),
        builder: (context, child) => UpdateGate(
          child: AlarmLayer(
            child: CallLayer(child: child ?? const SizedBox.shrink()),
          ),
        ),
        theme: ThemeData(
          textTheme: GoogleFonts.interTextTheme(),
          extensions: <ThemeExtension<dynamic>>[
            AppTypography.defaultTypography(),
            AppColors(ThemeStore.instance.value),
          ],
        ),
      ),
    );
  }
}

/// Debug builds against a local backend only: signs in as the test user
/// that `sinai-go/cmd/callbot` hands out, instead of Google, so calls can
/// be tried against the bot. Release builds never have it.
const _devAuthUrl = String.fromEnvironment('DEV_AUTH_URL');

Future<bool> _devSignIn() async {
  if (!kDebugMode || _devAuthUrl.isEmpty) return false;
  try {
    final res = await http.get(Uri.parse(_devAuthUrl));
    final token = jsonDecode(res.body) as Map<String, dynamic>;
    final body = await ApiClient.instance.postPublic('/v1/auth/firebase', {
      'idToken': token['idToken'],
      'name': token['name'],
    });
    await ApiClient.instance.startSession(body as Map<String, dynamic>);
    await OnboardingPrefs.setSignedIn();
    return true;
  } catch (e) {
    debugPrint('Dev sign-in failed: $e');
    return false;
  }
}

Future<bool> _signIn() async {
  try {
    await AuthApi.instance.ensureSignedIn();
    return true;
  } catch (e) {
    debugPrint('Backend sign-in failed: $e');
    return false;
  }
}
