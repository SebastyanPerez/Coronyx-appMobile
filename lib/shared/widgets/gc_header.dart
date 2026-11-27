import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/router/app_routes.dart';
import '../../core/state/pecox_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Encabezado superior estándar de las pantallas PECOX GC con indicador de rol y cierre de sesión.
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
      color: AppColors.header,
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
                borderRadius: BorderRadius.circular(AppRadii.sm),
                child: SizedBox(
                  width: 36,
                  height: 40,
                  child: Center(
                    child: SvgPicture.asset(
                      'assets/icons/icon_back.svg',
                      width: 22,
                      height: 22,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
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
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.mint,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Text(
                    state.roleDisplayBadge,
                    style: AppTypography.cardEyebrow,
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: () {
                    state.logout();
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRoutes.p01Login,
                      (_) => false,
                    );
                  },
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(
                      Icons.logout_rounded,
                      size: 20,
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
