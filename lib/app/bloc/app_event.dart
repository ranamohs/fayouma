part of 'app_bloc.dart';

sealed class AppEvent extends Equatable {
  const AppEvent();
}

class ConnectionChanged extends AppEvent {
  final bool isConnected;

  const ConnectionChanged(this.isConnected);

  @override
  List<Object> get props => [isConnected];
}

class ThemeChanged extends AppEvent {
  final bool isDarkMode;

  const ThemeChanged(this.isDarkMode);

  @override
  List<Object> get props => [isDarkMode];
}

class LocalizationChanged extends AppEvent {
  final Locale locale;

  const LocalizationChanged(this.locale);

  @override
  List<Object> get props => [locale];
}

class UserRoleChanged extends AppEvent {
  final String userRole;

  const UserRoleChanged(this.userRole);

  @override
  List<Object> get props => [userRole];
}
