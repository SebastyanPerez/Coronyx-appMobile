import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/state/pecox_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/gc_pill_button.dart';
import '../../../shared/widgets/p2_common_widgets.dart';
import '../../../shared/widgets/pecox_surface_card.dart';

class _BrandBadge extends StatelessWidget {
  const _BrandBadge({required this.subtitle});

  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 16),
        Container(
          width: 78,
          height: 78,
          decoration: BoxDecoration(
            gradient: AppGradients.ecoWalletGradient,
            shape: BoxShape.circle,
            boxShadow: AppShadows.heroShadow,
            border: Border.all(
              color: AppColors.mintGlow.withValues(alpha: 0.5),
              width: 2,
            ),
          ),
          alignment: Alignment.center,
          child: const Icon(
            LucideIcons.recycle,
            size: 36,
            color: AppColors.white,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'PECOX',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            color: AppColors.emeraldDeep,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 14,
            color: AppColors.muted,
          ),
        ),
      ],
    );
  }
}

/// 01 Login de producción con Autenticación JWT y Redirección por Rol (886:592)
class P01LoginScreen extends StatefulWidget {
  const P01LoginScreen({super.key});

  @override
  State<P01LoginScreen> createState() => _P01LoginScreenState();
}

class _P01LoginScreenState extends State<P01LoginScreen> {
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _submitting = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_submitting) return;
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    if (email.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingresa tu correo electrónico y contraseña.'),
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    final state = PecoxScope.of(context);
    final ok = await state.authenticateUser(
      email: email,
      password: pass,
    );
    if (!mounted) return;
    setState(() => _submitting = false);

    if (!ok) {
      Navigator.of(context).pushNamed(AppRoutes.p02LoginError);
      return;
    }

    Navigator.of(context).pushNamedAndRemoveUntil(
      state.homeRouteForCurrentRole,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Hero superior Eco-Fintech
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: AppGradients.splashDarkGradient,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(32),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 36),
                  child: Column(
                    children: [
                      Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.mintGlow.withValues(alpha: 0.55),
                            width: 1.8,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.mintGlow.withValues(alpha: 0.18),
                              blurRadius: 24,
                            ),
                          ],
                        ),
                        child: const Icon(
                          LucideIcons.recycle,
                          size: 36,
                          color: AppColors.white,
                        ),
                      )
                          .animate()
                          .scale(
                            begin: const Offset(0.88, 0.88),
                            end: const Offset(1.0, 1.0),
                            duration: 380.ms,
                            curve: Curves.easeOutBack,
                          )
                          .fadeIn(duration: 320.ms),
                      const SizedBox(height: 14),
                      Text(
                        'PECOX',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Inicia sesión para continuar',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.mintGlow,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
              child: Column(
                children: [
                  PecoxSurfaceCard(
                    borderRadius: AppRadii.xl,
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      children: [
                        P2FormField(
                          label: 'CORREO ELECTRÓNICO',
                          hintText: 'tu-correo@dominio.com',
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: LucideIcons.mail,
                          controller: _emailCtrl,
                        ),
                        const SizedBox(height: 16),
                        P2FormField(
                          label: 'CONTRASEÑA',
                          hintText: 'Ingresa tu contraseña',
                          prefixIcon: LucideIcons.lock,
                          controller: _passCtrl,
                          obscureText: _obscurePassword,
                          trailingWidget: InkWell(
                            onTap: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            child: Icon(
                              _obscurePassword
                                  ? LucideIcons.eye
                                  : LucideIcons.eyeOff,
                              size: 19,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: InkWell(
                            onTap: () => Navigator.of(context).pushNamed(
                              AppRoutes.p03RecoverPassword,
                            ),
                            child: Text(
                              '¿Olvidaste tu contraseña?',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.green,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        GcPillButton(
                          label: _submitting
                              ? 'Verificando acceso...'
                              : 'Iniciar sesión',
                          icon: _submitting ? null : LucideIcons.arrowRight,
                          isPrimary: true,
                          onPressed: _handleLogin,
                        ),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 80.ms, duration: 360.ms)
                      .slideY(begin: 0.06, end: 0, curve: Curves.easeOutCubic),
                  const SizedBox(height: 16),
                  PecoxSurfaceCard(
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.gcStatePublic,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.mintSurface,
                            borderRadius: BorderRadius.circular(AppRadii.md),
                          ),
                          child: const Icon(
                            LucideIcons.bookOpen,
                            size: 19,
                            color: AppColors.green,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Guía ciudadana PET 500 ml',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.navy,
                                ),
                              ),
                              Text(
                                'Consulta requisitos y preguntas frecuentes',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          LucideIcons.chevronRight,
                          size: 18,
                          color: AppColors.grayText,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '¿No tienes cuenta? ',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: AppColors.muted,
                        ),
                      ),
                      InkWell(
                        onTap: () => Navigator.of(context).pushNamed(
                          AppRoutes.p05RegisterPersonal,
                        ),
                        child: Text(
                          'Regístrate',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.green,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 02 Login · error y bloqueo (886:614)
class P02LoginErrorScreen extends StatelessWidget {
  const P02LoginErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = PecoxScope.of(context);
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(36, 20, 36, 24),
          child: Column(
            children: [
              const _BrandBadge(subtitle: 'Verifica tus datos'),
              const SizedBox(height: 36),
              P2FormField(
                label: 'CORREO ELECTRÓNICO',
                initialValue: state.lastAttemptedEmail,
                hintText: 'tu-correo@dominio.com',
                readOnly: true,
              ),
              const SizedBox(height: 16),
              const P2FormField(
                label: 'CONTRASEÑA',
                initialValue: 'Credenciales incorrectas',
                readOnly: true,
                isError: true,
                helperText: 'Verifica tu clave o restablécela con tu documento.',
              ),
              const SizedBox(height: 28),
              GcPillButton(
                label: 'Volver a intentar',
                isPrimary: true,
                onPressed: () => Navigator.of(context).pushReplacementNamed(
                  AppRoutes.p01Login,
                ),
              ),
              const SizedBox(height: 12),
              GcPillButton(
                label: 'Restablecer contraseña',
                onPressed: () => Navigator.of(context).pushReplacementNamed(
                  AppRoutes.p03RecoverPassword,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 03 Recuperar y restablecer contraseña verificando Correo + Documento (886:629)
class P03RecoverPasswordScreen extends StatefulWidget {
  const P03RecoverPasswordScreen({super.key});

  @override
  State<P03RecoverPasswordScreen> createState() =>
      _P03RecoverPasswordScreenState();
}

class _P03RecoverPasswordScreenState extends State<P03RecoverPasswordScreen> {
  static const List<P2DropdownOption> _docOptions = [
    P2DropdownOption(
      value: 'DNI',
      label: 'DNI · Documento Nacional de Identidad',
    ),
    P2DropdownOption(
      value: 'CE',
      label: 'CE · Carné de Extranjería',
    ),
    P2DropdownOption(
      value: 'PASAPORTE',
      label: 'Pasaporte',
    ),
  ];

  late final TextEditingController _emailCtrl;
  final TextEditingController _dniCtrl = TextEditingController();
  final TextEditingController _newPassCtrl = TextEditingController();
  final TextEditingController _confirmCtrl = TextEditingController();
  String _docType = 'DNI';
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _submitting = false;
  String? _emailErr;
  String? _dniErr;
  String? _passErr;
  String? _confirmErr;

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController(
      text: PecoxController.instance.lastAttemptedEmail,
    );
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _dniCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitReset() async {
    if (_submitting) return;
    final email = _emailCtrl.text.trim().toLowerCase();
    final dni = _dniCtrl.text.trim().toUpperCase();
    final newPass = _newPassCtrl.text.trim();
    final confirm = _confirmCtrl.text.trim();

    final validPass = newPass.length >= 8 &&
        RegExp(r'[A-Z]').hasMatch(newPass) &&
        RegExp(r'\d').hasMatch(newPass);

    setState(() {
      _emailErr = !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
          ? 'Ingresa un correo electrónico válido.'
          : null;
      _dniErr = !RegExp(r'^[A-Za-z0-9]{6,12}$').hasMatch(dni)
          ? 'Ingresa el número de documento con el que te registraste.'
          : null;
      _passErr = validPass
          ? null
          : 'Mínimo 8 caracteres, al menos una mayúscula y un número.';
      _confirmErr =
          newPass != confirm ? 'Las contraseñas no coinciden.' : null;
    });

    if (_emailErr != null ||
        _dniErr != null ||
        _passErr != null ||
        _confirmErr != null) {
      return;
    }

    setState(() => _submitting = true);
    final err = await PecoxScope.of(context).resetCitizenPassword(
      email: email,
      docType: _docType,
      dni: dni,
      newPassword: newPass,
    );
    if (!mounted) return;
    setState(() => _submitting = false);

    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err)),
      );
      return;
    }

    Navigator.of(context).pushReplacementNamed(AppRoutes.p04LinkSent);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          const P2Header(title: 'Recuperar contraseña'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(26, 16, 26, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(
                        color: AppColors.pointsCard,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.lock_reset_rounded,
                        size: 34,
                        color: AppColors.green,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      'Restablece tu acceso',
                      style: GoogleFonts.montserrat(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Confirma tu correo y el documento con el que registraste tu cuenta para guardar una nueva contraseña.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 22),
                  P2FormField(
                    label: 'CORREO ELECTRÓNICO REGISTRADO',
                    hintText: 'tu-correo@dominio.com',
                    keyboardType: TextInputType.emailAddress,
                    controller: _emailCtrl,
                    isError: _emailErr != null,
                    helperText: _emailErr,
                  ),
                  const SizedBox(height: 14),
                  P2DropdownField(
                    label: 'TIPO DE DOCUMENTO',
                    value: _docType,
                    options: _docOptions,
                    onChanged: (val) => setState(() => _docType = val),
                  ),
                  const SizedBox(height: 14),
                  P2FormField(
                    label: 'NÚMERO DE DOCUMENTO REGISTRADO',
                    hintText: _docType == 'DNI'
                        ? '8 dígitos de tu DNI'
                        : 'Número de documento',
                    keyboardType: _docType == 'PASAPORTE'
                        ? TextInputType.text
                        : TextInputType.number,
                    controller: _dniCtrl,
                    isError: _dniErr != null,
                    helperText: _dniErr,
                  ),
                  const SizedBox(height: 14),
                  P2FormField(
                    label: 'NUEVA CONTRASEÑA',
                    hintText: 'Mínimo 8 caracteres, 1 mayúscula y 1 número',
                    controller: _newPassCtrl,
                    obscureText: _obscureNew,
                    isError: _passErr != null,
                    helperText: _passErr,
                    trailingWidget: InkWell(
                      onTap: () =>
                          setState(() => _obscureNew = !_obscureNew),
                      child: Icon(
                        _obscureNew
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  P2FormField(
                    label: 'CONFIRMAR NUEVA CONTRASEÑA',
                    hintText: 'Repite tu nueva contraseña',
                    controller: _confirmCtrl,
                    obscureText: _obscureConfirm,
                    isError: _confirmErr != null,
                    helperText: _confirmErr,
                    trailingWidget: InkWell(
                      onTap: () =>
                          setState(() => _obscureConfirm = !_obscureConfirm),
                      child: Icon(
                        _obscureConfirm
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  GcPillButton(
                    label: _submitting
                        ? 'Actualizando contraseña...'
                        : 'Guardar nueva contraseña',
                    isPrimary: true,
                    onPressed: _submitReset,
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

/// 04 Confirmación de contraseña restablecida (886:642)
class P04LinkSentScreen extends StatelessWidget {
  const P04LinkSentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final email = PecoxScope.of(context).lastResetEmail;
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          const P2Header(title: 'Acceso actualizado', showBack: false),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(36, 48, 36, 24),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: const BoxDecoration(
                      gradient: AppGradients.ecoWalletGradient,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 40,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    '¡Contraseña actualizada!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.montserrat(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    email.isNotEmpty
                        ? 'La clave de $email fue restablecida de forma segura en PECOX. Ya puedes iniciar sesión.'
                        : 'Tu contraseña ha sido actualizada de forma segura. Ya puedes iniciar sesión.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      height: 1.45,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 36),
                  GcPillButton(
                    label: 'Ir a iniciar sesión',
                    isPrimary: true,
                    onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRoutes.p01Login,
                      (_) => false,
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

/// 05 Registro · datos personales conectado a Supabase (886:654)
class P05RegisterPersonalScreen extends StatefulWidget {
  const P05RegisterPersonalScreen({super.key});

  @override
  State<P05RegisterPersonalScreen> createState() =>
      _P05RegisterPersonalScreenState();
}

class _P05RegisterPersonalScreenState extends State<P05RegisterPersonalScreen> {
  static const List<P2DropdownOption> _docOptions = [
    P2DropdownOption(
      value: 'DNI',
      label: 'DNI · Documento Nacional de Identidad',
    ),
    P2DropdownOption(
      value: 'CE',
      label: 'CE · Carné de Extranjería',
    ),
    P2DropdownOption(
      value: 'PASAPORTE',
      label: 'Pasaporte',
    ),
  ];

  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _dniCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  String _docType = 'DNI';
  String? _dniError;
  String? _emailError;
  String? _nameError;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dniCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  String get _docHint {
    switch (_docType) {
      case 'CE':
        return '9 a 12 dígitos de tu CE';
      case 'PASAPORTE':
        return '6 a 12 caracteres alfanuméricos';
      default:
        return '8 dígitos de tu DNI';
    }
  }

  String get _docHelper {
    switch (_docType) {
      case 'CE':
        return 'El Carné de Extranjería contiene entre 9 y 12 dígitos.';
      case 'PASAPORTE':
        return 'Ingresa entre 6 y 12 letras o números sin espacios.';
      default:
        return 'El DNI debe contener 8 dígitos.';
    }
  }

  String? _validateDocNumber(String raw) {
    switch (_docType) {
      case 'CE':
        return RegExp(r'^\d{9,12}$').hasMatch(raw)
            ? null
            : 'Ingresa entre 9 y 12 dígitos numéricos para CE.';
      case 'PASAPORTE':
        return RegExp(r'^[A-Za-z0-9]{6,12}$').hasMatch(raw)
            ? null
            : 'Ingresa entre 6 y 12 caracteres alfanuméricos.';
      default:
        return RegExp(r'^\d{8}$').hasMatch(raw)
            ? null
            : 'Ingresa exactamente 8 dígitos numéricos para DNI.';
    }
  }

  void _validateAndContinue() {
    final name = _nameCtrl.text.trim();
    final dni = _dniCtrl.text.trim().toUpperCase();
    final email = _emailCtrl.text.trim().toLowerCase();

    setState(() {
      _nameError = name.length < 3 ? 'Ingresa tu nombre y apellido.' : null;
      _dniError = _validateDocNumber(dni);
      _emailError = !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
          ? 'Ingresa un correo válido (ej. usuario@dominio.com).'
          : null;
    });

    if (_nameError != null || _dniError != null || _emailError != null) {
      return;
    }

    PecoxScope.of(context).setPendingRegistration(
      fullName: name,
      docType: _docType,
      dni: dni,
      email: email,
    );
    Navigator.of(context).pushNamed(AppRoutes.p06RegisterSecurity);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          const P2Header(title: 'Crear cuenta'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(26, 12, 26, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Paso 1 de 2',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: const LinearProgressIndicator(
                      value: 0.5,
                      minHeight: 6,
                      backgroundColor: AppColors.borderLight,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppColors.green),
                    ),
                  ),
                  const SizedBox(height: 24),
                  P2FormField(
                    label: 'NOMBRE COMPLETO',
                    hintText: 'Ej. María Rodríguez',
                    controller: _nameCtrl,
                    isError: _nameError != null,
                    helperText: _nameError,
                  ),
                  const SizedBox(height: 16),
                  P2DropdownField(
                    label: 'TIPO DE DOCUMENTO',
                    value: _docType,
                    options: _docOptions,
                    onChanged: (nextType) {
                      setState(() {
                        _docType = nextType;
                        _dniError = null;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  P2FormField(
                    label: 'NÚMERO DE DOCUMENTO',
                    hintText: _docHint,
                    keyboardType: _docType == 'PASAPORTE'
                        ? TextInputType.text
                        : TextInputType.number,
                    controller: _dniCtrl,
                    isError: _dniError != null,
                    helperText: _dniError ?? _docHelper,
                  ),
                  const SizedBox(height: 16),
                  P2FormField(
                    label: 'CORREO ELECTRÓNICO',
                    hintText: 'tu-correo@dominio.com',
                    keyboardType: TextInputType.emailAddress,
                    controller: _emailCtrl,
                    isError: _emailError != null,
                    helperText: _emailError,
                  ),
                  const SizedBox(height: 28),
                  GcPillButton(
                    label: 'Continuar',
                    isPrimary: true,
                    onPressed: _validateAndContinue,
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

/// 06 Registro · seguridad con creación real en FastAPI + Supabase (886:678)
class P06RegisterSecurityScreen extends StatefulWidget {
  const P06RegisterSecurityScreen({super.key});

  @override
  State<P06RegisterSecurityScreen> createState() =>
      _P06RegisterSecurityScreenState();
}

class _P06RegisterSecurityScreenState extends State<P06RegisterSecurityScreen> {
  final TextEditingController _passCtrl = TextEditingController();
  final TextEditingController _confirmCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _obscureConfirm = true;
  bool _accepted = false;
  bool _submitting = false;
  String? _passError;
  String? _confirmError;

  @override
  void dispose() {
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitRegistration() async {
    if (_submitting) return;
    final pass = _passCtrl.text.trim();
    final confirm = _confirmCtrl.text.trim();

    final strongEnough = pass.length >= 8 &&
        RegExp(r'[A-Z]').hasMatch(pass) &&
        RegExp(r'\d').hasMatch(pass);

    setState(() {
      _passError = strongEnough
          ? null
          : 'Usa mínimo 8 caracteres, al menos una mayúscula y un número.';
      _confirmError =
          pass != confirm ? 'Las contraseñas no coinciden.' : null;
    });

    if (_passError != null || _confirmError != null) return;

    if (!_accepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debes aceptar los Términos y Política de Privacidad.'),
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    final err = await PecoxScope.of(context).registerCitizenAccount(
      password: pass,
    );
    if (!mounted) return;
    setState(() => _submitting = false);

    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err)),
      );
      return;
    }

    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.p08RegisterSuccess,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          const P2Header(title: 'Protege tu cuenta'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(26, 12, 26, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Paso 2 de 2',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: const LinearProgressIndicator(
                      value: 1.0,
                      minHeight: 6,
                      backgroundColor: AppColors.borderLight,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppColors.green),
                    ),
                  ),
                  const SizedBox(height: 24),
                  P2FormField(
                    label: 'CONTRASEÑA',
                    hintText: 'Crea una contraseña segura',
                    controller: _passCtrl,
                    obscureText: _obscurePass,
                    isError: _passError != null,
                    helperText: _passError ??
                        'Mínimo 8 caracteres, una mayúscula y un número.',
                    trailingWidget: InkWell(
                      onTap: () =>
                          setState(() => _obscurePass = !_obscurePass),
                      child: Icon(
                        _obscurePass
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  P2FormField(
                    label: 'CONFIRMAR CONTRASEÑA',
                    hintText: 'Repite tu contraseña',
                    controller: _confirmCtrl,
                    obscureText: _obscureConfirm,
                    isError: _confirmError != null,
                    helperText: _confirmError,
                    trailingWidget: InkWell(
                      onTap: () =>
                          setState(() => _obscureConfirm = !_obscureConfirm),
                      child: Icon(
                        _obscureConfirm
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  InkWell(
                    onTap: () => setState(() => _accepted = !_accepted),
                    child: Row(
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color:
                                _accepted ? AppColors.green : AppColors.white,
                            border: Border.all(color: AppColors.green),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          alignment: Alignment.center,
                          child: _accepted
                              ? const Text(
                                  '✓',
                                  style: TextStyle(
                                    color: AppColors.white,
                                    fontSize: 13,
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Acepto los Términos y Condiciones y la Política de Privacidad.',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  GcPillButton(
                    label: _submitting ? 'Creando cuenta...' : 'Crear cuenta',
                    isPrimary: true,
                    onPressed: _submitRegistration,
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

/// 07 Registro · validación específica (886:698)
class P07RegisterValidationScreen extends StatelessWidget {
  const P07RegisterValidationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          const P2Header(title: 'Corrige los datos'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(36, 16, 36, 24),
              child: Column(
                children: [
                  const P2FormField(
                    label: 'TIPO DE DOCUMENTO',
                    initialValue: 'DNI',
                  ),
                  const SizedBox(height: 16),
                  const P2FormField(
                    label: 'NÚMERO DE DOCUMENTO',
                    initialValue: '1234',
                    isError: true,
                    helperText: 'Ingresa exactamente 8 dígitos para DNI.',
                  ),
                  const SizedBox(height: 16),
                  const P2FormField(
                    label: 'CORREO ELECTRÓNICO',
                    initialValue: 'luis@pecox',
                    isError: true,
                    helperText:
                        'Ingresa un correo válido, por ejemplo nombre@dominio.com.',
                  ),
                  const SizedBox(height: 16),
                  const P2FormField(
                    label: 'CONFIRMAR CONTRASEÑA',
                    initialValue: 'Las contraseñas no coinciden',
                    isError: true,
                  ),
                  const SizedBox(height: 28),
                  GcPillButton(
                    label: 'Revisar y continuar',
                    isPrimary: true,
                    onPressed: () => Navigator.of(context).pushReplacementNamed(
                      AppRoutes.p05RegisterPersonal,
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

/// 08 Registro exitoso (886:719)
class P08RegisterSuccessScreen extends StatelessWidget {
  const P08RegisterSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 36),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '✓',
                style: GoogleFonts.montserrat(
                  fontSize: 56,
                  fontWeight: FontWeight.w700,
                  color: AppColors.green,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                '¡Cuenta creada!',
                style: GoogleFonts.montserrat(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Tu perfil de PECOX está listo. Ya puedes registrar reciclajes y acumular puntos.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 36),
              GcPillButton(
                label: 'Continuar al inicio',
                isPrimary: true,
                onPressed: () => Navigator.of(context).pushReplacementNamed(
                  AppRoutes.p09Home,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
