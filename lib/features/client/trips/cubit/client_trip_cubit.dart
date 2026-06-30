import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fayouma/core/network/network.dart';
import 'package:fayouma/core/caching/caching.dart';
import 'package:fayouma/features/client/trips/data/my_requests_model.dart';
import 'package:fayouma/features/driver/trips/data/trip_detail_model.dart';
import 'package:fayouma/features/driver/trips/data/trip_model.dart';
import 'client_trip_state.dart';

class ClientTripCubit extends Cubit<ClientTripState> {
  ClientTripCubit() : super(ClientTripInitial());

  Future<void> fetchTripsBySetting(int settingId) async {
    emit(ClientTripLoading());
    try {
      final languageCode = Caching.instance?.readString(CachingKey.LANGUAGE) ?? 'en';
      final response = await NetworkHelper.instance.get(
        endPoint: EndPoints.TRIP_SETTING_TRIPS(settingId.toString()),
      );

      if (response.statusCode == 200) {
        final allTripsResponse = AllTripsResponse.fromJson(response.data, languageCode);
        if (allTripsResponse.status) {
          emit(ClientTripLoaded(allTripsResponse.data));
        } else {
          emit(ClientTripError(allTripsResponse.message));
        }
      } else {
        emit(ClientTripError('Failed to fetch trips'));
      }
    } catch (e) {
      if (e is Failure) {
        emit(ClientTripError(e.message));
      } else {
        emit(ClientTripError(e.toString()));
      }
    }
  }

  Future<void> fetchBookingDetails(int bookingId) async {
    emit(ClientTripLoading());
    try {
      final languageCode = Caching.instance?.readString(CachingKey.LANGUAGE) ?? 'en';
      final response = await NetworkHelper.instance.get(
        endPoint: EndPoints.BOOKING_DETAILS(bookingId.toString()),
      );

      if (response.statusCode == 200) {
        final bookingDetailsResponse = BookingDetailsResponse.fromJson(response.data, languageCode);
        if (bookingDetailsResponse.status && bookingDetailsResponse.data != null) {
          emit(ClientBookingDetailsLoaded(bookingDetailsResponse.data!));
        } else {
          emit(ClientTripError(bookingDetailsResponse.message));
        }
      } else {
        emit(ClientTripError('Failed to fetch booking details'));
      }
    } catch (e) {
      if (e is Failure) {
        emit(ClientTripError(e.message));
      } else {
        emit(ClientTripError(e.toString()));
      }
    }
  }

  Future<void> fetchTripDetails(int tripId) async {
    emit(ClientTripLoading());
    try {
      final languageCode = Caching.instance?.readString(CachingKey.LANGUAGE) ?? 'en';
      final response = await NetworkHelper.instance.get(
        endPoint: EndPoints.CLIENT_TRIP_DETAILS(tripId.toString()),
      );

      if (response.statusCode == 200) {
        final tripDetailResponse = TripDetailResponse.fromJson(response.data, languageCode);
        if (tripDetailResponse.status && tripDetailResponse.data != null) {
          emit(ClientTripLoaded([tripDetailResponse.data!]));
        } else {
          emit(ClientTripError(tripDetailResponse.message));
        }
      } else {
        emit(ClientTripError('Failed to fetch trip details'));
      }
    } catch (e) {
      if (e is Failure) {
        emit(ClientTripError(e.message));
      } else {
        emit(ClientTripError(e.toString()));
      }
    }
  }

  Future<void> fetchAllTrips({
    String? departureTime,
    String? latitude,
    String? longitude,
    String? address,
    int? seats,
  }) async {
    emit(ClientTripLoading());
    try {
      final languageCode = Caching.instance?.readString(CachingKey.LANGUAGE) ?? 'en';

      final Map<String, dynamic> queryParameters = {};
      if (departureTime != null) queryParameters['departure_time'] = departureTime;
      if (latitude != null) queryParameters['latitude'] = latitude;
      if (longitude != null) queryParameters['longitude'] = longitude;
      if (address != null) queryParameters['address'] = address;
      if (seats != null) queryParameters['seats'] = seats;

      final response = await NetworkHelper.instance.get(
        endPoint: EndPoints.LIST_TRIPS,
        params: queryParameters,
      );

      if (response.statusCode == 200) {
        final allTripsResponse = AllTripsResponse.fromJson(response.data, languageCode);
        if (allTripsResponse.status) {
          emit(ClientTripLoaded(allTripsResponse.data));
        } else {
          emit(ClientTripError(allTripsResponse.message));
        }
      } else {
        emit(ClientTripError('Failed to fetch trips'));
      }
    } catch (e) {
      if (e is Failure) {
        emit(ClientTripError(e.message));
      } else {
        emit(ClientTripError(e.toString()));
      }
    }
  }

  Future<void> bookTrip({
    required int tripId,
    required int seats,
    required File? depositImage,
  }) async {
    final List<TripDetailModel> currentTrips =
    state is ClientTripLoaded ? (state as ClientTripLoaded).trips : [];
    emit(ClientTripBookingLoading(currentTrips));
    try {
      final languageCode =
          Caching.instance?.readString(CachingKey.LANGUAGE) ?? 'en';

      final Map<String, dynamic> body = {
        'seats': seats,
      };

      if (depositImage != null) {
        body['deposit'] = await MultipartFile.fromFile(
          depositImage.path,
          filename: depositImage.path.split('/').last,
        );
      }

      final response = await NetworkHelper.instance.post(
        endPoint: EndPoints.BOOK_TRIP(tripId.toString()),
        data: FormData.fromMap(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final status = response.data['status'] ?? false;
        final messageData = response.data['message'];
        String message = '';

        if (messageData is Map) {
          message = messageData[languageCode] ??
              messageData['ar'] ??
              (messageData.isNotEmpty
                  ? messageData.values.first.toString()
                  : '');
        } else {
          message = messageData?.toString() ?? '';
        }

        if (status) {
          emit(ClientTripBookingSuccess(currentTrips, message));
        } else {
          emit(ClientTripBookingError(currentTrips, message));
        }
      } else {
        emit(ClientTripBookingError(currentTrips, 'Failed to book trip'));
      }
    } catch (e) {
      if (e is Failure) {
        emit(ClientTripBookingError(currentTrips, e.message));
      } else {
        emit(ClientTripBookingError(currentTrips, e.toString()));
      }
    }
  }

  Future<void> fetchMyRequests() async {
    emit(ClientTripLoading());
    try {
      final languageCode = Caching.instance?.readString(CachingKey.LANGUAGE) ?? 'en';
      final response = await NetworkHelper.instance.get(
        endPoint: EndPoints.MY_REQUESTS,
      );

      if (response.statusCode == 200) {
        final myRequestsResponse = MyRequestsResponse.fromJson(response.data, languageCode);
        if (myRequestsResponse.status) {
          emit(ClientRequestsLoaded(myRequestsResponse.data));
        } else {
          emit(ClientTripError(myRequestsResponse.message));
        }
      } else {
        emit(ClientTripError('Failed to fetch requests'));
      }
    } catch (e) {
      if (e is Failure) {
        emit(ClientTripError(e.message));
      } else {
        emit(ClientTripError(e.toString()));
      }
    }
  }

  Future<void> cancelBooking(int bookingId) async {
    final List<BookingModel> currentRequests =
    state is ClientRequestsLoaded ? (state as ClientRequestsLoaded).requests : [];

    emit(ClientCancelBookingLoading(currentRequests, bookingId: bookingId));
    try {
      final languageCode = Caching.instance?.readString(CachingKey.LANGUAGE) ?? 'en';
      final response = await NetworkHelper.instance.post(
        endPoint: EndPoints.CANCEL_BOOKING_CLIENT(bookingId.toString()),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final status = response.data['status'] ?? false;
        final messageData = response.data['message'];
        String message = '';

        if (messageData is Map) {
          message = messageData[languageCode] ??
              messageData['ar'] ??
              (messageData.isNotEmpty ? messageData.values.first.toString() : '');
        } else {
          message = messageData?.toString() ?? '';
        }

        if (status) {
          emit(ClientCancelBookingSuccess(currentRequests, message));
          fetchMyRequests();
        } else {
          emit(ClientCancelBookingError(currentRequests, message));
        }
      } else {
        emit(ClientCancelBookingError(currentRequests, 'Failed to cancel booking'));
      }
    } catch (e) {
      if (e is Failure) {
        emit(ClientCancelBookingError(currentRequests, e.message));
      } else {
        emit(ClientCancelBookingError(currentRequests, e.toString()));
      }
    }
  }

  Future<void> rateTrip({
    required int bookingId,
    required double rate,
    required String comment,
  }) async {
    BookingModel? currentBooking;
    List<TripDetailModel>? currentTrips;
    if (state is ClientBookingDetailsLoaded) {
      currentBooking = (state as ClientBookingDetailsLoaded).booking;
    } else if (state is ClientTripLoaded) {
      currentTrips = (state as ClientTripLoaded).trips;
    } else if (state is ClientTripRatingLoading) {
      currentBooking = (state as ClientTripRatingLoading).booking;
      currentTrips = (state as ClientTripRatingLoading).trips;
    }

    emit(ClientTripRatingLoading(booking: currentBooking, trips: currentTrips));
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
          emit(ClientTripRatingSuccess(message, booking: currentBooking, trips: currentTrips));
        } else {
          emit(ClientTripRatingError(message, booking: currentBooking, trips: currentTrips));
        }
      } else {
        emit(ClientTripRatingError('Failed to add rating', booking: currentBooking, trips: currentTrips));
      }
    } catch (e) {
      if (e is Failure) {
        emit(ClientTripRatingError(e.message, booking: currentBooking, trips: currentTrips));
      } else {
        emit(ClientTripRatingError(e.toString(), booking: currentBooking, trips: currentTrips));
      }
    }
  }
}
