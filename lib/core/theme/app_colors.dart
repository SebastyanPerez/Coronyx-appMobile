import 'package:material_ui/material_ui.dart';

/// Paleta de colores oficial unificada de PECOX (Eco-Fintech · Auditorio & PWA).
abstract final class AppColors {
  static const Color white = Color(0xFFFFFFFF);
  static const Color header = Color(0xFFF4F7F5);
  static const Color canvasBg = Color(0xFFF4F7F5);
  static const Color soft = Color(0xFFF0F6F3);
  static const Color softAlt = Color(0xFFF4F7F5);
  static const Color lavender = Color(0xFFE6F5EE);
  static const Color border = Color(0xFFD6E2DC);
  static const Color borderSage = Color(0xFFC5D6CD);
  static const Color borderLight = Color(0xFFE3ECE7);
  static const Color mint = Color(0xFFA7F3D0);
  static const Color mintGlow = Color(0xFF6EE7B7);
  static const Color mintSurface = Color(0xFFECFDF5);
  static const Color pointsCard = Color(0xFFDCFCE7);
  static const Color rewardsHero = Color(0xFF34D399);
  static const Color thumbBg = Color(0xFFE6F3EC);
  static const Color lockedBg = Color(0xFFF3F5F4);

  // Esmeralda institucional y profundidad
  static const Color emeraldDeep = Color(0xFF022C22);
  static const Color emeraldRich = Color(0xFF064E3B);
  static const Color green = Color(0xFF006C49);
  static const Color greenLight = Color(0xFF10B981);

  // Tipografía e ink de alto contraste para proyector
  static const Color muted = Color(0xFF475569);
  static const Color grayText = Color(0xFF64748B);
  static const Color navy = Color(0xFF0F172A);
  static const Color ink = Color(0xFF0F172A);

  // Estados semánticos
  static const Color statusActive = Color(0xFF16A34A);
  static const Color statusActiveBg = Color(0x1A16A34A);
  static const Color statusWarning = Color(0xFFD97706);
  static const Color statusWarningBg = Color(0x1AD97706);
  static const Color statusError = Color(0xFFDC2626);
  static const Color statusErrorBg = Color(0x1ADC2626);
  static const Color statusInfo = Color(0xFF0284C7);
  static const Color statusInfoBg = Color(0x1A0284C7);
}

/// Gradientes del sistema de diseño PECOX.
abstract final class AppGradients {
  static const LinearGradient ecoWalletGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.emeraldDeep,
      AppColors.green,
      AppColors.greenLight,
    ],
    stops: [0.0, 0.58, 1.0],
  );

  static const LinearGradient splashDarkGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF022C22),
      Color(0xFF054B37),
      Color(0xFF006C49),
    ],
  );

  static const LinearGradient mintSurfaceGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFECFDF5),
      Color(0xFFF7FCFA),
    ],
  );

  static const LinearGradient primaryButtonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      AppColors.green,
      Color(0xFF059669),
    ],
  );
}

/// Sombras suaves multicapa del sistema de diseño PECOX.
abstract final class AppShadows {
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x0B0F172A),
      blurRadius: 20,
      offset: Offset(0, 6),
    ),
    BoxShadow(
      color: Color(0x060F172A),
      blurRadius: 4,
      offset: Offset(0, 1),
    ),
  ];

  static const List<BoxShadow> heroShadow = [
    BoxShadow(
      color: Color(0x2E006C49),
      blurRadius: 28,
      offset: Offset(0, 14),
    ),
  ];

  static const List<BoxShadow> navShadow = [
    BoxShadow(
      color: Color(0x140F172A),
      blurRadius: 24,
      offset: Offset(0, -6),
    ),
  ];
}

/// Radios de borde consistentes del sistema de diseño PECOX.
abstract final class AppRadii {
  static const double sm = 10.0;
  static const double md = 14.0;
  static const double lg = 18.0;
  static const double xl = 24.0;
  static const double pill = 999.0;
}
