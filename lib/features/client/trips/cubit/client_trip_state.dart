import 'package:equatable/equatable.dart';
import 'package:fayouma/features/client/trips/data/my_requests_model.dart';
import 'package:fayouma/features/driver/trips/data/trip_detail_model.dart';

abstract class ClientTripState extends Equatable {
  const ClientTripState();

  @override
  List<Object?> get props => [];
}

class ClientTripInitial extends ClientTripState {}

class ClientTripLoading extends ClientTripState {}

class ClientTripLoaded extends ClientTripState {
  final List<TripDetailModel> trips;

  const ClientTripLoaded(this.trips);

  @override
  List<Object?> get props => [trips];
}

class ClientRequestsLoaded extends ClientTripState {
  final List<BookingModel> requests;

  const ClientRequestsLoaded(this.requests);

  @override
  List<Object?> get props => [requests];
}

class ClientBookingDetailsLoaded extends ClientTripState {
  final BookingModel booking;

  const ClientBookingDetailsLoaded(this.booking);

  @override
  List<Object?> get props => [booking];
}

class ClientTripRatingLoading extends ClientTripState {
  final BookingModel? booking;
  final List<TripDetailModel>? trips;
  const ClientTripRatingLoading({this.booking, this.trips});

  @override
  List<Object?> get props => [booking, trips];
}

class ClientTripRatingSuccess extends ClientTripState {
  final String message;
  final BookingModel? booking;
  final List<TripDetailModel>? trips;
  const ClientTripRatingSuccess(this.message, {this.booking, this.trips});

  @override
  List<Object?> get props => [message, booking, trips];
}

class ClientTripRatingError extends ClientTripState {
  final String message;
  final BookingModel? booking;
  final List<TripDetailModel>? trips;
  const ClientTripRatingError(this.message, {this.booking, this.trips});

  @override
  List<Object?> get props => [message, booking, trips];
}

abstract class ClientRequestActionState extends ClientRequestsLoaded {
  const ClientRequestActionState(super.requests);
}

class ClientTripError extends ClientTripState {
  final String message;

  const ClientTripError(this.message);

  @override
  List<Object?> get props => [message];
}

class ClientCancelBookingLoading extends ClientRequestActionState {
  final int? bookingId;
  const ClientCancelBookingLoading(super.requests, {this.bookingId});

  @override
  List<Object?> get props => [requests, bookingId];
}

class ClientCancelBookingSuccess extends ClientRequestActionState {
  final String message;
  const ClientCancelBookingSuccess(super.requests, this.message);

  @override
  List<Object?> get props => [requests, message];
}

class ClientCancelBookingError extends ClientRequestActionState {
  final String message;
  const ClientCancelBookingError(super.requests, this.message);

  @override
  List<Object?> get props => [requests, message];
}

abstract class ClientTripActionState extends ClientTripLoaded {
  const ClientTripActionState(super.trips);
}

class ClientTripBookingLoading extends ClientTripActionState {
  const ClientTripBookingLoading(super.trips);
}

class ClientTripBookingSuccess extends ClientTripActionState {
  final String message;

  const ClientTripBookingSuccess(super.trips, this.message);

  @override
  List<Object?> get props => [trips, message];
}

class ClientTripBookingError extends ClientTripActionState {
  final String message;

  const ClientTripBookingError(super.trips, this.message);

  @override
  List<Object?> get props => [trips, message];
}
