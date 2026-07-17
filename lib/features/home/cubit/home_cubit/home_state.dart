import 'package:equatable/equatable.dart';
import '../../data/home_data_model.dart';
import '../../data/passenger_request_model.dart';

abstract class HomeState extends Equatable {
  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final HomeData homeData;
  final List<PassengerRequestModel> passengerRequests;

  HomeLoaded(this.homeData, {this.passengerRequests = const []});

  @override
  List<Object?> get props => [homeData, passengerRequests];

  HomeLoaded copyWith({
    HomeData? homeData,
    List<PassengerRequestModel>? passengerRequests,
  }) {
    return HomeLoaded(
      homeData ?? this.homeData,
      passengerRequests: passengerRequests ?? this.passengerRequests,
    );
  }
}

class HomeError extends HomeState {
  final String message;

  HomeError(this.message);

  @override
  List<Object?> get props => [message];
}
