import 'package:flutter/painting.dart';

/// Dark canvas with an acid-lime accent. Used directly so the board does not
/// depend on seed-generated Material tones.
abstract final class AppColors {
  static const canvas = Color(0xFF090B10);
  static const column = Color(0xFF121722);
  static const card = Color(0xFF1B2433);
  static const control = Color(0xFF243044);
  static const line = Color(0xFF33445C);
  static const text = Color(0xFFF5F8FC);
  static const muted = Color(0xFFC5D0E0);
  static const faint = Color(0xFF93A1B8);
  static const accent = Color(0xFFD6FF3E);
  static const accentInk = Color(0xFF152000);
  static const rose = Color(0xFFFF5C7A);
  static const amber = Color(0xFFFFB020);
  static const blue = Color(0xFF8AB4FF);
  static const bannerOffline = Color(0xFF2C2414);
  static const bannerError = Color(0xFF2C161C);
  static const glow = Color(0x55D6FF3E);
}
