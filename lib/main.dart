import 'dart:async';
import 'dart:ui';

import 'package:fayouma/core/caching/caching.dart';
import 'package:fayouma/core/logger/talker.dart';
import 'package:fayouma/core/manager/notification/notification_manager.dart';
import 'package:fayouma/core/manager/onesignal/onesignal_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app/app.dart';
import 'core/logger/talker_bloc_observer.dart';
import 'core/manager/di/di_manager.dart';
import 'firebase_options.dart';

void main() async {
  runZonedGuarded(
        () async {
      await initialConfigurations();
      runApp(const App());
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(OneSignalService.instance.initialize());
      });
      MyTalker.instance.talker.info('App is started');
    },
        (error, stack) => MyTalker.instance.talker.handle(
      error,
      stack,
      'Uncaught app exception',
    ),
  );
}

Future<void> initialConfigurations() async {
  WidgetsFlutterBinding.ensureInitialized();

  MyTalker.instance.init();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await Caching.init();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  Bloc.observer = TalkerBlocObserver();

  NotificationManager.instance.initialize();

  configureDependencies();

  // We are using OneSignal + Laravel for push notifications now.
  // unawaited(FCMService.instance.initializeFCM());

  FlutterError.onError = (errorDetails) {
    FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };
}
