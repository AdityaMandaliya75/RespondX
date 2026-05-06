import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/incident.dart';

class AppTheme {
  // ─── Color Palette ─────────────────────────────────────────────────────────

  static const Color scaffoldDark = Color(0xFF0A0E21);
  static const Color surfaceDark = Color(0xFF1A1F38);
  static const Color cardDark = Color(0xFF1E2445);
  static const Color cardDarkAlt = Color(0xFF252B50);

  static const Color accentBlue = Color(0xFF4C7CF5);
  static const Color accentCyan = Color(0xFF00D9FF);
  static const Color accentPurple = Color(0xFF9C6AFF);

  static const Color textPrimary = Color(0xFFF1F3F8);
  static const Color textSecondary = Color(0xFF8892B0);
  static const Color textMuted = Color(0xFF545E80);

  // Priority Colors
  static const Color criticalRed = Color(0xFFFF3B5C);
  static const Color highOrange = Color(0xFFFF8C42);
  static const Color mediumYellow = Color(0xFFFFD166);
  static const Color lowGreen = Color(0xFF06D6A0);

  // Status Colors
  static const Color statusReported = Color(0xFFFF8C42);
  static const Color statusInProgress = Color(0xFF4C7CF5);
  static const Color statusResolved = Color(0xFF06D6A0);

  // ─── Priority Helpers ──────────────────────────────────────────────────────

  static Color priorityColor(IncidentPriority priority) {
    switch (priority) {
      case IncidentPriority.critical:
        return criticalRed;
      case IncidentPriority.high:
        return highOrange;
      case IncidentPriority.medium:
        return mediumYellow;
      case IncidentPriority.low:
        return lowGreen;
    }
  }

  static Color statusColor(IncidentStatus status) {
    switch (status) {
      case IncidentStatus.reported:
        return statusReported;
      case IncidentStatus.inProgress:
        return statusInProgress;
      case IncidentStatus.resolved:
        return statusResolved;
    }
  }

  static IconData statusIcon(IncidentStatus status) {
    switch (status) {
      case IncidentStatus.reported:
        return Icons.flag_rounded;
      case IncidentStatus.inProgress:
        return Icons.sync_rounded;
      case IncidentStatus.resolved:
        return Icons.check_circle_rounded;
    }
  }

  static IconData categoryIcon(IncidentCategory category) {
    switch (category) {
      case IncidentCategory.medical:
        return Icons.local_hospital_rounded;
      case IncidentCategory.fire:
        return Icons.local_fire_department_rounded;
      case IncidentCategory.security:
        return Icons.shield_rounded;
      case IncidentCategory.naturalDisaster:
        return Icons.thunderstorm_rounded;
      case IncidentCategory.accident:
        return Icons.car_crash_rounded;
      case IncidentCategory.infrastructure:
        return Icons.construction_rounded;
      case IncidentCategory.other:
        return Icons.report_rounded;
    }
  }

  // ─── Gradients ─────────────────────────────────────────────────────────────

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [accentBlue, accentPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient criticalGradient = LinearGradient(
    colors: [Color(0xFFFF3B5C), Color(0xFFFF6B81)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cyanGradient = LinearGradient(
    colors: [accentCyan, accentBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ─── Theme Data ────────────────────────────────────────────────────────────

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: scaffoldDark,
      colorScheme: const ColorScheme.dark(
        primary: accentBlue,
        secondary: accentPurple,
        surface: surfaceDark,
        error: criticalRed,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).apply(
        bodyColor: textPrimary,
        displayColor: textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
        iconTheme: const IconThemeData(color: textPrimary),
      ),
      cardTheme: CardThemeData(
        color: cardDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: textMuted.withValues(alpha: 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: accentBlue, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: criticalRed),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        hintStyle: const TextStyle(color: textMuted),
        labelStyle: const TextStyle(color: textSecondary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentBlue,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: accentBlue,
        foregroundColor: Colors.white,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: cardDarkAlt,
        contentTextStyle: GoogleFonts.inter(color: textPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surfaceDark,
        selectedItemColor: accentBlue,
        unselectedItemColor: textMuted,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: cardDark,
        selectedColor: accentBlue,
        labelStyle: GoogleFonts.inter(fontSize: 13, color: textPrimary),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
