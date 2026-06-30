part of 'widgets.dart';

class MobileLayout extends StatelessWidget {
  const MobileLayout({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppBloc, AppState>(
      builder: (context, state) {
        if (state.isConnected) {
          return ScreenUtilInit(
            designSize: const Size(375, 812),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (context, child) => MaterialApp(
              title: Config.APP_NAME,
              debugShowCheckedModeBanner: false,
              builder: (context, child) {
                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.noScaling,
                  ),
                  child: child!,
                );
              },
              navigatorKey: NavigationHelper.navigatorKey,
              navigatorObservers: [
                NavigationHelper.routeObserver,
                // TalkerRouteObserver(MyTalker.instance.talker),
              ],
              locale: state.locale,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [
                Locale('ar'),
                Locale('en'),
              ],
              onGenerateRoute: NavigationHelper.generateRoute,
              theme: state.isDarkMode
                  ? MaterialTheme.dark()
                  : MaterialTheme.light(),
              initialRoute: AppRoute.SPLASH,
            ),
          );
        } else {
          return const NoInternetConnection();
        }
      },
    );
  }
}
