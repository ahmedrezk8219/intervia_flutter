import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const ink = Color(0xFF0E0F13);
  static const green = Color(0xFF4F7F65);
  static const greenSoft = Color(0xFFD4F0E0);
  static const purpleSoft = Color(0xFFEADDF5);
  static const bg = Color(0xFFF1F1F0);
  static const bgTint = Color(0xFFE8F3EA);
  static const grey = Color(0xFF7A7A7A);
  static const navIdle = Color(0xFFDCDDD8);
  static const fieldFill = Color(0xFFF9F9F7);
}

/// Headings: Outfit · Body: Ubuntu · Sub-titles on auth screens: Poppins
class AppText {
  static TextStyle heading(double size, {Color color = AppColors.ink, FontWeight w = FontWeight.w600}) =>
      GoogleFonts.outfit(fontSize: size, fontWeight: w, color: color, height: 1.2);
  static TextStyle body(double size, {Color color = AppColors.ink, FontWeight w = FontWeight.w400}) =>
      GoogleFonts.ubuntu(fontSize: size, fontWeight: w, color: color, height: 1.3);
  static TextStyle sub(double size, {Color color = AppColors.grey}) =>
      GoogleFonts.poppins(fontSize: size, color: color, height: 1.35);
}

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.green),
      textTheme: GoogleFonts.ubuntuTextTheme(),
    );
