import 'package:flutter/material.dart';
import '../core/caching/caching.dart';

final displayRevision = ValueNotifier<int>(0);
double get textFactor =>
    Caching.instance!.preferences.getDouble('readingSize') ?? 1.0;
bool get reducedMotion => Caching.instance!.readBoolean('reduceMotion');

Widget displayBuilder(BuildContext context, Widget? child) {
  return ValueListenableBuilder<int>(
    valueListenable: displayRevision,
    child: child,
    builder: (context, _, content) {
      final media = MediaQuery.of(context);
      return MediaQuery(
        data: media.copyWith(
          textScaler: textFactor == 1
              ? media.textScaler
              : TextScaler.linear(media.textScaler.scale(16) / 16 * textFactor),
          disableAnimations: media.disableAnimations || reducedMotion,
        ),
        child: content!,
      );
    },
  );
}
