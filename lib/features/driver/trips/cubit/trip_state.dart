part of 'trip_cubit.dart';


@immutable
abstract class TripState {}

class TripInitial extends TripState {}

class TripLoading extends TripState {}

class TripLoaded extends TripState {
  final TripDetailModel tripDetail;

  TripLoaded(this.tripDetail);
}

class TripError extends TripState {
  final String message;
  final TripDetailModel? tripDetail;

  TripError(this.message, {this.tripDetail});
}

class ConfirmTripLoading extends TripState {
  final TripDetailModel? tripDetail;
  final int? tripId;
  ConfirmTripLoading({this.tripDetail, this.tripId});
}

class ConfirmTripSuccess extends TripState {
  final TripDetailModel tripDetail;
  ConfirmTripSuccess(this.tripDetail);
}

class CancelTripLoading extends TripState {
  final TripDetailModel? tripDetail;
  final int? tripId;
  CancelTripLoading({this.tripDetail, this.tripId});
}

class StartTripLoading extends TripState {
  final TripDetailModel tripDetail;
  StartTripLoading(this.tripDetail);
}

class StartTripSuccess extends TripState {
  final TripDetailModel tripDetail;
  final String message;

  StartTripSuccess(this.tripDetail, this.message);
}

class CompleteTripLoading extends TripState {
  final TripDetailModel tripDetail;
  CompleteTripLoading(this.tripDetail);
}

class CompleteTripSuccess extends TripState {
  final TripDetailModel tripDetail;
  final String message;

  CompleteTripSuccess(this.tripDetail, this.message);
}

class AllTripsLoading extends TripState {}

class AllTripsLoaded extends TripState {
  final List<TripDetailModel> trips;

  AllTripsLoaded(this.trips);
}

class AllTripsError extends TripState {
  final String message;

  AllTripsError(this.message);
}

class TripSettingsLoading extends TripState {}

class TripSettingsLoaded extends TripState {
  final List<TripSettingModel> tripSettings;

  TripSettingsLoaded(this.tripSettings);
}

class TripSettingsError extends TripState {
  final String message;

  TripSettingsError(this.message);
}

class CreateTripLoading extends TripState {
  final List<TripSettingModel> tripSettings;

  CreateTripLoading(this.tripSettings);
}

class CreateTripSuccess extends TripState {
  final TripDetailModel trip;

  CreateTripSuccess(this.trip);
}

class CreateTripError extends TripState {
  final String message;
  final List<TripSettingModel> tripSettings;

  CreateTripError(this.message, this.tripSettings);
}

class RateTripLoading extends TripState {
  final TripDetailModel? tripDetail;
  RateTripLoading({this.tripDetail});
}

class RateTripSuccess extends TripState {
  final String message;
  final TripDetailModel? tripDetail;
  RateTripSuccess(this.message, {this.tripDetail});
}

class RateTripError extends TripState {
  final String message;
  final TripDetailModel? tripDetail;
  RateTripError(this.message, {this.tripDetail});
}
