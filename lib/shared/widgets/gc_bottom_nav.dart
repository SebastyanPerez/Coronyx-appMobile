import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/router/app_routes.dart';
import '../../core/state/pecox_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

class _NavItemData {
  const _NavItemData(this.label, this.icon, this.route);

  final String label;
  final IconData icon;
  final String route;
}

/// Barra de navegación inferior unificada para el equipo interno PECOX (SGC).
class GcTeamBottomNav extends StatelessWidget {
  const GcTeamBottomNav({
    super.key,
    required this.currentIndex,
    this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int>? onTap;

  static const _items = [
    _NavItemData('Biblioteca', LucideIcons.bookOpen, AppRoutes.gc01Center),
    _NavItemData('Expertos', LucideIcons.users, AppRoutes.gc04KnowledgeMap),
    _NavItemData('Aportar', LucideIcons.plus, AppRoutes.gc03RegisterExperience),
    _NavItemData('Equipo', LucideIcons.shield, AppRoutes.gc05UsersPermissions),
    _NavItemData(
      'Reportes',
      LucideIcons.chartBar,
      AppRoutes.gc06IndicatorsReports,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
        border: Border(top: BorderSide(color: AppColors.borderLight)),
        boxShadow: AppShadows.navShadow,
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 76,
          child: Row(
            children: List.generate(_items.length, (index) {
              final item = _items[index];
              final isSelected = index == currentIndex;
              final isCenter = index == 2;
              return Expanded(
                child: InkWell(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    if (onTap != null) {
                      onTap!(index);
                      return;
                    }
                    final targetRoute = item.route;
                    final state = PecoxScope.of(context);
                    if (targetRoute == AppRoutes.gc05UsersPermissions &&
                        !state.canManagePermissions) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Acceso restringido a TI: Tu rol (${state.roleDisplayBadge}) no puede administrar permisos.',
                          ),
                        ),
                      );
                      return;
                    }
                    if (isSelected) return;
                    Navigator.of(context).pushReplacementNamed(targetRoute);
                  },
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (isCenter)
                        Container(
                          width: 44,
                          height: 36,
                          decoration: BoxDecoration(
                            gradient: AppGradients.primaryButtonGradient,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x33006C49),
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Icon(
                            item.icon,
                            size: 20,
                            color: AppColors.white,
                          ),
                        )
                      else
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: 44,
                          height: 32,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.pointsCard
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                          child: Icon(
                            item.icon,
                            size: 20,
                            color: isSelected
                                ? AppColors.green
                                : AppColors.grayText,
                          ),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        item.label,
                        style: AppTypography.navLabel.copyWith(
                          color:
                              isSelected ? AppColors.green : AppColors.grayText,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

/// Barra de navegación inferior moderna con Lucide Icons para el flujo ciudadano.
class GcCitizenBottomNav extends StatelessWidget {
  const GcCitizenBottomNav({
    super.key,
    required this.currentIndex,
    this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int>? onTap;

  static const _items = [
    _NavItemData('Inicio', LucideIcons.house, AppRoutes.p09Home),
    _NavItemData('Mapa', LucideIcons.map, AppRoutes.p10Map),
    _NavItemData('Escanear', LucideIcons.scanLine, AppRoutes.p12ScanQr),
    _NavItemData('Premios', LucideIcons.gift, AppRoutes.p19Rewards),
    _NavItemData('Perfil', LucideIcons.user, AppRoutes.p26Profile),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.xl),
        ),
        border: Border(top: BorderSide(color: AppColors.borderLight)),
        boxShadow: AppShadows.navShadow,
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 78,
          child: Row(
            children: List.generate(_items.length, (index) {
              final item = _items[index];
              final isSelected = index == currentIndex;
              final isCenterScan = index == 2;

              void handleTap() {
                HapticFeedback.lightImpact();
                if (onTap != null) {
                  onTap!(index);
                  return;
                }
                if (isSelected) return;
                Navigator.of(context).pushReplacementNamed(item.route);
              }

              if (isCenterScan) {
                return Expanded(
                  child: InkWell(
                    onTap: handleTap,
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 52,
                          height: 42,
                          decoration: BoxDecoration(
                            gradient: AppGradients.ecoWalletGradient,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x40006C49),
                                blurRadius: 14,
                                offset: Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Icon(
                            item.icon,
                            size: 22,
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.label,
                          style: AppTypography.navLabel.copyWith(
                            color: isSelected
                                ? AppColors.green
                                : AppColors.navy,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Expanded(
                child: InkWell(
                  onTap: handleTap,
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        width: 46,
                        height: 32,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.pointsCard
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                        child: Icon(
                          item.icon,
                          size: 20,
                          color: isSelected
                              ? AppColors.green
                              : AppColors.grayText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.label,
                        style: AppTypography.navLabel.copyWith(
                          color: isSelected
                              ? AppColors.green
                              : AppColors.grayText,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
