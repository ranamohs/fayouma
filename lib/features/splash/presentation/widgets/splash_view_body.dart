import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fayouma/core/caching/caching.dart';

import '../../../../core/navigation/navigation.dart';
import '../../../../core/resources/app_colors.dart';
import '../../../../core/resources/images.dart';

class SplashViewBody extends StatefulWidget {
  const SplashViewBody({super.key});

  @override
  State<SplashViewBody> createState() => _SplashViewBodyState();
}

class _SplashViewBodyState extends State<SplashViewBody>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );

    _startSplashAnimation();
  }

  Future<void> _startSplashAnimation() async {
    await _controller.forward();

    await Future.delayed(const Duration(seconds: 5));

    if (!mounted) return;

    final isLogin =
        Caching.instance?.readBoolean(CachingKey.IS_LOGIN) ?? false;

    if (isLogin) {
      NavigationHelper.navigateTo(AppRoute.BOTTOM_NAV_BAR, clean: true);
    } else {
      NavigationHelper.navigateTo(AppRoute.ON_BOARDING, clean: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              AppImages.pngs.splashImage,
              fit: BoxFit.cover,
            ),
          ),
          Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Image.asset(
                  AppImages.pngs.logo,
                  width: 250.w,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
