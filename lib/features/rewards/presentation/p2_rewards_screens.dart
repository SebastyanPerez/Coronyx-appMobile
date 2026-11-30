import 'dart:math' as math;
import 'package:confetti/confetti.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/state/pecox_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/gc_bottom_nav.dart';
import '../../../shared/widgets/gc_pill_button.dart';
import '../../../shared/widgets/p2_common_widgets.dart';
import '../../../shared/widgets/pecox_boarding_pass_coupon.dart';
import '../../../shared/widgets/pecox_empty_state.dart';
import '../../../shared/widgets/pecox_feedback.dart';
import '../../../shared/widgets/pecox_shimmer_card.dart';
import '../../../shared/widgets/pecox_status_badge.dart';
import '../../../shared/widgets/pecox_surface_card.dart';

class _RewardItem {
  const _RewardItem({
    required this.id,
    required this.title,
    required this.category,
    required this.cost,
    required this.icon,
    required this.imageAsset,
    this.isLocked = false,
  });

  final String id;
  final String title;
  final String category;
  final int cost;
  final IconData icon;
  final String imageAsset;
  final bool isLocked;
}

const _rewardsCatalog = [
  _RewardItem(
    id: 'detergente',
    title: 'Detergente Multiusos',
    category: 'Limpieza',
    cost: 80,
    icon: LucideIcons.sparkles,
    imageAsset: 'assets/images/reward_detergente.jpg',
  ),
  _RewardItem(
    id: 'arroz',
    title: 'Pack de arroz y menestras',
    category: 'Abarrotes',
    cost: 150,
    icon: LucideIcons.shoppingBag,
    imageAsset: 'assets/images/reward_arroz.jpg',
  ),
  _RewardItem(
    id: 'canasta',
    title: 'Canasta básica familiar',
    category: 'Abarrotes',
    cost: 500,
    icon: LucideIcons.package,
    imageAsset: 'assets/images/reward_canasta.jpg',
    isLocked: true,
  ),
  _RewardItem(
    id: 'aceite',
    title: 'Aceite de cocina 1L',
    category: 'Abarrotes',
    cost: 120,
    icon: LucideIcons.gift,
    imageAsset: 'assets/images/reward_aceite.jpg',
  ),
];

String _resolveRewardImageAsset(String title) {
  final lower = title.toLowerCase();
  if (lower.contains('aceite')) return 'assets/images/reward_aceite.jpg';
  if (lower.contains('arroz') || lower.contains('menestra')) {
    return 'assets/images/reward_arroz.jpg';
  }
  if (lower.contains('canasta')) return 'assets/images/reward_canasta.jpg';
  return 'assets/images/reward_detergente.jpg';
}

void _showInsufficientBalanceSheet(BuildContext context, int missingPoints) {
  PecoxFeedback.showSheet<void>(
    context: context,
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: const BoxDecoration(
            color: AppColors.statusWarningBg,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.lock_outline_rounded,
            size: 30,
            color: AppColors.statusWarning,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Aún te faltan $missingPoints pts',
          textAlign: TextAlign.center,
          style: GoogleFonts.montserrat(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Deposita botellas PET de 500 ml en la estación inteligente PECOX para alcanzar esta recompensa.',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(fontSize: 13, color: AppColors.muted),
        ),
        const SizedBox(height: 22),
        GcPillButton(
          label: 'Buscar estación cercana',
          isPrimary: true,
          onPressed: () {
            Navigator.of(ctx).pop();
            Navigator.of(context).pushReplacementNamed(AppRoutes.p10Map);
          },
        ),
        const SizedBox(height: 10),
        GcPillButton(
          label: 'Seguir viendo premios',
          onPressed: () => Navigator.of(ctx).pop(),
        ),
      ],
    ),
  );
}

void _showConfirmRedeemSheet(BuildContext context) {
  final state = PecoxScope.of(context);
  final after = (state.pointsBalance - state.selectedRewardCost).clamp(0, 99999);
  PecoxFeedback.showSheet<void>(
    context: context,
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: const BoxDecoration(
            color: AppColors.pointsCard,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.card_giftcard_rounded,
            size: 30,
            color: AppColors.green,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          '¿Confirmas el canje?',
          textAlign: TextAlign.center,
          style: GoogleFonts.montserrat(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Canjearás ${state.selectedRewardTitle} por ${state.selectedRewardCost} puntos. Tu nuevo saldo será de $after puntos.',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(fontSize: 13, color: AppColors.muted),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: GcPillButton(
                label: 'Cancelar',
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GcPillButton(
                label: 'Confirmar',
                isPrimary: true,
                onPressed: () {
                  Navigator.of(ctx).pop();
                  state.confirmSelectedRedemption();
                  Navigator.of(context).pushNamed(AppRoutes.p22ProcessingRedeem);
                },
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

/// 19 Recompensas mejoradas (888:592)
class P19RewardsScreen extends StatefulWidget {
  const P19RewardsScreen({super.key});

  @override
  State<P19RewardsScreen> createState() => _P19RewardsScreenState();
}

class _P19RewardsScreenState extends State<P19RewardsScreen> {
  int _filterIndex = 0;
  bool _isRefreshing = false;

  static const _categories = ['Todos', 'Abarrotes', 'Limpieza', 'Otros'];

  Future<void> _handleRefresh() async {
    setState(() => _isRefreshing = true);
    await Future.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    setState(() => _isRefreshing = false);
  }

  List<_RewardItem> get _filteredRewards {
    if (_filterIndex == 0) return _rewardsCatalog;
    final selected = _categories[_filterIndex];
    return _rewardsCatalog.where((r) => r.category == selected).toList();
  }

  @override
  Widget build(BuildContext context) {
    final state = PecoxScope.of(context);
    final items = _filteredRewards;

    return Scaffold(
      backgroundColor: AppColors.softAlt,
      body: Column(
        children: [
          P2Header(
            title: 'Recompensas',
            trailing: InkWell(
              onTap: () => Navigator.of(context).pushNamed(
                AppRoutes.p25MyRedemptions,
              ),
              borderRadius: BorderRadius.circular(AppRadii.pill),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.pointsCard,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.confirmation_number_rounded,
                      size: 14,
                      color: AppColors.green,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Mis canjes',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.green,
              onRefresh: _handleRefresh,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PecoxSurfaceCard(
                    gradient: AppGradients.ecoWalletGradient,
                    borderColor: null,
                    borderRadius: AppRadii.xl,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 20,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'PUNTOS DISPONIBLES',
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.7,
                                  color: AppColors.mint,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TweenAnimationBuilder<int>(
                                tween: IntTween(
                                  begin: 0,
                                  end: state.pointsBalance,
                                ),
                                duration: const Duration(milliseconds: 550),
                                builder: (context, value, _) {
                                  return Text(
                                    '$value pts',
                                    style: GoogleFonts.montserrat(
                                      fontSize: 34,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.white,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(AppRadii.lg),
                          ),
                          child: const Icon(
                            Icons.card_giftcard_rounded,
                            color: AppColors.mint,
                            size: 28,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  P2FilterChips(
                    labels: _categories,
                    selectedIndex: _filterIndex,
                    onSelected: (i) {
                      HapticFeedback.selectionClick();
                      setState(() => _filterIndex = i);
                    },
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'PREMIOS DISPONIBLES',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_isRefreshing)
                    const Column(
                      children: [
                        PecoxShimmerCard(),
                        SizedBox(height: 10),
                        PecoxShimmerCard(),
                        SizedBox(height: 10),
                        PecoxShimmerCard(),
                      ],
                    )
                  else if (items.isEmpty)
                    PecoxEmptyState(
                      icon: Icons.card_giftcard_rounded,
                      title: 'Sin premios en esta categoría',
                      subtitle:
                          'Pronto agregaremos más beneficios en ${_categories[_filterIndex]}.',
                      actionLabel: 'Ver todos los premios',
                      onAction: () => setState(() => _filterIndex = 0),
                    )
                  else
                    ...List.generate(items.length, (index) {
                      final item = items[index];
                      final locked = state.pointsBalance < item.cost;
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: index == items.length - 1 ? 0 : 10,
                        ),
                        child: _RewardItemCard(
                          item: item,
                          currentBalance: state.pointsBalance,
                          onTap: () {
                            if (locked) {
                              _showInsufficientBalanceSheet(
                                context,
                                (item.cost - state.pointsBalance)
                                    .clamp(0, item.cost),
                              );
                            } else {
                              state.selectReward(
                                title: item.title,
                                cost: item.cost,
                              );
                              Navigator.of(context).pushNamed(
                                AppRoutes.p20RewardDetail,
                              );
                            }
                          },
                        ),
                      );
                    }),
                ],
              ),
            ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const GcCitizenBottomNav(currentIndex: 3),
    );
  }
}

class _RewardItemCard extends StatelessWidget {
  const _RewardItemCard({
    required this.item,
    required this.currentBalance,
    required this.onTap,
  });

  final _RewardItem item;
  final int currentBalance;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isLocked = currentBalance < item.cost;
    final progress = (currentBalance / item.cost).clamp(0.0, 1.0);
    return PecoxSurfaceCard(
      onTap: onTap,
      backgroundColor: isLocked ? AppColors.lockedBg : AppColors.white,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Hero(
            tag: 'reward-hero-${item.id}',
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.mintSurface,
                borderRadius: BorderRadius.circular(AppRadii.md),
                border: Border.all(color: AppColors.borderLight),
              ),
              clipBehavior: Clip.antiAlias,
              child: ColorFiltered(
                colorFilter: isLocked
                    ? const ColorFilter.mode(
                        Color(0x6694A3B8),
                        BlendMode.saturation,
                      )
                    : const ColorFilter.mode(
                        Colors.transparent,
                        BlendMode.multiply,
                      ),
                child: Image.asset(
                  item.imageAsset,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.category.toUpperCase(),
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: isLocked ? AppColors.grayText : AppColors.green,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isLocked ? AppColors.muted : AppColors.navy,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isLocked
                      ? '${item.cost} pts · Te faltan ${item.cost - currentBalance} pts'
                      : '${item.cost} pts · Disponible ahora',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.grayText,
                  ),
                ),
                if (isLocked) ...[
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 5,
                      backgroundColor: AppColors.borderLight,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.greenLight,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: isLocked ? null : AppGradients.primaryButtonGradient,
              color: isLocked ? AppColors.white : null,
              border: isLocked ? Border.all(color: AppColors.border) : null,
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
            child: Text(
              isLocked ? 'Meta' : 'Canjear',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isLocked ? AppColors.grayText : AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 20 Detalle del premio (888:653)
class P20RewardDetailScreen extends StatelessWidget {
  const P20RewardDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = PecoxScope.of(context);
    final after =
        (state.pointsBalance - state.selectedRewardCost).clamp(0, 99999);
    final imageAsset = _resolveRewardImageAsset(state.selectedRewardTitle);
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      body: Column(
        children: [
          const P2Header(title: 'Detalle del premio'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    height: 220,
                    decoration: BoxDecoration(
                      color: AppColors.mintSurface,
                      borderRadius: BorderRadius.circular(AppRadii.xl),
                      border: Border.all(color: AppColors.borderSage),
                      boxShadow: AppShadows.cardShadow,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.asset(
                      imageAsset,
                      fit: BoxFit.contain,
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 380.ms)
                      .scale(begin: const Offset(0.95, 0.95)),
                  const SizedBox(height: 20),
                  const PecoxStatusBadge.active('Disponible para canje'),
                  const SizedBox(height: 12),
                  Text(
                    state.selectedRewardTitle,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.montserrat(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Beneficio oficial de la red PECOX. Canje válido presentando tu código digital en establecimientos afiliados.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      height: 1.45,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 22),
                  PecoxSurfaceCard(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Costo del canje',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: AppColors.muted,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${state.selectedRewardCost} pts',
                                style: GoogleFonts.montserrat(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.green,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 36,
                          color: AppColors.borderLight,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Saldo después',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: AppColors.muted,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$after pts',
                                style: GoogleFonts.montserrat(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.navy,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  GcPillButton(
                    label: 'Canjear premio',
                    isPrimary: true,
                    onPressed: () => _showConfirmRedeemSheet(context),
                  ),
                  const SizedBox(height: 12),
                  GcPillButton(
                    label: 'Ver condiciones',
                    onPressed: () => PecoxFeedback.showInfo(
                      context,
                      'Válido presentando el código en tienda afiliada.',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 21 Confirmar canje (888:671)
class P21ConfirmRedeemScreen extends StatelessWidget {
  const P21ConfirmRedeemScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softAlt,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: PecoxSurfaceCard(
              borderRadius: AppRadii.xl,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: const BoxDecoration(
                      color: AppColors.pointsCard,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.card_giftcard_rounded,
                      size: 30,
                      color: AppColors.green,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '¿Confirmas el canje?',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.montserrat(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Canjearás Detergente Multiusos por 80 puntos. Tu saldo final será de 120 puntos.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: GcPillButton(
                          label: 'Cancelar',
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: GcPillButton(
                          label: 'Confirmar',
                          isPrimary: true,
                          onPressed: () => Navigator.of(context).pushNamed(
                            AppRoutes.p22ProcessingRedeem,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 22 Procesando canje (888:682)
class P22ProcessingRedeemScreen extends StatefulWidget {
  const P22ProcessingRedeemScreen({super.key});

  @override
  State<P22ProcessingRedeemScreen> createState() =>
      _P22ProcessingRedeemScreenState();
}

class _P22ProcessingRedeemScreenState extends State<P22ProcessingRedeemScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1300), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(AppRoutes.p23RedeemSuccess);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softAlt,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Center(
            child: PecoxSurfaceCard(
              borderRadius: AppRadii.xl,
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: const BoxDecoration(
                      color: AppColors.pointsCard,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(18),
                    child: const CircularProgressIndicator(
                      strokeWidth: 3.5,
                      color: AppColors.green,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Procesando tu canje',
                    style: GoogleFonts.montserrat(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Reservando Detergente Multiusos (80 pts) y generando tu comprobante...',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 23 Canje realizado (888:689)
class P23RedeemSuccessScreen extends StatefulWidget {
  const P23RedeemSuccessScreen({super.key});

  @override
  State<P23RedeemSuccessScreen> createState() => _P23RedeemSuccessScreenState();
}

class _P23RedeemSuccessScreenState extends State<P23RedeemSuccessScreen> {
  late final ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    HapticFeedback.mediumImpact();
    _confettiController = ConfettiController(
      duration: const Duration(milliseconds: 1800),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _confettiController.play();
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = PecoxScope.of(context);
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
              child: Column(
                children: [
                  Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      gradient: AppGradients.ecoWalletGradient,
                      shape: BoxShape.circle,
                      boxShadow: AppShadows.heroShadow,
                    ),
                    child: const Icon(
                      LucideIcons.check,
                      size: 40,
                      color: AppColors.white,
                    ),
                  )
                      .animate()
                      .scale(
                        begin: const Offset(0.65, 0.65),
                        end: const Offset(1.0, 1.0),
                        duration: 480.ms,
                        curve: Curves.easeOutBack,
                      )
                      .fadeIn(duration: 320.ms),
                  const SizedBox(height: 16),
                  Text(
                    '¡Canje realizado!',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Presenta este cupón digital en el establecimiento afiliado.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13.5,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 20),
                  PecoxBoardingPassCoupon(
                    code: state.lastRedemptionCode,
                    rewardTitle: state.selectedRewardTitle,
                  )
                      .animate()
                      .fadeIn(delay: 120.ms, duration: 400.ms)
                      .slideY(begin: 0.06, end: 0, curve: Curves.easeOutCubic),
                  const SizedBox(height: 18),
                  Text(
                    'Nuevo saldo disponible: ${state.pointsBalance} pts',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 22),
                  GcPillButton(
                    label: 'Ver mis canjes',
                    icon: LucideIcons.ticket,
                    isPrimary: true,
                    onPressed: () =>
                        Navigator.of(context).pushReplacementNamed(
                      AppRoutes.p25MyRedemptions,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GcPillButton(
                    label: 'Volver a recompensas',
                    icon: LucideIcons.gift,
                    onPressed: () =>
                        Navigator.of(context).pushReplacementNamed(
                      AppRoutes.p19Rewards,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: math.pi / 2,
              blastDirectionality: BlastDirectionality.explosive,
              emissionFrequency: 0.06,
              numberOfParticles: 24,
              maxBlastForce: 26,
              minBlastForce: 10,
              gravity: 0.28,
              colors: const [
                AppColors.green,
                AppColors.greenLight,
                AppColors.mintGlow,
                Color(0xFFF59E0B),
                AppColors.white,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 24 Saldo insuficiente (888:703)
class P24InsufficientBalanceScreen extends StatelessWidget {
  const P24InsufficientBalanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softAlt,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: PecoxSurfaceCard(
              borderRadius: AppRadii.xl,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: const BoxDecoration(
                      color: AppColors.statusWarningBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.lock_outline_rounded,
                      size: 30,
                      color: AppColors.statusWarning,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Aún no tienes puntos suficientes',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.montserrat(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Te faltan 300 puntos para canjear la Canasta básica familiar. Sigue reciclando botellas PET para alcanzar la meta.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 24),
                  GcPillButton(
                    label: 'Buscar punto cercano',
                    isPrimary: true,
                    onPressed: () => Navigator.of(context).pushReplacementNamed(
                      AppRoutes.p10Map,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GcPillButton(
                    label: 'Volver a premios',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 25 Mis canjes (888:714)
class P25MyRedemptionsScreen extends StatefulWidget {
  const P25MyRedemptionsScreen({super.key});

  @override
  State<P25MyRedemptionsScreen> createState() => _P25MyRedemptionsScreenState();
}

class _P25MyRedemptionsScreenState extends State<P25MyRedemptionsScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final state = PecoxScope.of(context);
    final visible =
        state.redemptions.where((r) => r.tabIndex == _tabIndex).toList();

    return Scaffold(
      backgroundColor: AppColors.softAlt,
      body: Column(
        children: [
          const P2Header(title: 'Mis canjes'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  P2FilterChips(
                    labels: const ['Activos', 'Utilizados', 'Vencidos'],
                    selectedIndex: _tabIndex,
                    onSelected: (i) {
                      HapticFeedback.selectionClick();
                      setState(() => _tabIndex = i);
                    },
                  ),
                  const SizedBox(height: 16),
                  if (visible.isEmpty)
                    PecoxEmptyState(
                      icon: Icons.confirmation_number_outlined,
                      title: 'No tienes canjes vencidos',
                      subtitle:
                          'Todos tus cupones han sido aprovechados a tiempo. Sigue sumando puntos en la estación.',
                      actionLabel: 'Explorar recompensas',
                      onAction: () => Navigator.of(context).pushReplacementNamed(
                        AppRoutes.p19Rewards,
                      ),
                    )
                  else ...[
                    ...List.generate(visible.length, (index) {
                      final r = visible[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _RedemptionHistoryCard(data: r),
                      );
                    }),
                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        'Presenta el código o QR en el establecimiento afiliado.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const GcCitizenBottomNav(currentIndex: 3),
    );
  }
}

class _RedemptionHistoryCard extends StatelessWidget {
  const _RedemptionHistoryCard({required this.data});

  final PecoxRedemptionItem data;

  @override
  Widget build(BuildContext context) {
    final isActive = data.tabIndex == 0;
    return PecoxSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  data.title,
                  style: GoogleFonts.montserrat(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
              ),
              isActive
                  ? const PecoxStatusBadge.active('DISPONIBLE')
                  : const PecoxStatusBadge(
                      label: 'UTILIZADO',
                      tone: PecoxStatusTone.neutral,
                    ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Código: ${data.code} · ${data.points} pts',
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.green,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            data.dateText,
            style: GoogleFonts.inter(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
