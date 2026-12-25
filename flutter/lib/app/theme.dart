import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../shared/widgets/motion.dart';

abstract final class AppColors {
  static const ink = Color(0xFF17123A);
  static const muted = Color(0xFF57526F);
  static const line = Color(0xFFDEDCEB);
  static const outline = Color(0xFF87948B);
  static const blue = Color(0xFF1F4BFF);
  static const yellow = Color(0xFFFFD21F);
  static const paleYellow = Color(0xFFFFF3B8);
  static const sky = Color(0xFF7FD6FF);
  static const paleSky = Color(0xFFD9F3FF);
  static const green = Color(0xFF4FE39A);
  static const pink = Color(0xFFFF9CCB);
  static const palePink = Color(0xFFFFE0EF);
  static const orange = Color(0xFFFF8A1F);
  static const success = Color(0xFF007A43);
  static const mapGround = Color(0xFFBFF3CF);
  static const danger = Color(0xFFD01240);
}

abstract final class AppTheme {
  static ThemeData light() => build(
    body: (style) => GoogleFonts.plusJakartaSans(textStyle: style),
    display: (style) => GoogleFonts.baloo2(textStyle: style),
  );

  /// Tema tanpa Google Fonts, dipakai oleh tes agar tidak butuh jaringan.
  static ThemeData offline() =>
      build(body: (style) => style, display: (style) => style);

  static ThemeData build({
    required TextStyle Function(TextStyle) body,
    required TextStyle Function(TextStyle) display,
  }) {
    TextStyle heading(double size, [double height = 1.1]) => display(
      TextStyle(
        fontSize: size,
        height: height,
        fontWeight: FontWeight.w800,
        color: AppColors.ink,
      ),
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.blue,
        primary: AppColors.blue,
        onPrimary: Colors.white,
        error: AppColors.danger,
        surface: Colors.white,
        onSurface: AppColors.ink,
      ),
      scaffoldBackgroundColor: Colors.white,
    );
    TextStyle copy(TextStyle? style, [FontWeight weight = FontWeight.w400]) =>
        body(style!.copyWith(color: AppColors.ink, fontWeight: weight));

    final source = base.textTheme;
    final text = source.copyWith(
      titleLarge: copy(source.titleLarge, FontWeight.w700),
      titleMedium: copy(source.titleMedium, FontWeight.w700),
      titleSmall: copy(source.titleSmall, FontWeight.w600),
      bodyLarge: copy(source.bodyLarge),
      bodyMedium: copy(source.bodyMedium),
      bodySmall: copy(source.bodySmall),
      labelLarge: copy(source.labelLarge, FontWeight.w600),
      labelMedium: copy(source.labelMedium, FontWeight.w600),
      labelSmall: copy(source.labelSmall, FontWeight.w600),
      displayLarge: heading(60, 0.95),
      displayMedium: heading(48),
      headlineLarge: heading(32),
      headlineMedium: heading(28),
      headlineSmall: heading(24),
    );
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    final buttonText = text.titleMedium;
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );

    return base.copyWith(
      textTheme: text,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: buttonShape,
          foregroundBuilder: shrinkWhenPressed,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: buttonShape,
          foregroundBuilder: shrinkWhenPressed,
          foregroundColor: AppColors.ink,
          side: const BorderSide(color: AppColors.outline),
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: buttonShape,
          foregroundBuilder: shrinkWhenPressed,
          foregroundColor: AppColors.ink,
          textStyle: buttonText,
        ),
      ),
      iconButtonTheme: const IconButtonThemeData(
        style: ButtonStyle(foregroundBuilder: shrinkWhenPressed),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: border(AppColors.outline),
        enabledBorder: border(AppColors.outline),
        focusedBorder: border(AppColors.blue, 2),
        errorMaxLines: 3,
      ),
    );
  }
}
