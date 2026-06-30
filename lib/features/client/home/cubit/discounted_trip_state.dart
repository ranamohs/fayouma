import 'package:equatable/equatable.dart';
import 'package:fayouma/features/driver/trips/data/trip_detail_model.dart';

abstract class DiscountedTripState extends Equatable {
  const DiscountedTripState();

  @override
  List<Object?> get props => [];
}

class DiscountedTripInitial extends DiscountedTripState {}

class DiscountedTripLoading extends DiscountedTripState {}

class DiscountedTripLoaded extends DiscountedTripState {
  final List<TripDetailModel> trips;

  const DiscountedTripLoaded(this.trips);

  @override
  List<Object?> get props => [trips];
}

class DiscountedTripError extends DiscountedTripState {
  final String message;

  const DiscountedTripError(this.message);

  @override
  List<Object?> get props => [message];
}
