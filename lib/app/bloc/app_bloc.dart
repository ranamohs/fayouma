import 'dart:async';
import 'dart:ui';

import 'package:fayouma/core/caching/caching.dart';
import 'package:fayouma/core/resources/strings.dart';
import 'package:connectivity_plus/connectivity_plus.dart'; // Updated package
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'app_event.dart';
part 'app_state.dart';

class AppBloc extends Bloc<AppEvent, AppState> {
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;

  AppBloc()
      : super(AppState(
    isConnected: true,
    isDarkMode: false,
    locale: Locale(Caching.instance?.readString(CachingKey.LANGUAGE) == 'en' ? 'en' : 'ar'),
    userRole: AppStrings.anonymous,
  )) {
    _connectivitySubscription = Connectivity()
        .onConnectivityChanged
        .listen((List<ConnectivityResult> result) {
      bool isConnected =
          result.isNotEmpty && !result.contains(ConnectivityResult.none);
      add(ConnectionChanged(isConnected));
    });

    on<ConnectionChanged>((event, emit) {
      emit(state.copyWith(isConnected: event.isConnected));
    });

    on<ThemeChanged>((event, emit) {
      emit(state.copyWith(isDarkMode: event.isDarkMode));
    });

    on<LocalizationChanged>((event, emit) {
      Caching.instance?.writeData(CachingKey.LANGUAGE, event.locale.languageCode);
      emit(state.copyWith(locale: event.locale));
    });

    on<UserRoleChanged>((event, emit) {
      emit(state.copyWith(userRole: event.userRole));
    });
  }

  @override
  Future<void> close() {
    _connectivitySubscription.cancel();
    return super.close();
  }
}
