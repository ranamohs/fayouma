import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:fayouma/core/network/network.dart';
import 'package:fayouma/core/caching/caching.dart';
import '../data/trip_detail_model.dart';
import '../data/trip_model.dart';
import '../data/trip_setting_model.dart';

part 'trip_state.dart';

class TripCubit extends Cubit<TripState> {
  TripCubit() : super(TripInitial());

  Future<void> fetchTripDetail(int tripId) async {
    emit(TripLoading());
    try {
      final languageCode = Caching.instance?.readString(CachingKey.LANGUAGE) ?? 'en';

      final response = await NetworkHelper.instance.get(
        endPoint: EndPoints.TRIP_DETAILS(tripId.toString()),
      );

      if (response.statusCode == 200) {
        final tripDetailResponse = TripDetailResponse.fromJson(response.data, languageCode);

        if (tripDetailResponse.status && tripDetailResponse.data != null) {
          emit(TripLoaded(tripDetailResponse.data!));
        } else {
          emit(TripError(tripDetailResponse.message));
        }
      } else {
        emit(TripError('Failed to fetch trip details'));
      }
    } catch (e) {
      if (e is Failure) {
        emit(TripError(e.message));
      } else {
        emit(TripError(e.toString()));
      }
    }
  }

  Future<void> confirmTrip(int tripId) async {
    TripDetailModel? currentTrip;
    if (state is TripLoaded) {
      currentTrip = (state as TripLoaded).tripDetail;
    } else if (state is ConfirmTripLoading) {
      currentTrip = (state as ConfirmTripLoading).tripDetail;
    } else if (state is CancelTripLoading) {
      currentTrip = (state as CancelTripLoading).tripDetail;
    }

    if (currentTrip != null) {
      emit(ConfirmTripLoading(tripDetail: currentTrip, tripId: tripId));
    } else {
      emit(ConfirmTripLoading(tripId: tripId));
    }

    try {
      final response = await NetworkHelper.instance.post(
        endPoint: EndPoints.CONFIRM_TRIP(tripId.toString()),
      );
      if (response.statusCode == 200) {
        final languageCode = Caching.instance?.readString(CachingKey.LANGUAGE) ?? 'en';
        final tripDetailResponse = TripDetailResponse.fromJson(response.data, languageCode);
        if (tripDetailResponse.status && tripDetailResponse.data != null) {
          emit(ConfirmTripSuccess(tripDetailResponse.data!));
        } else {
          emit(ConfirmTripSuccess(currentTrip ?? TripDetailModel.fromJson({}))); // Fallback if data is null
        }
      } else {
        emit(TripError('Failed to confirm trip', tripDetail: currentTrip));
      }
    } catch (e) {
      if (e is Failure) {
        emit(TripError(e.message, tripDetail: currentTrip));
      } else {
        emit(TripError(e.toString(), tripDetail: currentTrip));
      }
    }
  }

  Future<void> cancelTrip(int tripId) async {
    TripDetailModel? currentTrip;
    if (state is TripLoaded) {
      currentTrip = (state as TripLoaded).tripDetail;
    } else if (state is ConfirmTripLoading) {
      currentTrip = (state as ConfirmTripLoading).tripDetail;
    } else if (state is CancelTripLoading) {
      currentTrip = (state as CancelTripLoading).tripDetail;
    }

    if (currentTrip != null) {
      emit(CancelTripLoading(tripDetail: currentTrip, tripId: tripId));
    } else {
      emit(CancelTripLoading(tripId: tripId));
    }

    try {
      final response = await NetworkHelper.instance.post(
        endPoint: EndPoints.CANCEL_TRIP(tripId.toString()),
      );
      if (response.statusCode == 200) {
        fetchTripDetail(tripId);
      } else {
        emit(TripError('Failed to cancel trip', tripDetail: currentTrip));
      }
    } catch (e) {
      if (e is Failure) {
        emit(TripError(e.message, tripDetail: currentTrip));
      } else {
        emit(TripError(e.toString(), tripDetail: currentTrip));
      }
    }
  }

  Future<void> startTrip(int tripId) async {
    TripDetailModel? currentTrip;
    if (state is TripLoaded) {
      currentTrip = (state as TripLoaded).tripDetail;
    } else if (state is StartTripLoading) {
      currentTrip = (state as StartTripLoading).tripDetail;
    } else if (state is CompleteTripLoading) {
      currentTrip = (state as CompleteTripLoading).tripDetail;
    } else if (state is StartTripSuccess) {
      currentTrip = (state as StartTripSuccess).tripDetail;
    }

    if (currentTrip != null) {
      emit(StartTripLoading(currentTrip));
    } else {
      emit(TripLoading());
    }

    try {
      final languageCode = Caching.instance?.readString(CachingKey.LANGUAGE) ?? 'en';
      final response = await NetworkHelper.instance.post(
        endPoint: EndPoints.START_TRIP(tripId.toString()),
      );
      if (response.statusCode == 200) {
        final tripDetailResponse = TripDetailResponse.fromJson(response.data, languageCode);
        if (tripDetailResponse.status && tripDetailResponse.data != null) {
          emit(StartTripSuccess(tripDetailResponse.data!, tripDetailResponse.message));
        } else {
          emit(TripError(tripDetailResponse.message));
        }
      } else {
        emit(TripError('Failed to start trip', tripDetail: currentTrip));
      }
    } catch (e) {
      if (e is Failure) {
        emit(TripError(e.message, tripDetail: currentTrip));
      } else {
        emit(TripError(e.toString(), tripDetail: currentTrip));
      }
    }
  }

  Future<void> completeTrip(int tripId) async {
    TripDetailModel? currentTrip;
    if (state is TripLoaded) {
      currentTrip = (state as TripLoaded).tripDetail;
    } else if (state is StartTripLoading) {
      currentTrip = (state as StartTripLoading).tripDetail;
    } else if (state is CompleteTripLoading) {
      currentTrip = (state as CompleteTripLoading).tripDetail;
    } else if (state is StartTripSuccess) {
      currentTrip = (state as StartTripSuccess).tripDetail;
    }

    if (currentTrip != null) {
      emit(CompleteTripLoading(currentTrip));
    } else {
      emit(TripLoading());
    }

    try {
      final languageCode = Caching.instance?.readString(CachingKey.LANGUAGE) ?? 'en';
      final response = await NetworkHelper.instance.post(
        endPoint: EndPoints.COMPLETE_TRIP(tripId.toString()),
      );
      if (response.statusCode == 200) {
        final tripDetailResponse = TripDetailResponse.fromJson(response.data, languageCode);
        if (tripDetailResponse.status) {
          emit(CompleteTripSuccess(tripDetailResponse.data ?? currentTrip!, tripDetailResponse.message));
        } else {
          emit(TripError(tripDetailResponse.message));
        }
      } else {
        emit(TripError('Failed to complete trip', tripDetail: currentTrip));
      }
    } catch (e) {
      if (e is Failure) {
        emit(TripError(e.message, tripDetail: currentTrip));
      } else {
        emit(TripError(e.toString(), tripDetail: currentTrip));
      }
    }
  }

  Future<void> fetchAllTrips() async {
    emit(AllTripsLoading());
    try {
      final languageCode = Caching.instance?.readString(CachingKey.LANGUAGE) ?? 'en';

      final responses = await Future.wait([
        NetworkHelper.instance.get(endPoint: EndPoints.TRIPS_PENDING),
        NetworkHelper.instance.get(endPoint: EndPoints.TRIPS_CONFIRMED),
        NetworkHelper.instance.get(endPoint: EndPoints.TRIPS_CANCELLED),
      ]);

      List<TripDetailModel> allTrips = [];
      String errorMessage = '';

      for (var response in responses) {
        if (response.statusCode == 200) {
          final allTripsResponse = AllTripsResponse.fromJson(response.data, languageCode);
          if (allTripsResponse.status) {
            allTrips.addAll(allTripsResponse.data);
          } else {
            errorMessage = allTripsResponse.message;
          }
        }
      }

      if (allTrips.isNotEmpty || errorMessage.isEmpty) {
        emit(AllTripsLoaded(allTrips));
      } else {
        emit(AllTripsError(errorMessage.isNotEmpty ? errorMessage : 'Failed to fetch trips'));
      }
    } catch (e) {
      emit(AllTripsError(e.toString()));
    }
  }

  Future<void> fetchCompletedTrips() async {
    emit(AllTripsLoading());
    try {
      final languageCode =
          Caching.instance?.readString(CachingKey.LANGUAGE) ?? 'en';
      final userType = Caching.instance?.readString(CachingKey.USER_TYPE);
      final endpoint = userType == 'user'
          ? EndPoints.MY_COMPLETED_TRIPS
          : EndPoints.TRIPS_COMPLETED;

      final response = await NetworkHelper.instance.get(endPoint: endpoint);

      if (response.statusCode == 200) {
        final allTripsResponse =
        AllTripsResponse.fromJson(response.data, languageCode);
        if (allTripsResponse.status) {
          emit(AllTripsLoaded(allTripsResponse.data));
        } else {
          emit(AllTripsError(allTripsResponse.message));
        }
      } else {
        emit(AllTripsError('Failed to fetch completed trips'));
      }
    } catch (e) {
      emit(AllTripsError(e.toString()));
    }
  }

  Future<void> fetchTripSettings() async {
    emit(TripSettingsLoading());
    try {
      final languageCode = Caching.instance?.readString(CachingKey.LANGUAGE) ?? 'en';
      final response = await NetworkHelper.instance.get(endPoint: EndPoints.TRIP_SETTINGS);

      if (response.statusCode == 200) {
        final tripSettingsResponse = TripSettingResponse.fromJson(response.data, languageCode);
        if (tripSettingsResponse.status) {
          emit(TripSettingsLoaded(tripSettingsResponse.data));
        } else {
          emit(TripSettingsError(tripSettingsResponse.message));
        }
      } else {
        emit(TripSettingsError('Failed to fetch trip settings'));
      }
    } catch (e) {
      emit(TripSettingsError(e.toString()));
    }
  }

  Future<void> createTrip({
    required int tripSettingId,
    required String startAddress,
    required double startLatitude,
    required double startLongitude,
    required String endAddress,
    required double endLatitude,
    required double endLongitude,
    required String departureTime,
    required int seats,
    required String type,
  }) async {
    List<TripSettingModel> currentSettings = [];
    if (state is TripSettingsLoaded) {
      currentSettings = (state as TripSettingsLoaded).tripSettings;
    } else if (state is CreateTripError) {
      currentSettings = (state as CreateTripError).tripSettings;
    }

    emit(CreateTripLoading(currentSettings));
    try {
      final languageCode = Caching.instance?.readString(CachingKey.LANGUAGE) ?? 'en';
      final response = await NetworkHelper.instance.post(
        endPoint: EndPoints.TRIPS,
        params: {
          'trip_setting_id': tripSettingId,
          'start_address': startAddress,
          'start_latitude': startLatitude,
          'start_longitude': startLongitude,
          'end_address': endAddress,
          'end_latitude': endLatitude,
          'end_longitude': endLongitude,
          'departure_time': departureTime,
          'seats': seats,
          'type': type,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final tripResponse = TripDetailResponse.fromJson(response.data, languageCode);
        if (tripResponse.status && tripResponse.data != null) {
          emit(CreateTripSuccess(tripResponse.data!));
        } else {
          emit(CreateTripError(tripResponse.message, currentSettings));
        }
      } else {
        emit(CreateTripError('Failed to create trip', currentSettings));
      }
    } catch (e) {
      if (e is Failure) {
        emit(CreateTripError(e.message, currentSettings));
      } else {
        emit(CreateTripError(e.toString(), currentSettings));
      }
    }
  }

  Future<void> rateTrip({
    required int bookingId,
    required double rate,
    required String comment,
  }) async {
    TripDetailModel? currentTrip;
    if (state is TripLoaded) {
      currentTrip = (state as TripLoaded).tripDetail;
    } else if (state is RateTripLoading) {
      currentTrip = (state as RateTripLoading).tripDetail;
    }

    emit(RateTripLoading(tripDetail: currentTrip));
    try {
      final languageCode = Caching.instance?.readString(CachingKey.LANGUAGE) ?? 'en';
      final response = await NetworkHelper.instance.post(
        endPoint: EndPoints.RATE_BOOKING(bookingId.toString()),
        data: {
          'rate': rate,
          'comment': comment,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final status = response.data['status'] ?? false;
        final messageData = response.data['message'];
        String message = '';

        if (messageData is Map) {
          message = messageData[languageCode] ?? messageData['ar'] ?? (messageData.isNotEmpty ? messageData.values.first.toString() : '');
        } else {
          message = messageData?.toString() ?? '';
        }

        if (status) {
          emit(RateTripSuccess(message, tripDetail: currentTrip));
        } else {
          emit(RateTripError(message, tripDetail: currentTrip));
        }
      } else {
        emit(RateTripError('Failed to add rating', tripDetail: currentTrip));
      }
    } catch (e) {
      if (e is Failure) {
        emit(RateTripError(e.message, tripDetail: currentTrip));
      } else {
        emit(RateTripError(e.toString(), tripDetail: currentTrip));
      }
    }
  }
}
