import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:facebook_app_events/facebook_app_events.dart';
import '../../../../di/locator.dart' as locator;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/pushnotification/push_notification.dart';
import '../core/utils/connectivity_check.dart';
import 'common.dart';

Future<void> commonSetup() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (AppConstants.stripPublishKey.isNotEmpty) {
    Stripe.publishableKey = AppConstants.stripPublishKey;
    Stripe.merchantIdentifier =
        'merchant.com.example'; // Replace with your Apple Pay merchant identifier (if applicable)
    Stripe.urlScheme = 'flutterstripe';
    await Stripe.instance.applySettings();
  }

  SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: AppColors.white,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.black,
  ));
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual,
      overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom]);
  ConnectivityService().initialize();
  await Permission.notification.isDenied.then((value) {
    if (value) {
      Permission.notification.request();
    }
  });

  // Initialize Facebook SDK for Meta Ads Tracking
  try {
    final facebookAppEvents = FacebookAppEvents();
    await facebookAppEvents.setAutoLogAppEventsEnabled(true);
    await facebookAppEvents.setAdvertiserTracking(enabled: true);
    debugPrint('Facebook SDK initialized successfully');

    // Track app install/activation
    await facebookAppEvents.logEvent(
      name: 'fb_mobile_activate_app',
      parameters: {
        'fb_content_type': 'app_install',
      },
    );
  } catch (e) {
    debugPrint('Facebook SDK initialization error: $e');
  }

  if (AppConstants.packageName == '' || AppConstants.signKey == '') {
    var val = await PackageInfo.fromPlatform();
    AppConstants.packageName = val.packageName;
    AppConstants.signKey = val.buildSignature;
  }

  try {
    await Firebase.initializeApp(
        options: FirebaseOptions(
            apiKey: AppConstants.firbaseApiKey,
            appId: AppConstants.firebaseAppId,
            messagingSenderId: AppConstants.firebasemessagingSenderId,
            projectId: AppConstants.firebaseProjectId));

    await locator.init();

    // Add a small delay to ensure Firebase is fully initialized
    await Future.delayed(const Duration(milliseconds: 500));

    PushNotification().initMessaging();
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
    // Continue with app initialization even if Firebase fails
    await locator.init();
  }
}

Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (message.data['push_type'].toString() == 'meta-request') {
  } else {}
}

class SimpleBlocObserver extends BlocObserver {
  const SimpleBlocObserver();

  @override
  void onCreate(BlocBase<dynamic> bloc) {
    super.onCreate(bloc);
    debugPrint('onCreate -- bloc: ${bloc.runtimeType}');
  }

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    debugPrint('onEvent -- bloc: ${bloc.runtimeType}, event: $event');
  }

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    debugPrint('onChange -- bloc: ${bloc.runtimeType}, change: $change');
  }

  @override
  void onTransition(
    Bloc<dynamic, dynamic> bloc,
    Transition<dynamic, dynamic> transition,
  ) {
    super.onTransition(bloc, transition);
    debugPrint(
        'onTransition -- bloc: ${bloc.runtimeType}, transition: $transition');
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    debugPrint('onError -- bloc: ${bloc.runtimeType}, error: $error');
    super.onError(bloc, error, stackTrace);
  }

  @override
  void onClose(BlocBase<dynamic> bloc) {
    super.onClose(bloc);
    debugPrint('onClose -- bloc: ${bloc.runtimeType}');
  }
}
