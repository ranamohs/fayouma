import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fayouma/core/network/network.dart';
import 'package:fayouma/core/caching/caching.dart';
import '../../data/home_data_model.dart';
import '../../data/passenger_request_model.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(HomeInitial());

  Future<void> fetchHomeData() async {
    emit(HomeLoading());
    try {
      final languageCode = Caching.instance?.readString(CachingKey.LANGUAGE) ?? 'en';

      final homeResponseTask = NetworkHelper.instance.get(
        endPoint: EndPoints.HOME,
      );

      final requestsResponseTask = NetworkHelper.instance.get(
        endPoint: EndPoints.PASSENGERS_REQUESTS,
      );

      final responses = await Future.wait([homeResponseTask, requestsResponseTask]);

      final homeResponseData = responses[0];
      final requestsResponseData = responses[1];

      if (homeResponseData.statusCode == 200) {
        final homeResponse = HomeResponse.fromJson(homeResponseData.data, languageCode);

        List<PassengerRequestModel> passengerRequests = [];
        if (requestsResponseData.statusCode == 200) {
          final requestsResponse = PassengerRequestsResponse.fromJson(requestsResponseData.data, languageCode);
          if (requestsResponse.status) {
            passengerRequests = requestsResponse.data;
          }
        }

        if (homeResponse.status) {
          emit(HomeLoaded(homeResponse.data, passengerRequests: passengerRequests));
        } else {
          emit(HomeError(homeResponse.message));
        }
      } else {
        emit(HomeError('Failed to fetch home data'));
      }
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }
}
