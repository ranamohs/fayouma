import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:fayouma/core/network/network.dart';
import 'package:fayouma/core/caching/caching.dart';
import '../data/request_detail_model.dart';

part 'request_state.dart';

class RequestCubit extends Cubit<RequestState> {
  RequestCubit() : super(RequestInitial());

  Future<void> fetchRequestDetail(int bookingId) async {
    emit(RequestLoading());
    try {
      final languageCode = Caching.instance?.readString(CachingKey.LANGUAGE) ?? 'en';

      final response = await NetworkHelper.instance.get(
        endPoint: EndPoints.REQUEST_DETAILS(bookingId.toString()),
      );

      if (response.statusCode == 200) {
        final requestDetailResponse = RequestDetailResponse.fromJson(response.data, languageCode);

        if (requestDetailResponse.status && requestDetailResponse.data != null) {
          emit(RequestLoaded(requestDetailResponse.data!));
        } else {
          emit(RequestError(requestDetailResponse.message));
        }
      } else {
        emit(RequestError('Failed to fetch request details'));
      }
    } catch (e) {
      emit(RequestError(e.toString()));
    }
  }

  Future<void> confirmBooking(int bookingId) async {
    emit(RequestActionLoading());
    try {
      final languageCode = Caching.instance?.readString(CachingKey.LANGUAGE) ?? 'en';

      final response = await NetworkHelper.instance.post(
        endPoint: EndPoints.CONFIRM_BOOKING(bookingId.toString()),
      );

      if (response.statusCode == 200) {
        final status = response.data['status'] ?? false;
        final messageMap = response.data['message'];
        final message = messageMap is Map ? (messageMap[languageCode] ?? '') : (messageMap ?? '');

        if (status) {
          emit(RequestActionSuccess(message));
        } else {
          emit(RequestActionError(message));
        }
      } else {
        emit(RequestActionError('Failed to confirm booking'));
      }
    } catch (e) {
      emit(RequestActionError(e.toString()));
    }
  }

  Future<void> cancelBooking(int bookingId) async {
    emit(RequestActionLoading());
    try {
      final languageCode = Caching.instance?.readString(CachingKey.LANGUAGE) ?? 'en';

      final response = await NetworkHelper.instance.post(
        endPoint: EndPoints.CANCEL_BOOKING(bookingId.toString()),
      );

      if (response.statusCode == 200) {
        final status = response.data['status'] ?? false;
        final messageMap = response.data['message'];
        final message = messageMap is Map ? (messageMap[languageCode] ?? '') : (messageMap ?? '');

        if (status) {
          emit(RequestActionSuccess(message));
        } else {
          emit(RequestActionError(message));
        }
      } else {
        emit(RequestActionError('Failed to cancel booking'));
      }
    } catch (e) {
      emit(RequestActionError(e.toString()));
    }
  }
}
