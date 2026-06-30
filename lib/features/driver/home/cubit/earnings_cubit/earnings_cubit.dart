import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:fayouma/core/network/network.dart';
import 'package:fayouma/core/caching/caching.dart';
import '../../data/earnings_model.dart';

part 'earnings_state.dart';

class EarningsCubit extends Cubit<EarningsState> {
  EarningsCubit() : super(EarningsInitial());

  Future<void> fetchEarnings() async {
    emit(EarningsLoading());
    try {
      final languageCode = Caching.instance?.readString(CachingKey.LANGUAGE) ?? 'en';
      final response = await NetworkHelper.instance.get(endPoint: EndPoints.MY_EARNINGS);

      if (response.statusCode == 200) {
        final earningsResponse = EarningsResponse.fromJson(response.data, languageCode);
        if (earningsResponse.status && earningsResponse.data != null) {
          emit(EarningsLoaded(earningsResponse.data!));
        } else {
          emit(EarningsError(earningsResponse.message));
        }
      } else {
        emit(EarningsError('Failed to fetch earnings'));
      }
    } catch (e) {
      if (e is Failure) {
        emit(EarningsError(e.message));
      } else {
        emit(EarningsError(e.toString()));
      }
    }
  }
}
