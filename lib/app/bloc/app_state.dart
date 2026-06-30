part of 'app_bloc.dart';

class AppState {
  final bool isConnected;
  final bool isDarkMode;
  final Locale locale;
  final String userRole;

  AppState({
    required this.isConnected,
    required this.isDarkMode,
    required this.locale,
    required this.userRole,
  });

  AppState copyWith({
    bool? isConnected,
    bool? isDarkMode,
    Locale? locale,
    String? userRole,
  }) {
    return AppState(
      isConnected: isConnected ?? this.isConnected,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      locale: locale ?? this.locale,
      userRole: userRole ?? this.userRole,
    );
  }
}
