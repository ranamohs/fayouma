part of 'navigation.dart';

class NavigationHelper {
  static final GlobalKey<NavigatorState> navigatorKey =
  GlobalKey<NavigatorState>();

  static final GlobalKey<ScaffoldMessengerState> scaffoldKey =
  GlobalKey<ScaffoldMessengerState>();

  static final RouteObserver<ModalRoute<void>> routeObserver =
  RouteObserver<ModalRoute<void>>();

  /// Navigate to a specific route.
  static Future<dynamic> navigateTo(
      String routeName, {
        dynamic arguments,
        Map<String, dynamic>? map,
        bool replace = false,
        bool clean = false,
      }) async {
    final currentState = navigatorKey.currentState;

    if (currentState == null) {
      throw Exception("Navigator state is not initialized.");
    }

    if (clean) {
      return currentState.pushNamedAndRemoveUntil(
        routeName,
            (route) => false,
        arguments: arguments,
      );
    }

    if (replace) {
      return currentState.pushReplacementNamed(
        routeName,
        arguments: arguments,
      );
    }

    return currentState.pushNamed(
      routeName,
      arguments: arguments,
    );
  }

  /// Go back to the previous route.
  static void goBack() {
    final currentState = navigatorKey.currentState;

    if (currentState != null && currentState.canPop()) {
      currentState.pop();
    } else {
      throw Exception(
        "Cannot go back - Navigator state is not available or there are no routes to pop.",
      );
    }
  }

  /// Generate routes based on the route settings.
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoute.LOGIN:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const LoginView(),
        );

      case AppRoute.SIGN_UP:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const SignUpView(),
        );

      case AppRoute.SELECT_ROLE:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const SelectRoleView(),
        );

      case AppRoute.CHAT:
        final data = settings.arguments as Map<String, dynamic>?;

        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChatView(
            userId: data?['id']?.toString(),
            userName: data?['userName']?.toString(),
            tripId: data?['tripId']?.toString(),
            driverId: data?['driverId']?.toString(),
            driverName: data?['driverName']?.toString(),
            passengerId: data?['passengerId']?.toString(),
            passengerName: data?['passengerName']?.toString(),
            currentUserId: data?['currentUserId']?.toString(),
            currentUserName: data?['currentUserName']?.toString(),
          ),
        );

      case AppRoute.USERS_CHAT_LIST:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const UserListView(),
        );

      case AppRoute.BOTTOM_NAV_BAR:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const BottomNavBarView(),
        );


      case AppRoute.SPLASH:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const SplashView(),
        );

      case AppRoute.FORGET_PASSWORD:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (context) => AuthCubit(
                getIt.get<IFirebaseAuth>(), getIt.get<IFirebaseStore>()),
            child: const ForgetPasswordView(),
          ),
        );

      case AppRoute.VERIFY_OTP:
        final email = settings.arguments as String;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (context) => AuthCubit(
                getIt.get<IFirebaseAuth>(), getIt.get<IFirebaseStore>()),
            child: VerifyOtpView(email: email),
          ),
        );

      case AppRoute.RESET_PASSWORD:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (context) => AuthCubit(
                getIt.get<IFirebaseAuth>(), getIt.get<IFirebaseStore>()),
            child: ResetPasswordView(
              email: args['email'],
              code: args['code'],
            ),
          ),
        );

      case AppRoute.ON_BOARDING:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const OnBoardingView(),
        );

      case AppRoute.PASSENGER_REQUESTS:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const PassengerRequestsView(),
        );

      case AppRoute.ALL_TRIPS:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (context) => TripCubit(),
            child: const AllTripsView(),
          ),
        );

      case AppRoute.TRIP_DETAILS:
        final args = settings.arguments;
        int tripId;
        int? bookingId;
        if (args is int) {
          tripId = args;
        } else if (args is Map<String, dynamic>) {
          tripId = args['tripId'];
          bookingId = args['bookingId'];
        } else {
          tripId = 0;
        }
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (context) => TripCubit(),
            child: TripDetailsView(tripId: tripId, bookingId: bookingId),
          ),
        );

      case AppRoute.CREATE_TRIP:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (context) => TripCubit(),
            child: const CreateTripView(),
          ),
        );

      case AppRoute.ACTIVE_TRIP:
        final tripId = settings.arguments as int;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (context) => TripCubit(),
            child: ActiveTripView(tripId: tripId),
          ),
        );

      case AppRoute.MY_RIDES:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (context) => TripCubit(),
            child: const CompletedTripsView(),
          ),
        );

      case AppRoute.MY_EARNINGS:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (context) => EarningsCubit(),
            child: const EarningsView(),
          ),
        );

      case AppRoute.EDIT_PROFILE:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (context) => SettingsCubit(
              languageCodeFromContext: () => Localizations.localeOf(context).languageCode,
            ),
            child: const EditProfileView(),
          ),
        );

      case AppRoute.MY_CAR:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const MyCarView(),
        );

      case AppRoute.APP_SETTINGS:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (context) => SettingsCubit(
              languageCodeFromContext: () => Localizations.localeOf(context).languageCode,
            ),
            child: const AppSettingsView(),
          ),
        );

      case AppRoute.DEFAULT_PAGE:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (context) => SettingsCubit(
              languageCodeFromContext: () => Localizations.localeOf(context).languageCode,
            ),
            child: DefaultPageView(
              pageName: args['pageName'],
              title: args['title'],
            ),
          ),
        );

      case AppRoute.ALL_TRIP_SETTINGS:
        final settingsList = settings.arguments as List<TripSettingModel>;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => AllTripSettingsView(settings: settingsList),
        );

      case AppRoute.CLIENT_TRIP_SETTINGS_DETAILS:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ClientTripSettingsDetailsView(
            settingId: args['settingId'],
            title: args['title'],
          ),
        );

      case AppRoute.CLIENT_TRIP_DETAILS:
        final args = settings.arguments;
        int tripId;
        int? bookingId;
        if (args is int) {
          tripId = args;
        } else if (args is Map<String, dynamic>) {
          tripId = args['tripId'];
          bookingId = args['bookingId'];
        } else {
          tripId = 0;
        }
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ClientTripDetailsView(tripId: tripId, bookingId: bookingId),
        );

      case AppRoute.ALL_LIVE_TRIPS:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const AllAnotherTripsView(),
        );

      case AppRoute.ALL_DISCOUNTED_TRIPS:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const AllDiscountedTripsView(),
        );

      case AppRoute.CLIENT_BOOKING_DETAILS:
        final bookingId = settings.arguments as int;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (context) => ClientTripCubit(),
            child: ClientBookingDetailsView(bookingId: bookingId),
          ),
        );

      case AppRoute.SEARCH_TRIPS:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ClientSearchView(),
        );

      case AppRoute.SEARCH_RESULTS:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (context) => ClientTripCubit(),
            child: ClientSearchResultsView(
              departureTime: args['departure_time'],
              latitude: args['latitude'],
              longitude: args['longitude'],
              address: args['address'],
              seats: args['seats'],
            ),
          ),
        );

      case AppRoute.CLIENT_ACTIVE_TRIP:
        final tripId = settings.arguments is int
            ? settings.arguments as int
            : int.tryParse(settings.arguments.toString()) ?? 0;

        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (context) => ClientTripCubit(),
            child: ClientActiveTripView(tripId: tripId),
          ),
        );

      case AppRoute.TALKER:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => MyTalker.instance.getTalkerScreen(),
        );

      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const App(),
        );
    }
  }
}