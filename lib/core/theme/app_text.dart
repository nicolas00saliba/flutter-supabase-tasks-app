import 'package:flutter/painting.dart';

import 'app_colors.dart';

abstract final class AppText {
  static const display = TextStyle(
    fontFamily: 'Syne',
    fontWeight: FontWeight.w800,
    fontSize: 30,
    letterSpacing: -0.8,
    color: AppColors.text,
    height: 0.95,
  );

  static const title = TextStyle(
    fontFamily: 'Syne',
    fontWeight: FontWeight.w700,
    fontSize: 22,
    letterSpacing: -0.4,
    color: AppColors.text,
    height: 1.15,
  );

  static const body = TextStyle(
    fontFamily: 'Outfit',
    fontWeight: FontWeight.w400,
    fontSize: 14,
    color: AppColors.muted,
    height: 1.4,
  );

  static const label = TextStyle(
    fontFamily: 'Outfit',
    fontWeight: FontWeight.w600,
    fontSize: 14,
    color: AppColors.text,
    letterSpacing: 0.1,
    height: 1.2,
  );

  static const kicker = TextStyle(
    fontFamily: 'Outfit',
    fontWeight: FontWeight.w600,
    color: AppColors.faint,
    letterSpacing: 1.5,
    fontSize: 11,
    height: 1.2,
  );
}
