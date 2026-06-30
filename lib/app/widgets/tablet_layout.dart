part of 'widgets.dart';

class TabletLayout extends StatelessWidget {
  const TabletLayout({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppBloc, AppState>(
      builder: (context, state) {
        if (state.isConnected) {
          return ScreenUtilInit(
            designSize: const Size(768, 1024),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (context, child) => MaterialApp(
              debugShowCheckedModeBanner: false,
              builder: (context, child) {
                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.noScaling,
                  ),
                  child: child!,
                );
              },
              title: Config.APP_NAME,
              navigatorKey: NavigationHelper.navigatorKey,
              // navigatorObservers: [
              //   // TalkerRouteObserver(MyTalker.instance.talker),
              // ],
              locale: state.locale,
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [
                Locale('ar'),
                Locale('en'),
              ],
              onGenerateRoute: NavigationHelper.generateRoute,
              theme: MaterialTheme.light(),
              initialRoute: AppRoute.BOTTOM_NAV_BAR,
            ),
          );
        }
        else {
          return const NoInternetConnection();
        }

      },
    );
  }
}
