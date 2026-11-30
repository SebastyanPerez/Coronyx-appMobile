import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/router/app_routes.dart';
import '../../core/state/pecox_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Encabezado superior moderno de las pantallas PECOX GC con indicador de rol y cierre de sesión.
class GcHeader extends StatelessWidget {
  const GcHeader({
    super.key,
    required this.title,
    this.onBack,
    this.showCatalogButton = true,
  });

  final String title;
  final VoidCallback? onBack;
  final bool showCatalogButton;

  @override
  Widget build(BuildContext context) {
    final state = PecoxScope.of(context);
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(bottom: BorderSide(color: AppColors.borderLight)),
      ),
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              InkWell(
                onTap: () {
                  if (onBack != null) {
                    onBack!();
                  } else if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    Navigator.of(context).pushReplacementNamed(
                      state.isAuthenticated
                          ? state.homeRouteForCurrentRole
                          : AppRoutes.p01Login,
                    );
                  }
                },
                borderRadius: BorderRadius.circular(AppRadii.pill),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.canvasBg,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: const Icon(
                    LucideIcons.chevronLeft,
                    size: 20,
                    color: AppColors.navy,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.headerTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (state.isAuthenticated && state.isTeamRole) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.pointsCard,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    border: Border.all(color: AppColors.borderSage),
                  ),
                  child: Text(
                    state.roleDisplayBadge,
                    style: AppTypography.cardEyebrow.copyWith(fontSize: 10),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () {
                    state.logout();
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRoutes.p01Login,
                      (_) => false,
                    );
                  },
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: AppColors.statusErrorBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      LucideIcons.logOut,
                      size: 17,
                      color: AppColors.statusError,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
