import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/gc_pill_button.dart';

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.imageAsset,
    required this.badgeIcon,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  final String imageAsset;
  final IconData badgeIcon;
  final String eyebrow;
  final String title;
  final String subtitle;
}

/// 00b Onboarding de 3 pasos con ilustraciones 3D propias y SmoothPageIndicator.
class P00OnboardingScreen extends StatefulWidget {
  const P00OnboardingScreen({super.key});

  @override
  State<P00OnboardingScreen> createState() => _P00OnboardingScreenState();
}

class _P00OnboardingScreenState extends State<P00OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  static const _slides = [
    _OnboardingSlide(
      imageAsset: 'assets/images/onboarding_station.jpg',
      badgeIcon: LucideIcons.mapPin,
      eyebrow: 'PASO 1 DE 3 · GEOLOCALIZACIÓN',
      title: 'Ubica la estación PECOX más cercana',
      subtitle:
          'Detecta tu ubicación GPS en tiempo real y consulta el estado operativo de cada máquina inteligente.',
    ),
    _OnboardingSlide(
      imageAsset: 'assets/images/onboarding_pet.jpg',
      badgeIcon: LucideIcons.recycle,
      eyebrow: 'PASO 2 DE 3 · VALIDACIÓN FÍSICA + IA',
      title: 'Deposita botellas PET de 500 ml',
      subtitle:
          'Pre-valida tu envase con visión computacional IA y entrégalo limpio; la estación comprueba su peso real.',
    ),
    _OnboardingSlide(
      imageAsset: 'assets/images/onboarding_rewards.jpg',
      badgeIcon: LucideIcons.gift,
      eyebrow: 'PASO 3 DE 3 · RECOMPENSAS REALES',
      title: 'Escanea tu QR y canjea beneficios',
      subtitle:
          'Presiona "Recibir QR" en la máquina, reclama +50 pts al instante y canjéalos por abarrotes y limpieza.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToLogin() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.p01Login);
  }

  void _next() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeOutCubic,
      );
    } else {
      _goToLogin();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _currentPage == _slides.length - 1;

    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          gradient: AppGradients.ecoWalletGradient,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          LucideIcons.recycle,
                          color: AppColors.white,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Text(
                        'PECOX',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          color: AppColors.emeraldDeep,
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: _goToLogin,
                    child: Text(
                      'Saltar',
                      style: GoogleFonts.inter(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 248,
                          height: 248,
                          decoration: BoxDecoration(
                            color: AppColors.mintSurface,
                            borderRadius: BorderRadius.circular(32),
                            border: Border.all(
                              color: AppColors.borderSage,
                              width: 1.2,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x18006C49),
                                blurRadius: 32,
                                offset: Offset(0, 14),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.asset(
                            slide.imageAsset,
                            fit: BoxFit.cover,
                          ),
                        )
                            .animate(key: ValueKey('img-$index'))
                            .fadeIn(duration: 420.ms)
                            .scale(
                              begin: const Offset(0.92, 0.92),
                              end: const Offset(1.0, 1.0),
                              duration: 420.ms,
                              curve: Curves.easeOutCubic,
                            ),
                        const SizedBox(height: 28),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.pointsCard,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                            border: Border.all(color: AppColors.borderSage),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                slide.badgeIcon,
                                size: 13,
                                color: AppColors.green,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                slide.eyebrow,
                                style: GoogleFonts.inter(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.7,
                                  color: AppColors.green,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          slide.title,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            height: 1.2,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            slide.subtitle,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              height: 1.5,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              SmoothPageIndicator(
                controller: _pageController,
                count: _slides.length,
                effect: const ExpandingDotsEffect(
                  expansionFactor: 3.5,
                  dotHeight: 8,
                  dotWidth: 8,
                  spacing: 6,
                  dotColor: AppColors.border,
                  activeDotColor: AppColors.green,
                ),
                onDotClicked: (index) {
                  _pageController.animateToPage(
                    index,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                  );
                },
              ),
              const SizedBox(height: 22),
              GcPillButton(
                label: isLast ? 'Comenzar ahora' : 'Siguiente',
                icon: isLast ? LucideIcons.sparkles : LucideIcons.arrowRight,
                isPrimary: true,
                onPressed: _next,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
