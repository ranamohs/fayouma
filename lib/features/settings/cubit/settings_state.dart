part of 'settings_cubit.dart';

abstract class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object?> get props => [];
}

class SettingsInitial extends SettingsState {}

class DefaultPageLoading extends SettingsState {}

class DefaultPageSuccess extends SettingsState {
  final DefaultPageData data;

  const DefaultPageSuccess(this.data);

  @override
  List<Object?> get props => [data];
}

class DefaultPageError extends SettingsState {
  final String message;

  const DefaultPageError(this.message);

  @override
  List<Object?> get props => [message];
}

class ProfileUpdateLoading extends SettingsState {}

class ProfileUpdateSuccess extends SettingsState {
  final String message;

  const ProfileUpdateSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class ProfileUpdateError extends SettingsState {
  final String message;

  const ProfileUpdateError(this.message);

  @override
  List<Object?> get props => [message];
}
