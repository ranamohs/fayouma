import 'app/display.dart';
import 'app/bloc/app_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'core/caching/caching.dart';
import 'core/resources/theme.dart';
import 'features/welcome.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Caching.init();
  final requested =
      Uri.base.queryParameters['lang'] ??
      Caching.instance!.preferences.getString(CachingKey.LANGUAGE) ??
      WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  final language = requested == 'ar' ? 'ar' : 'en';
  Caching.instance!.writeData(CachingKey.LANGUAGE, language);
  runApp(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) => BlocProvider(
        create: (_) => AppBloc(),
        child: BlocBuilder<AppBloc, AppState>(
          builder: (_, state) => MaterialApp(
            debugShowCheckedModeBanner: false,
            builder: displayBuilder,
            title: 'Fayouma',
            locale: state.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: MaterialTheme.light(),
            home: const Welcome(),
          ),
        ),
      ),
    ),
  );
}
