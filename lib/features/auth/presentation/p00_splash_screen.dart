import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';

/// 00 Pantalla Splash animada de marca PECOX (Diseño Auditorio Eco-Fintech).
class P00SplashScreen extends StatefulWidget {
  const P00SplashScreen({super.key});

  @override
  State<P00SplashScreen> createState() => _P00SplashScreenState();
}

class _P00SplashScreenState extends State<P00SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2100), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(AppRoutes.onboarding);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppGradients.splashDarkGradient,
        ),
        child: Stack(
          children: [
            // Halo ambiental superior
            Positioned(
              top: -90,
              right: -70,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.mintGlow.withValues(alpha: 0.12),
                ),
              ),
            ),
            // Halo ambiental inferior
            Positioned(
              bottom: -100,
              left: -80,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.greenLight.withValues(alpha: 0.14),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  const Spacer(),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 112,
                          height: 112,
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.10),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.mintGlow.withValues(alpha: 0.45),
                              width: 1.8,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    AppColors.mintGlow.withValues(alpha: 0.22),
                                blurRadius: 36,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(14),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: AppGradients.primaryButtonGradient,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.white.withValues(alpha: 0.25),
                              ),
                            ),
                            child: const Icon(
                              LucideIcons.recycle,
                              size: 46,
                              color: AppColors.white,
                            ),
                          ),
                        )
                            .animate()
                            .scale(
                              begin: const Offset(0.76, 0.76),
                              end: const Offset(1.0, 1.0),
                              duration: 700.ms,
                              curve: Curves.easeOutBack,
                            )
                            .fadeIn(duration: 500.ms),
                        const SizedBox(height: 26),
                        Text(
                          'PECOX',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 42,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2.2,
                            color: AppColors.white,
                          ),
                        )
                            .animate()
                            .fadeIn(delay: 200.ms, duration: 500.ms)
                            .slideY(begin: 0.18, end: 0, curve: Curves.easeOut),
                        const SizedBox(height: 8),
                        Text(
                          'Estaciones Inteligentes de Reciclaje',
                          style: GoogleFonts.inter(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.mintGlow,
                          ),
                        ).animate().fadeIn(delay: 350.ms, duration: 500.ms),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                          border: Border.all(
                            color: AppColors.white.withValues(alpha: 0.16),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              LucideIcons.sparkles,
                              size: 14,
                              color: AppColors.mintGlow,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'PET 500 ml · Visión IA · Puntos reales',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.white.withValues(alpha: 0.92),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: AppColors.mintGlow.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ).animate().fadeIn(delay: 450.ms, duration: 450.ms),
                  const SizedBox(height: 36),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
