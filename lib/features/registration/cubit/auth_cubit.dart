import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fayouma/core/caching/caching.dart';
import 'package:fayouma/core/helper/utils/dialog_util.dart';
import 'package:fayouma/core/navigation/navigation.dart';

import '../../../core/firebase/firebase.dart';
import '../../../core/manager/firebase_user_manager.dart';
import '../../../core/manager/onesignal/onesignal_service.dart';
import '../../../core/network/network.dart';
import '../data/auth_response_model.dart';
import '../data/register_model.dart';
import '../data/user_model.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final IFirebaseAuth _auth;
  final IFirebaseStore _store;

  AuthCubit(this._auth, this._store) : super(AuthInitial());

  Future<void> login(String phone, String password) async {
    emit(AuthLoading());

    try {
      final response = await NetworkHelper.instance.post(
        endPoint: EndPoints.LOGIN,
        data: {
          "phone": phone,
          "password": password,
        },
        withToken: false,
      );

      final RegisterResponse loginResponse =
      RegisterResponse.fromJson(response.data);

      if (loginResponse.status) {
        final String userId = loginResponse.user.id.toString();

        await Caching.instance?.secureWrite(
          CachingKey.REFRESH_TOKEN,
          loginResponse.token,
        );

        Caching.instance?.writeData(
          CachingKey.IS_LOGIN,
          true,
        );

        Caching.instance?.writeData(
          CachingKey.USER_TYPE,
          loginResponse.user.accountType,
        );

        await Caching.instance?.secureWrite(
          CachingKey.EMAIL,
          loginResponse.user.email,
        );

        await Caching.instance?.secureWrite(
          CachingKey.PHONE,
          loginResponse.user.phone,
        );

        await Caching.instance?.secureWrite(
          CachingKey.USER_ID,
          userId,
        );

        await Caching.instance?.secureWrite(
          CachingKey.USERNAME,
          loginResponse.user.name,
        );

        await Caching.instance?.secureWrite(
          CachingKey.AVATAR,
          loginResponse.user.avatar ?? '',
        );

        await Caching.instance?.secureWrite(
          CachingKey.CAR_IMG,
          loginResponse.user.carImg ?? '',
        );

        await Caching.instance?.secureWrite(
          CachingKey.CAR_LICENSE,
          loginResponse.user.carLicense ?? '',
        );

        await Caching.instance?.secureWrite(
          CachingKey.DRIVING_LICENSE,
          loginResponse.user.drivingLicense ?? '',
        );

        await Caching.instance?.secureWrite(
          CachingKey.PERSONAL_CARD,
          loginResponse.user.personalCard ?? '',
        );

        try {
          await FirebaseUserManager.instance
              .saveCurrentUser(
            userId: userId,
            name: loginResponse.user.name,
            type: loginResponse.user.accountType,
            email: loginResponse.user.email,
            phone: loginResponse.user.phone,
            avatar: loginResponse.user.avatar,
          )
              .timeout(const Duration(seconds: 5));
        } catch (e) {
          log("Firebase sync failed: ${e.toString()}");
        }

        try {
          await OneSignalService.instance.login(userId);
        } catch (e) {
          log("OneSignal login failed: ${e.toString()}");
        }

        emit(AuthSignedIn());
      } else {
        emit(AuthError(loginResponse.message.ar));
      }
    } catch (e) {
      emit(AuthError(ErrorHandler.handle(e).failure!.message));
    }
  }

  Future<void> signUpWithEmail(
      String email,
      String password,
      String userName,
      String id, {
        String role = 'user',
      }) async {
    emit(AuthLoading());

    final token = await Caching.instance!.readSecret(CachingKey.FCM_TOKEN);

    try {
      final user = await _auth.signUpWithEmail(email, password);

      if (user != null) {
        await user.sendEmailVerification();

        final bool isIdTaken = await _isUserIdExist(
          id,
          token ?? '',
          user.uid,
          role: role,
        );

        if (!isIdTaken) {
          user.delete();

          emit(
            const AuthError(
              'لقد ادخلت رقم غير موجود من فضلك تاكد من الرقم وحاول مرة اخرى',
            ),
          );

          return;
        }

        final UserModel newUser = UserModel(
          uid: user.uid,
          userId: id,
          userName: userName,
          email: email,
          password: password,
          type: role,
          token: token ?? '',
        );

        _store.saveData(
          "users",
          newUser.toJson(),
          docId: user.uid,
        );

        try {
          await OneSignalService.instance.login(id);
        } catch (e) {
          log("OneSignal login failed: ${e.toString()}");
        }

        emit(AuthSignedIn());
      } else {
        emit(
          const AuthError(
            'لم يتم انشاء الحساب الرجاء المحاولة مرة اخرى',
          ),
        );
      }
    } catch (e) {
      emit(AuthError(ErrorHandler.handle(e).failure!.message));
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String type,
    String? carImg,
    String? carLicense,
    String? drivingLicense,
    String? personalCard,
  }) async {
    emit(AuthLoading());

    try {
      final FormData formData = FormData.fromMap({
        "name": name,
        "email": email,
        "password": password,
        "password_confirmation": password,
        "phone": phone,
        "type": type,
      });

      if (type == 'driver') {
        if (carImg != null) {
          formData.files.add(
            MapEntry(
              "car_img",
              await MultipartFile.fromFile(carImg),
            ),
          );
        }

        if (carLicense != null) {
          formData.files.add(
            MapEntry(
              "car_license",
              await MultipartFile.fromFile(carLicense),
            ),
          );
        }

        if (drivingLicense != null) {
          formData.files.add(
            MapEntry(
              "driving_license",
              await MultipartFile.fromFile(drivingLicense),
            ),
          );
        }

        if (personalCard != null) {
          formData.files.add(
            MapEntry(
              "personal_card",
              await MultipartFile.fromFile(personalCard),
            ),
          );
        }
      }

      final response = await NetworkHelper.instance.post(
        endPoint: EndPoints.REGISTER,
        data: formData,
        withToken: false,
      );

      final RegisterResponse registerResponse =
      RegisterResponse.fromJson(response.data);

      if (registerResponse.status) {
        final String userId = registerResponse.user.id.toString();

        await Caching.instance?.secureWrite(
          CachingKey.REFRESH_TOKEN,
          registerResponse.token,
        );

        if (type != 'driver') {
          Caching.instance?.writeData(
            CachingKey.IS_LOGIN,
            true,
          );
        }

        Caching.instance?.writeData(
          CachingKey.USER_TYPE,
          registerResponse.user.accountType,
        );

        await Caching.instance?.secureWrite(
          CachingKey.EMAIL,
          registerResponse.user.email,
        );

        await Caching.instance?.secureWrite(
          CachingKey.PHONE,
          registerResponse.user.phone,
        );

        await Caching.instance?.secureWrite(
          CachingKey.USER_ID,
          userId,
        );

        await Caching.instance?.secureWrite(
          CachingKey.USERNAME,
          registerResponse.user.name,
        );

        await Caching.instance?.secureWrite(
          CachingKey.AVATAR,
          registerResponse.user.avatar ?? '',
        );

        await Caching.instance?.secureWrite(
          CachingKey.CAR_IMG,
          registerResponse.user.carImg ?? '',
        );

        await Caching.instance?.secureWrite(
          CachingKey.CAR_LICENSE,
          registerResponse.user.carLicense ?? '',
        );

        await Caching.instance?.secureWrite(
          CachingKey.DRIVING_LICENSE,
          registerResponse.user.drivingLicense ?? '',
        );

        await Caching.instance?.secureWrite(
          CachingKey.PERSONAL_CARD,
          registerResponse.user.personalCard ?? '',
        );

        try {
          await FirebaseUserManager.instance
              .saveCurrentUser(
            userId: userId,
            name: registerResponse.user.name,
            type: registerResponse.user.accountType,
            email: registerResponse.user.email,
            phone: registerResponse.user.phone,
            avatar: registerResponse.user.avatar,
          )
              .timeout(const Duration(seconds: 5));
        } catch (e) {
          log("Firebase sync failed: ${e.toString()}");
        }

        try {
          await OneSignalService.instance.login(userId);
        } catch (e) {
          log("OneSignal login failed: ${e.toString()}");
        }

        emit(AuthSignedIn());
      } else {
        emit(AuthError(registerResponse.message.ar));
      }
    } catch (e) {
      emit(AuthError(ErrorHandler.handle(e).failure!.message));
    }
  }

  Future<bool> _isUserIdExist(
      String id,
      String token,
      String firebaseId, {
        String role = 'user',
      }) async {
    try {
      await NetworkHelper.instance.patch(
        endPoint: EndPoints.ADD_USER,
        data: {
          "cardcode": id,
          "firebaseCode": firebaseId,
          "accountType": role,
          "usertoken": token,
        },
      );

      return true;
    } catch (e) {
      log(e.toString(), error: e);
      return false;
    }
  }

  Future<void> sendVerificationCode(String email) async {
    emit(AuthLoading());

    try {
      final response = await NetworkHelper.instance.post(
        endPoint: EndPoints.SEND_VERIFICATION_CODE,
        data: {
          "email": email,
        },
        withToken: false,
      );

      final AuthResponse authResponse =
      AuthResponse.fromJson(response.data);

      if (authResponse.status) {
        emit(AuthCodeSent());
      } else {
        emit(AuthError(authResponse.message.ar));
      }
    } catch (e) {
      emit(AuthError(ErrorHandler.handle(e).failure!.message));
    }
  }

  Future<void> resetPassword({
    required String email,
    required String code,
    required String password,
    required String passwordConfirmation,
  }) async {
    emit(AuthLoading());

    try {
      final response = await NetworkHelper.instance.post(
        endPoint: EndPoints.RESET_PASSWORD,
        data: {
          "email": email,
          "code": code,
          "password": password,
          "password_confirmation": passwordConfirmation,
        },
        withToken: false,
      );

      final AuthResponse authResponse =
      AuthResponse.fromJson(response.data);

      if (authResponse.status) {
        emit(AuthPasswordResetSuccess());
      } else {
        emit(AuthError(authResponse.message.ar));
      }
    } catch (e) {
      emit(AuthError(ErrorHandler.handle(e).failure!.message));
    }
  }

  Future<void> signOut() async {
    emit(AuthLoading());

    try {
      DialogUtil.showLoadingDialog("Logging you out");

      try {
        await NetworkHelper.instance.post(
          endPoint: EndPoints.LOGOUT,
          withToken: true,
        );
      } catch (e) {
        log("Logout API failed: ${e.toString()}");
      }

      try {
        await OneSignalService.instance.logout();
      } catch (e) {
        log("OneSignal logout failed: ${e.toString()}");
      }

      DialogUtil.hideLoadingDialog();

      Caching.instance?.clear();
      await Caching.instance?.clearSecrets();

      NavigationHelper.navigateTo(AppRoute.LOGIN, clean: true);

      emit(AuthSignedOut());
    } catch (e) {
      DialogUtil.hideLoadingDialog();
      emit(AuthError(ErrorHandler.handle(e).failure!.message));
    }
  }
}