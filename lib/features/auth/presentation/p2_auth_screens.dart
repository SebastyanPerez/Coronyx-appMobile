import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/state/pecox_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/gc_pill_button.dart';
import '../../../shared/widgets/p2_common_widgets.dart';

class _BrandBadge extends StatelessWidget {
  const _BrandBadge({required this.subtitle});

  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 20),
        Container(
          width: 76,
          height: 76,
          decoration: const BoxDecoration(
            gradient: AppGradients.ecoWalletGradient,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const Icon(
            Icons.recycling_rounded,
            size: 38,
            color: AppColors.white,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'PECOX',
          style: GoogleFonts.montserrat(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: AppColors.green,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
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

  void _showSocialNotice(String provider) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Acceso con $provider próximamente. Inicia sesión con tu correo o toca "Regístrate".',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 16, 32, 24),
          child: Column(
            children: [
              const _BrandBadge(subtitle: 'Inicia sesión para continuar'),
              const SizedBox(height: 36),
              P2FormField(
                label: 'CORREO ELECTRÓNICO',
                hintText: 'tu-correo@dominio.com',
                keyboardType: TextInputType.emailAddress,
                controller: _emailCtrl,
              ),
              const SizedBox(height: 16),
              P2FormField(
                label: 'CONTRASEÑA',
                hintText: 'Ingresa tu contraseña',
                controller: _passCtrl,
                obscureText: _obscurePassword,
                trailingWidget: InkWell(
                  onTap: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                  child: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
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
                      fontWeight: FontWeight.w500,
                      color: AppColors.green,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              GcPillButton(
                label: _submitting ? 'Verificando acceso...' : 'Iniciar sesión',
                isPrimary: true,
                onPressed: _handleLogin,
              ),
              const SizedBox(height: 18),
              Text(
                'o continuar con',
                style: GoogleFonts.inter(fontSize: 12, color: AppColors.muted),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: GcPillButton(
                      label: 'Google',
                      onPressed: () => _showSocialNotice('Google'),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: GcPillButton(
                      label: 'Facebook',
                      onPressed: () => _showSocialNotice('Facebook'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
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
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.green,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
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
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(36, 20, 36, 24),
          child: Column(
            children: [
              const _BrandBadge(subtitle: 'Verifica tus datos'),
              const SizedBox(height: 36),
              const P2FormField(
                label: 'CORREO ELECTRÓNICO',
                initialValue: 'luis@pecox.app',
              ),
              const SizedBox(height: 16),
              const P2FormField(
                label: 'CONTRASEÑA',
                initialValue: 'Contraseña incorrecta',
                isError: true,
                helperText: 'Te quedan 2 intentos antes del bloqueo temporal.',
              ),
              const SizedBox(height: 28),
              GcPillButton(
                label: 'Volver a intentar',
                isPrimary: true,
                onPressed: () => Navigator.of(context).pushReplacementNamed(
                  AppRoutes.p01Login,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 03 Recuperar contraseña (886:629)
class P03RecoverPasswordScreen extends StatelessWidget {
  const P03RecoverPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          const P2Header(title: 'Recuperar contraseña'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(36, 36, 36, 24),
              child: Column(
                children: [
                  Text(
                    '@',
                    style: GoogleFonts.montserrat(
                      fontSize: 48,
                      fontWeight: FontWeight.w700,
                      color: AppColors.green,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Recupera el acceso',
                    style: GoogleFonts.montserrat(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Ingresa el correo asociado a tu cuenta y enviaremos un enlace seguro.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 28),
                  const P2FormField(
                    label: 'CORREO ELECTRÓNICO',
                    initialValue: 'correo@ejemplo.com',
                  ),
                  const SizedBox(height: 28),
                  GcPillButton(
                    label: 'Enviar enlace',
                    isPrimary: true,
                    onPressed: () => Navigator.of(context).pushNamed(
                      AppRoutes.p04LinkSent,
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

/// 04 Enlace enviado (886:642)
class P04LinkSentScreen extends StatelessWidget {
  const P04LinkSentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          const P2Header(title: 'Revisa tu correo'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(36, 48, 36, 24),
              child: Column(
                children: [
                  Text(
                    '✓',
                    style: GoogleFonts.montserrat(
                      fontSize: 48,
                      fontWeight: FontWeight.w700,
                      color: AppColors.green,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Enlace enviado',
                    style: GoogleFonts.montserrat(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Enviamos las instrucciones a luis@pecox.app. El enlace vence en 15 minutos.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 36),
                  GcPillButton(
                    label: 'Volver a iniciar sesión',
                    isPrimary: true,
                    onPressed: () => Navigator.of(context).pushReplacementNamed(
                      AppRoutes.p01Login,
                    ),
                  ),
                  const SizedBox(height: 14),
                  GcPillButton(
                    label: 'Reenviar correo',
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Correo reenviado')),
                      );
                    },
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
