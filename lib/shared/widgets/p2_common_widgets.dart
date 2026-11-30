import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme/app_colors.dart';

/// Encabezado superior moderno de PECOX con botón de retroceso Lucide.
class P2Header extends StatelessWidget {
  const P2Header({
    super.key,
    required this.title,
    this.showBack = true,
    this.onBack,
    this.trailing,
  });

  final String title;
  final bool showBack;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
        child: Row(
          children: [
            if (showBack) ...[
              InkWell(
                onTap: () {
                  if (onBack != null) {
                    onBack!();
                  } else if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    Navigator.of(context).pushReplacementNamed(
                      AppRoutes.p09Home,
                    );
                  }
                },
                borderRadius: BorderRadius.circular(AppRadii.pill),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.borderLight),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0A0F172A),
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    LucideIcons.chevronLeft,
                    size: 20,
                    color: AppColors.navy,
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: AppColors.navy,
                ),
              ),
            ),
            if (trailing != null) ...[
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Campo de formulario limpio con soporte de ícono prefijo Lucide y bordes precisos.
class P2FormField extends StatelessWidget {
  const P2FormField({
    super.key,
    required this.label,
    this.initialValue = '',
    this.hintText,
    this.controller,
    this.onChanged,
    this.keyboardType,
    this.helperText,
    this.isError = false,
    this.obscureText = false,
    this.readOnly = false,
    this.prefixIcon,
    this.trailingText,
    this.trailingWidget,
  });

  final String label;
  final String initialValue;
  final String? hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final String? helperText;
  final bool isError;
  final bool obscureText;
  final bool readOnly;
  final IconData? prefixIcon;
  final String? trailingText;
  final Widget? trailingWidget;

  @override
  Widget build(BuildContext context) {
    const errorColor = Color(0xFFB91C1C);
    final baseBorderColor = isError ? errorColor : AppColors.border;
    final focusBorderColor = isError ? errorColor : AppColors.green;

    Widget? suffix;
    if (trailingWidget != null) {
      suffix = Padding(
        padding: const EdgeInsets.only(right: 12),
        child: trailingWidget,
      );
    } else if (trailingText != null) {
      suffix = Padding(
        padding: const EdgeInsets.only(right: 14),
        child: Text(
          trailingText!,
          style: GoogleFonts.inter(
            fontSize: 15,
            color: AppColors.muted,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            color: AppColors.muted,
          ),
        ),
        const SizedBox(height: 7),
        TextFormField(
          controller: controller,
          initialValue: controller == null ? initialValue : null,
          onChanged: onChanged,
          keyboardType: keyboardType,
          obscureText: obscureText,
          readOnly: readOnly,
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: isError ? errorColor : AppColors.navy,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.white,
            hintText: hintText,
            hintStyle: GoogleFonts.inter(
              fontSize: 14,
              color: AppColors.grayText,
            ),
            prefixIcon: prefixIcon != null
                ? Icon(
                    prefixIcon,
                    size: 18,
                    color: isError ? errorColor : AppColors.grayText,
                  )
                : null,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 15,
            ),
            suffixIcon: suffix,
            suffixIconConstraints: const BoxConstraints(
              minHeight: 24,
              minWidth: 36,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadii.md),
              borderSide: BorderSide(color: baseBorderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadii.md),
              borderSide: BorderSide(color: baseBorderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadii.md),
              borderSide: BorderSide(color: focusBorderColor, width: 1.8),
            ),
          ),
        ),
        if (helperText != null) ...[
          const SizedBox(height: 6),
          Text(
            helperText!,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: isError ? errorColor : AppColors.muted,
            ),
          ),
        ],
      ],
    );
  }
}

/// Selector desplegable (Combobox) con el mismo estilo visual limpio de P2FormField.
class P2DropdownOption {
  const P2DropdownOption({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;
}

class P2DropdownField extends StatelessWidget {
  const P2DropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.helperText,
  });

  final String label;
  final String value;
  final List<P2DropdownOption> options;
  final ValueChanged<String> onChanged;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            color: AppColors.muted,
          ),
        ),
        const SizedBox(height: 7),
        DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.muted,
            size: 22,
          ),
          dropdownColor: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadii.md),
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: AppColors.navy,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadii.md),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadii.md),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadii.md),
              borderSide: const BorderSide(color: AppColors.green, width: 1.8),
            ),
          ),
          items: options
              .map(
                (opt) => DropdownMenuItem<String>(
                  value: opt.value,
                  child: Text(
                    opt.label,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.navy,
                    ),
                  ),
                ),
              )
              .toList(),
          onChanged: (selected) {
            if (selected != null) {
              onChanged(selected);
            }
          },
        ),
        if (helperText != null) ...[
          const SizedBox(height: 6),
          Text(
            helperText!,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.muted,
            ),
          ),
        ],
      ],
    );
  }
}

/// Chips de filtro horizontales animados para Mapa, Recompensas, Mis Canjes y Educación.
class P2FilterChips extends StatelessWidget {
  const P2FilterChips({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(labels.length, (index) {
          final isSelected = index == selectedIndex;
          return Padding(
            padding: EdgeInsets.only(right: index == labels.length - 1 ? 0 : 8),
            child: InkWell(
              onTap: () => onSelected(index),
              borderRadius: BorderRadius.circular(AppRadii.pill),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  gradient:
                      isSelected ? AppGradients.primaryButtonGradient : null,
                  color: isSelected ? null : AppColors.white,
                  border: isSelected
                      ? null
                      : Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  boxShadow: isSelected
                      ? const [
                          BoxShadow(
                            color: Color(0x28006C49),
                            blurRadius: 10,
                            offset: Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  labels[index],
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? AppColors.white : AppColors.muted,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
