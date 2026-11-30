import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Tarjeta PECOX elevada para fichas, lecciones, pendientes y responsables SGC.
class GcKnowledgeCard extends StatelessWidget {
  const GcKnowledgeCard({
    super.key,
    required this.tipo,
    required this.titulo,
    required this.detalle,
    this.iconAsset = 'assets/icons/icon_book.svg',
    this.iconData,
    this.onTap,
  });

  final String tipo;
  final String titulo;
  final String detalle;
  final String iconAsset;
  final IconData? iconData;
  final VoidCallback? onTap;

  IconData _resolveIcon() {
    if (iconData != null) return iconData!;
    if (iconAsset.contains('shield')) return LucideIcons.shield;
    if (iconAsset.contains('people')) return LucideIcons.users;
    if (iconAsset.contains('chart')) return LucideIcons.chartBar;
    if (iconAsset.contains('plus')) return LucideIcons.plus;
    return LucideIcons.bookOpen;
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadii.lg);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: radius,
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppShadows.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.mintSurface,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Icon(
                    _resolveIcon(),
                    size: 20,
                    color: AppColors.green,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(tipo, style: AppTypography.cardEyebrow),
                      const SizedBox(height: 3),
                      Text(titulo, style: AppTypography.cardTitle),
                      const SizedBox(height: 4),
                      Text(detalle, style: AppTypography.cardDetail),
                    ],
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: 8),
                  const Icon(
                    LucideIcons.chevronRight,
                    size: 18,
                    color: AppColors.grayText,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
