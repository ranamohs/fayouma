import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fayouma/core/network/network.dart';
import '../data/banner_model.dart';
import 'banner_state.dart';

class BannerCubit extends Cubit<BannerState> {
  BannerCubit() : super(BannerInitial());

  Future<void> fetchBanners() async {
    emit(BannerLoading());
    try {
      final banners=<BannerModel>[];for(int page=1;;page++){final response=await NetworkHelper.instance.get(endPoint:EndPoints.BANNERS,params:{'page':page},withToken:false);if(isClosed)return;final json=response.data;banners.addAll((json['data'] as List).map((row)=>BannerModel.fromJson(row)));if(page>=(json['meta']?['last_page']??1))break;}emit(BannerLoaded(banners));
    } catch (e) {
      if(!isClosed)emit(BannerError(ErrorHandler.handle(e).failure?.message ?? e.toString()));
    }
  }
}
