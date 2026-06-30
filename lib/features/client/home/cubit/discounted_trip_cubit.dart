import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fayouma/core/network/network.dart';
import 'package:fayouma/core/caching/caching.dart';
import 'package:fayouma/features/driver/trips/data/trip_detail_model.dart';
import 'package:fayouma/features/driver/trips/data/trip_model.dart';

import 'discounted_trip_state.dart';

class DiscountedTripCubit extends Cubit<DiscountedTripState> {
  DiscountedTripCubit() : super(DiscountedTripInitial());

  Future<void> fetchDiscountedTrips() async {
    emit(DiscountedTripLoading());
    try {
      final languageCode = Caching.instance?.readString(CachingKey.LANGUAGE) ?? 'en';
      final response = await NetworkHelper.instance.get(
        endPoint: EndPoints.DISCOUNTED_TRIPS,
      );

      if (response.statusCode == 200) {
        final allTripsResponse = AllTripsResponse.fromJson(response.data, languageCode);
        if (allTripsResponse.status) {
          emit(DiscountedTripLoaded(allTripsResponse.data));
        } else {
          emit(DiscountedTripError(allTripsResponse.message));
        }
      } else {
        emit(DiscountedTripError('Failed to fetch discounted trips'));
      }
    } catch (e) {
      if (e is Failure) {
        emit(DiscountedTripError(e.message));
      } else {
        emit(DiscountedTripError(e.toString()));
      }
    }
  }
}
