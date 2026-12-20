import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

import '../cubit/navigation_cubit.dart';

class FayoumaBottomBar extends StatelessWidget {
  const FayoumaBottomBar({super.key, required this.currentIndex});
  final int currentIndex;

  static const _items = [
    (IconsaxPlusLinear.home_2, 'Home', 'الرئيسية'),
    (IconsaxPlusLinear.search_normal_1, 'Explore', 'استكشف'),
    (IconsaxPlusLinear.calendar_1, 'Planner', 'المخطط'),
    (IconsaxPlusLinear.heart, 'Favorites', 'المفضلة'),
    (Icons.confirmation_number_outlined, 'Bookings', 'حجوزاتي'),
  ];

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    return CustomPaint(
      painter: _WavePainter(bottom),
      child: Padding(
        padding: EdgeInsets.fromLTRB(8, 27, 8, bottom + 5),
        child: Row(
          children: [
            for (int i = 0; i < _items.length; i++)
              Expanded(
                child: _Destination(
                  icon: _items[i].$1,
                  label: ar ? _items[i].$3 : _items[i].$2,
                  selected: i == currentIndex,
                  onTap: () => context.read<NavigationCubit>().updateIndex(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Destination extends StatelessWidget {
  const _Destination({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? const Color(0xffffac32) : Colors.white;
    return Semantics(
      selected: selected,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          heightFactor: 1,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 56,
            height: 57,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? const Color(0x24d9a15d) : Colors.transparent,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedScale(
                  scale: selected ? 1.13 : 1,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(icon == IconsaxPlusLinear.home_2
                      ? (selected ? Icons.home_rounded : Icons.home_outlined)
                      : icon, color: color, size: 22),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      height: 1.35,
                      fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  const _WavePainter(this.bottom);
  final double bottom;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final bounds = Offset.zero & size;
    Path wave(double edge, double valley) => Path()
      ..moveTo(0, 14 + edge)
      ..cubicTo(.17 * w, -26 + edge, .28 * w, 27 + valley, .48 * w, 27 + valley)
      ..cubicTo(.66 * w, 27 + valley, .76 * w, -11 + edge, w, 30 + edge)
      ..lineTo(w, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      wave(0, 0),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xffeda73a), Color(0xffc77400), Color(0xffefac43)],
        ).createShader(bounds),
    );
    canvas.drawPath(wave(5, 1.5), Paint()..color = const Color(0xfffffbf4));
    canvas.drawPath(
      wave(7, 3),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff003c42), Color(0xff00282f)],
        ).createShader(bounds),
    );
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) => oldDelegate.bottom != bottom;
}
