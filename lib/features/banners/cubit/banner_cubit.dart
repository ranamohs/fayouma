import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fayouma/core/network/network.dart';
import '../data/banner_model.dart';
import 'banner_state.dart';

class BannerCubit extends Cubit<BannerState> {
  BannerCubit() : super(BannerInitial());

  Future<void> fetchBanners() async {
    emit(BannerLoading());
    try {
      final response = await NetworkHelper.instance.get(endPoint: EndPoints.BANNERS);
      final bannersData = response.data['data'] as List;
      final banners = bannersData.map((json) => BannerModel.fromJson(json)).toList();
      emit(BannerLoaded(banners));
    } catch (e) {
      emit(BannerError(ErrorHandler.handle(e).failure?.message ?? e.toString()));
    }
  }
}
