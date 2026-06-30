import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fayouma/core/caching/caching.dart';
import 'package:fayouma/core/network/network.dart';
import 'package:fayouma/features/settings/data/default_page_model.dart';

part 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  final String Function() languageCodeFromContext;
  SettingsCubit({required this.languageCodeFromContext}) : super(SettingsInitial());

  Future<void> fetchDefaultPage(String pageName, String languageCode) async {
    emit(DefaultPageLoading());
    try {
      final response = await NetworkHelper.instance.get(
        endPoint: EndPoints.DEFAULT_PAGES(pageName),
      );

      final pageResponse = DefaultPageResponse.fromJson(response.data, languageCode);

      if (pageResponse.status) {
        emit(DefaultPageSuccess(pageResponse.data));
      } else {
        emit(DefaultPageError(pageResponse.message));
      }
    } catch (e) {
      emit(DefaultPageError(ErrorHandler.handle(e).failure!.message));
    }
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
    String? imagePath,
  }) async {
    emit(ProfileUpdateLoading());
    try {
      Map<String, dynamic> data = {
        "name": name,
        "email": email,
        "phone": phone,
      };

      if (imagePath != null) {
        data["image"] = await MultipartFile.fromFile(imagePath);
      }

      final response = await NetworkHelper.instance.post(
        endPoint: EndPoints.UPDATE_PROFILE,
        data: FormData.fromMap(data),
      );

      final languageCode = languageCodeFromContext();
      if (response.data['status']) {
        // Update local cache
        await Caching.instance?.secureWrite(CachingKey.USERNAME, name);
        await Caching.instance?.secureWrite(CachingKey.EMAIL, email);
        await Caching.instance?.secureWrite(CachingKey.PHONE, phone);
        if (response.data['data'] != null && response.data['data']['avatar'] != null) {
          await Caching.instance?.secureWrite(CachingKey.AVATAR, response.data['data']['avatar']);
        }

        emit(ProfileUpdateSuccess(response.data['message'][languageCode] ?? response.data['message']['en'] ?? "Profile updated successfully"));
      } else {
        emit(ProfileUpdateError(response.data['message'][languageCode] ?? response.data['message']['en'] ?? "Failed to update profile"));
      }
    } catch (e) {
      emit(ProfileUpdateError(ErrorHandler.handle(e).failure!.message));
    }
  }
}
