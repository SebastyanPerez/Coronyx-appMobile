import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Botón píldora premium de PECOX con gradiente esmeralda opcional, ícono Lucide
/// y respuesta táctil animada.
class GcPillButton extends StatefulWidget {
  const GcPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isPrimary = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isPrimary;
  final IconData? icon;

  @override
  State<GcPillButton> createState() => _GcPillButtonState();
}

class _GcPillButtonState extends State<GcPillButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadii.pill);

    return AnimatedScale(
      scale: _pressed ? 0.975 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: Container(
        width: double.infinity,
        height: widget.isPrimary ? 54 : 48,
        decoration: BoxDecoration(
          gradient: widget.isPrimary ? AppGradients.primaryButtonGradient : null,
          color: widget.isPrimary ? null : AppColors.white,
          borderRadius: radius,
          border: widget.isPrimary
              ? null
              : Border.all(color: AppColors.border, width: 1.2),
          boxShadow: widget.isPrimary
              ? const [
                  BoxShadow(
                    color: Color(0x30006C49),
                    blurRadius: 16,
                    offset: Offset(0, 6),
                  ),
                ]
              : const [
                  BoxShadow(
                    color: Color(0x080F172A),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            onTap: widget.onPressed == null
                ? null
                : () {
                    HapticFeedback.lightImpact();
                    widget.onPressed!();
                  },
            onHighlightChanged: (value) {
              if (_pressed != value) setState(() => _pressed = value);
            },
            borderRadius: radius,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.icon != null) ...[
                    Icon(
                      widget.icon,
                      size: 18,
                      color:
                          widget.isPrimary ? AppColors.white : AppColors.green,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      widget.label,
                      style: AppTypography.buttonLabel(
                        isPrimary: widget.isPrimary,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
