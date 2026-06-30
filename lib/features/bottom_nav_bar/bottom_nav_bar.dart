import 'dart:io';

import 'package:fayouma/app/config/config.dart';
import 'package:fayouma/core/caching/caching.dart';
import 'package:fayouma/core/firebase/firebase.dart';
import 'package:fayouma/core/logger/talker.dart';
import 'package:fayouma/core/manager/biometric/biometric_manager.dart';
import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/core/resources/strings.dart';
import 'package:fayouma/features/bottom_nav_bar/widgets/bottom_nav_bars.dart';
import 'package:fayouma/features/bottom_nav_bar/widgets/bottom_nav_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:upgrader/upgrader.dart';

import 'cubit/navigation_cubit.dart';

class BottomNavBarView extends StatefulWidget {
  const BottomNavBarView({super.key});

  @override
  BottomNavBarViewState createState() => BottomNavBarViewState();
}

class BottomNavBarViewState extends State<BottomNavBarView> {
  final bool isUser = Caching.instance!.readBoolean(CachingKey.IS_LOGIN);
  String? currentUserType = Caching.instance!.readString(CachingKey.USER_TYPE);
  String? currentUserToken = Caching.instance!.readString(CachingKey.FCM_TOKEN);

  @override
  void initState() {
    super.initState();
    _checkForUpdate();
    // if (isUser) {
    //   BiometricManager().isDeviceSupported().then((isSupported) {
    //     if (isSupported) {
    //       print("object");
    //       print("=========================================");
    //       BiometricManager().authenticate(biometricOnly: true).then((result) {
    //         print("biometric result: $result");
    //         if (!result) {
    //           NavigationHelper.navigateTo(AppRoute.LOGIN);
    //           Caching.instance?.clearSecrets();
    //           Caching.instance?.clear();
    //         }
    //       });
    //     }
    //   });
    // }
    if (isUser) {
      FirebaseAuthService().getCurrentUser().then((user) async {
        if (user != null) {
          await FirebaseStoreService().updateData(
            'users',
            user.uid,
            {'token': currentUserToken},
          );
        } else {
          // If no Firebase user, update by backend userId in Firestore
          final userId = await Caching.instance?.readSecret(CachingKey.USER_ID);
          if (userId != null) {
            await FirebaseStoreService().updateData(
              'users',
              userId,
              {'token': currentUserToken},
            );
          }
        }
      }).catchError((e) {
        MyTalker.instance.error("Failed to update user token: $e");
      });
    }
  }

  void _checkForUpdate() {
    if (Platform.isAndroid) {
      InAppUpdate.checkForUpdate().then((info) {
        if (info.updateAvailability == UpdateAvailability.updateAvailable) {
          InAppUpdate.performImmediateUpdate().then(
                (value) {
              Caching.instance?.clear();
              Caching.instance?.clearSecrets();
            },
          ).catchError((e, stackTrace) {
            MyTalker.instance
                .error(e.toString(), error: e, stackTrace: stackTrace);
            return e;
          });
        }
      }).catchError((e, stackTrace) {
        MyTalker.instance.error(e.toString(), error: e, stackTrace: stackTrace);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Platform.isIOS
        ? UpgradeAlert(
      upgrader: Upgrader(
          languageCode: 'ar',
          messages: UpgraderMessages(code: 'ar'),
          minAppVersion: Config.APP_VERSION),
      child: _buildNavBar(context),
    )
        : _buildNavBar(context);
  }

  Widget _buildNavBar(BuildContext context) {
    return BlocProvider(
      create: (context) => NavigationCubit(),
      child: Scaffold(
        body: SafeArea(
          child: BlocBuilder<NavigationCubit, int>(
            builder: (context, currentIndex) {
              return isUser
                  ? AuthorizedViews(currentIndex: currentIndex)
                  : UnAuthorizedViews(currentIndex: currentIndex);
            },
          ),
        ),
        bottomNavigationBar: BlocBuilder<NavigationCubit, int>(
          builder: (context, currentIndex) {
            return isUser
                ? AuthorizedBottomNavBar(currentIndex: currentIndex)
                : UnAuthorizedBottomNavBar(currentIndex: currentIndex);
          },
        ),
        floatingActionButton: currentUserType == AppStrings.admin
            ? FloatingActionButton(
          onPressed: () => NavigationHelper.navigateTo(AppRoute.MEDIA),
          child: const Icon(Icons.add),
        )
            : const SizedBox.shrink(),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        extendBody: true,
      ),
    );
  }
}
