import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_text.dart';

abstract final class AppTheme {
  static ThemeData dark() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.accent,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.accent,
          onPrimary: AppColors.accentInk,
          secondary: AppColors.blue,
          onSecondary: AppColors.accentInk,
          surface: AppColors.canvas,
          onSurface: AppColors.text,
          error: AppColors.rose,
          onError: AppColors.text,
          outline: AppColors.line,
        );

    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.line),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.canvas,
      fontFamily: 'Outfit',
      splashFactory: InkRipple.splashFactory,
      textTheme: const TextTheme(
        bodyMedium: AppText.body,
        bodyLarge: AppText.body,
        titleMedium: AppText.label,
        titleLarge: AppText.title,
        headlineMedium: AppText.display,
        labelLarge: AppText.label,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.column,
        surfaceTintColor: Color(0x00000000),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.accentInk,
          textStyle: AppText.label.copyWith(fontSize: 15),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          shape: const StadiumBorder(),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.text,
          textStyle: AppText.label,
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: AppColors.control,
        labelStyle: AppText.body.copyWith(color: AppColors.faint),
        hintStyle: AppText.body.copyWith(color: AppColors.faint),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: AppColors.accent, width: 1.4),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
      ),
    );
  }
}
