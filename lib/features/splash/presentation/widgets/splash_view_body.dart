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
    with TickerProviderStateMixin {
  late final AnimationController _mainController;
  late final AnimationController _pulseController;
  late final AnimationController _shineController;

  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _rotationAnimation;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _shineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _mainController,
      curve: Curves.easeOut,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.45,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: Curves.elasticOut,
      ),
    );

    _rotationAnimation = Tween<double>(
      begin: -0.08,
      end: 0.0,
    ).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: Curves.easeOutBack,
      ),
    );

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.06,
    ).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    _startSplashAnimation();
  }

  Future<void> _startSplashAnimation() async {
    await _mainController.forward();

    _pulseController.repeat(reverse: true);
    _shineController.repeat();

    await Future.delayed(const Duration(seconds: 4));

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
    _mainController.dispose();
    _pulseController.dispose();
    _shineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: SplashBackgroundPainter(),
            ),
          ),

          Center(
            child: AnimatedBuilder(
              animation: Listenable.merge([
                _mainController,
                _pulseController,
                _shineController,
              ]),
              builder: (context, child) {
                return FadeTransition(
                  opacity: _fadeAnimation,
                  child: Transform.rotate(
                    angle: _rotationAnimation.value,
                    child: Transform.scale(
                      scale: _scaleAnimation.value * _pulseAnimation.value,
                      child: Container(
                        width: 240.w,
                        height: 240.w,
                        padding: EdgeInsets.all(22.w),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.scaffold,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryColor.withOpacity(0.18),
                              blurRadius: 35,
                              spreadRadius: 5,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Image.asset(
                                AppImages.pngs.logoImage,
                                width: 170.w,
                                fit: BoxFit.contain,
                              ),

                              Positioned.fill(
                                child: IgnorePointer(
                                  child: Transform.translate(
                                    offset: Offset(
                                      -260.w + (_shineController.value * 520.w),
                                      0,
                                    ),
                                    child: Transform.rotate(
                                      angle: -0.55,
                                      child: Container(
                                        width: 65.w,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Colors.transparent,
                                              Colors.white.withOpacity(0.0),
                                              Colors.white.withOpacity(0.55),
                                              Colors.white.withOpacity(0.0),
                                              Colors.transparent,
                                            ],
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

        ],
      ),
    );
  }
}

class SplashBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint1 = Paint()
      ..color = AppColors.primaryColor.withOpacity(0.055)
      ..style = PaintingStyle.fill;

    final paint2 = Paint()
      ..color = AppColors.primaryColor.withOpacity(0.035)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(size.width * 0.12, size.height * 0.18),
      90,
      paint1,
    );

    canvas.drawCircle(
      Offset(size.width * 0.88, size.height * 0.82),
      120,
      paint2,
    );

    canvas.drawCircle(
      Offset(size.width * 0.95, size.height * 0.22),
      55,
      paint1,
    );

    canvas.drawCircle(
      Offset(size.width * 0.05, size.height * 0.78),
      70,
      paint2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}