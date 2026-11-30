import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Tarjeta principal tipo "Billetera Eco" estilo Eco-Fintech con gradiente
/// esmeralda profundo, anillo circular de progreso, contador tabular animado
/// y efecto de brillo sutil.
class PecoxEcoWalletCard extends StatelessWidget {
  const PecoxEcoWalletCard({
    super.key,
    required this.points,
    required this.goalPoints,
    this.rewardLabel = 'próxima recompensa',
    this.streakDays = 0,
    this.onTap,
  });

  final int points;
  final int goalPoints;
  final String rewardLabel;
  final int streakDays;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final remaining = (goalPoints - points).clamp(0, goalPoints);
    final progress =
        goalPoints > 0 ? (points / goalPoints).clamp(0.0, 1.0) : 0.0;
    final pctInt = (progress * 100).round();

    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.ecoWalletGradient,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        boxShadow: AppShadows.heroShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Orbe luminoso decorativo superior derecho
          Positioned(
            top: -42,
            right: -36,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.mintGlow.withValues(alpha: 0.14),
              ),
            ),
          ),
          // Orbe decorativo inferior izquierdo
          Positioned(
            bottom: -55,
            left: -30,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                            border: Border.all(
                              color: AppColors.mintGlow.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                LucideIcons.sparkles,
                                size: 13,
                                color: AppColors.mintGlow,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'BILLETERA ECO',
                                style: GoogleFonts.inter(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.0,
                                  color: AppColors.mintGlow,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        if (streakDays > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x2EF59E0B),
                              borderRadius:
                                  BorderRadius.circular(AppRadii.pill),
                              border: Border.all(
                                color: const Color(0x55FBBF24),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  LucideIcons.flame,
                                  size: 13,
                                  color: Color(0xFFFCD34D),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Racha $streakDays d',
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  TweenAnimationBuilder<int>(
                                    tween: IntTween(begin: 0, end: points),
                                    duration: const Duration(milliseconds: 650),
                                    curve: Curves.easeOutCubic,
                                    builder: (context, value, _) {
                                      return Text(
                                        '$value',
                                        style: AppTypography.numericHero(
                                          fontSize: 44,
                                          color: AppColors.white,
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    'pts',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.mintGlow,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                remaining > 0
                                    ? 'Te faltan $remaining pts para $rewardLabel'
                                    : '¡Meta alcanzada! Canjea tu $rewardLabel',
                                style: GoogleFonts.inter(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.white.withValues(alpha: 0.9),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        CircularPercentIndicator(
                          radius: 34,
                          lineWidth: 6,
                          percent: progress,
                          animation: true,
                          animationDuration: 700,
                          circularStrokeCap: CircularStrokeCap.round,
                          backgroundColor:
                              AppColors.white.withValues(alpha: 0.18),
                          progressColor: AppColors.mintGlow,
                          center: Text(
                            '$pctInt%',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.11),
                        borderRadius: BorderRadius.circular(AppRadii.md),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            LucideIcons.gift,
                            size: 15,
                            color: AppColors.mintGlow,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Explorar catálogo de recompensas disponibles',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                          const Icon(
                            LucideIcons.arrowRight,
                            size: 15,
                            color: AppColors.mintGlow,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate().shimmer(
          delay: 350.ms,
          duration: 1100.ms,
          color: AppColors.white.withValues(alpha: 0.14),
        );
  }
}
