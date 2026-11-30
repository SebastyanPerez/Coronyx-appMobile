import 'dart:ui' show FontFeature;
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';

/// Estilos tipográficos de PECOX (Plus Jakarta Sans para títulos, Inter para cuerpo).
/// Escalados con alto contraste y legibilidad para proyección en auditorio.
abstract final class AppTypography {
  static TextStyle get headerTitle => GoogleFonts.plusJakartaSans(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.25,
        color: AppColors.navy,
      );

  static TextStyle get pageEyebrow => GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.9,
        height: 1.35,
        color: AppColors.green,
      );

  static TextStyle get pageTitle => GoogleFonts.plusJakartaSans(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        height: 1.25,
        color: AppColors.navy,
      );

  static TextStyle get pageSubtitle => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: AppColors.muted,
      );

  static TextStyle get cardEyebrow => GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
        height: 1.35,
        color: AppColors.green,
      );

  static TextStyle get cardTitle => GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        height: 1.35,
        color: AppColors.navy,
      );

  static TextStyle get cardDetail => GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: AppColors.muted,
      );

  static TextStyle get boxTitle => GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: AppColors.green,
      );

  static TextStyle get boxBody => GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: AppColors.muted,
      );

  static TextStyle filterLabel({required bool isSelected}) => GoogleFonts.inter(
        fontSize: 13,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        height: 1.35,
        color: isSelected ? AppColors.white : AppColors.muted,
      );

  static TextStyle buttonLabel({required bool isPrimary}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.1,
        height: 1.2,
        color: isPrimary ? AppColors.white : AppColors.navy,
      );

  static TextStyle get navLabel => GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 1.25,
        color: AppColors.muted,
      );

  static TextStyle numericHero({
    double fontSize = 40,
    Color color = AppColors.white,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.0,
        height: 1.0,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
