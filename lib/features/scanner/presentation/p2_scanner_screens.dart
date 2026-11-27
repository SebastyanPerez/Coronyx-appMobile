import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/state/pecox_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/gc_bottom_nav.dart';
import '../../../shared/widgets/gc_pill_button.dart';
import '../../../shared/widgets/p2_common_widgets.dart';
import '../../../shared/widgets/pecox_feedback.dart';
import '../../../shared/widgets/pecox_status_badge.dart';
import '../../../shared/widgets/pecox_surface_card.dart';

void _showManualCodeSheet(BuildContext context) {
  final controller = TextEditingController();
  PecoxFeedback.showSheet<void>(
    context: context,
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ingresar código manual',
          style: GoogleFonts.montserrat(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Escribe el código corto que aparece en la pantalla de la estación PECOX.',
          style: GoogleFonts.inter(fontSize: 13, color: AppColors.muted),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: controller,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            hintText: 'Ej. PCX-4821',
            prefixIcon: Icon(Icons.tag_rounded, color: AppColors.green),
          ),
        ),
        const SizedBox(height: 18),
        GcPillButton(
          label: 'Validar código',
          isPrimary: true,
          onPressed: () {
            final state = PecoxScope.of(context);
            final code = controller.text.trim();
            Navigator.of(ctx).pop();
            if (code.isEmpty) {
              PecoxFeedback.showError(
                context,
                'Escribe un código de estación válido.',
              );
              return;
            }
            final ok = state.claimTicket(code);
            Navigator.of(context).pushNamed(
              ok ? AppRoutes.p13QrValidating : AppRoutes.p14QrError,
            );
          },
        ),
      ],
    ),
  );
}

/// 12 Escáner QR (886:848)
class P12ScanQrScreen extends StatefulWidget {
  const P12ScanQrScreen({super.key});

  @override
  State<P12ScanQrScreen> createState() => _P12ScanQrScreenState();
}

class _P12ScanQrScreenState extends State<P12ScanQrScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scanController;

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softAlt,
      body: Column(
        children: [
          const P2Header(title: 'Escanear QR'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                children: [
                  Text(
                    'Centra el código QR de la estación PECOX dentro del marco.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 18),
                  PecoxSurfaceCard(
                    onTap: () {
                      PecoxScope.of(context).claimTicket();
                      Navigator.of(context).pushNamed(
                        AppRoutes.p13QrValidating,
                      );
                    },
                    backgroundColor: AppColors.navy,
                    borderColor: null,
                    borderRadius: AppRadii.xl,
                    padding: const EdgeInsets.all(24),
                    child: SizedBox(
                      height: 260,
                      width: double.infinity,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 200,
                            height: 200,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: AppColors.mint,
                                width: 2.5,
                              ),
                              borderRadius: BorderRadius.circular(AppRadii.lg),
                            ),
                            child: const Icon(
                              Icons.qr_code_2_rounded,
                              size: 96,
                              color: AppColors.mint,
                            ),
                          ),
                          AnimatedBuilder(
                            animation: _scanController,
                            builder: (context, _) {
                              final offsetY =
                                  (_scanController.value * 160) - 80;
                              return Transform.translate(
                                offset: Offset(0, offsetY),
                                child: Container(
                                  width: 176,
                                  height: 3,
                                  decoration: BoxDecoration(
                                    color: AppColors.rewardsHero,
                                    borderRadius: BorderRadius.circular(
                                      AppRadii.pill,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x88A1F2DE),
                                        blurRadius: 10,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const PecoxStatusBadge.active('Cámara activa'),
                  const SizedBox(height: 10),
                  Text(
                    'Mantén el teléfono estable. La lectura es automática.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 20),
                  GcPillButton(
                    label: 'Simular lectura QR exitosa',
                    isPrimary: true,
                    onPressed: () {
                      PecoxScope.of(context).claimTicket();
                      Navigator.of(context).pushNamed(
                        AppRoutes.p13QrValidating,
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  GcPillButton(
                    label: 'Ingresar código manual',
                    onPressed: () => _showManualCodeSheet(context),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const GcCitizenBottomNav(currentIndex: 2),
    );
  }
}

/// 13 QR · validando entrega (886:877)
class P13QrValidatingScreen extends StatefulWidget {
  const P13QrValidatingScreen({super.key});

  @override
  State<P13QrValidatingScreen> createState() => _P13QrValidatingScreenState();
}

class _P13QrValidatingScreenState extends State<P13QrValidatingScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(
        AppRoutes.p15RecyclingRegistered,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softAlt,
      body: Column(
        children: [
          const P2Header(title: 'Validando entrega'),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  PecoxSurfaceCard(
                    padding: const EdgeInsets.all(28),
                    borderRadius: AppRadii.xl,
                    child: Column(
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
                          'Validando tu ticket QR',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.montserrat(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Verificando depósito de botella PET 500 ml en la estación inteligente PECOX...',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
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

/// 14 QR · error recuperable (886:886)
class P14QrErrorScreen extends StatelessWidget {
  const P14QrErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softAlt,
      body: Column(
        children: [
          const P2Header(title: 'No pudimos validar'),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  PecoxSurfaceCard(
                    borderRadius: AppRadii.xl,
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: const BoxDecoration(
                            color: AppColors.statusErrorBg,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.error_outline_rounded,
                            size: 36,
                            color: AppColors.statusError,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Código no válido o ya utilizado',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.montserrat(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Comprueba que el QR pertenezca a una estación oficial PECOX o ingresa el código corto manualmente.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  GcPillButton(
                    label: 'Intentar nuevamente',
                    isPrimary: true,
                    onPressed: () => Navigator.of(context).pushReplacementNamed(
                      AppRoutes.p12ScanQr,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GcPillButton(
                    label: 'Ingresar código manual',
                    onPressed: () => _showManualCodeSheet(context),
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

/// 15 Reciclaje registrado (886:898)
class P15RecyclingRegisteredScreen extends StatefulWidget {
  const P15RecyclingRegisteredScreen({super.key});

  @override
  State<P15RecyclingRegisteredScreen> createState() =>
      _P15RecyclingRegisteredScreenState();
}

class _P15RecyclingRegisteredScreenState
    extends State<P15RecyclingRegisteredScreen> {
  @override
  void initState() {
    super.initState();
    HapticFeedback.mediumImpact();
  }

  @override
  Widget build(BuildContext context) {
    final state = PecoxScope.of(context);
    return Scaffold(
      backgroundColor: AppColors.softAlt,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Column(
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: const BoxDecoration(
                  gradient: AppGradients.ecoWalletGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 46,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                '¡Reciclaje registrado!',
                style: GoogleFonts.montserrat(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 12),
              TweenAnimationBuilder<int>(
                tween: IntTween(begin: 0, end: state.lastEarnedPoints),
                duration: const Duration(milliseconds: 550),
                builder: (context, value, _) {
                  return Text(
                    '+$value pts',
                    style: GoogleFonts.montserrat(
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                      color: AppColors.green,
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              PecoxStatusBadge.warning(
                'Racha activa · ${state.streakDays} días · Saldo: ${state.pointsBalance} pts',
              ),
              const SizedBox(height: 24),
              PecoxSurfaceCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Detalle del registro',
                      style: GoogleFonts.montserrat(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const _DetailItem(
                      icon: Icons.local_drink_rounded,
                      text: 'Material: Botella PET (500 ml)',
                    ),
                    const SizedBox(height: 8),
                    const _DetailItem(
                      icon: Icons.location_on_rounded,
                      text: 'Estación PECOX · Nodo Principal',
                    ),
                    const SizedBox(height: 8),
                    _DetailItem(
                      icon: Icons.schedule_rounded,
                      text: 'Ticket ${state.lastClaimedCode} · Validado hoy',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              GcPillButton(
                label: 'Ir a recompensas',
                isPrimary: true,
                onPressed: () => Navigator.of(context).pushReplacementNamed(
                  AppRoutes.p19Rewards,
                ),
              ),
              const SizedBox(height: 12),
              GcPillButton(
                label: 'Volver al inicio',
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

class _DetailItem extends StatelessWidget {
  const _DetailItem({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.green),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.inter(fontSize: 13, color: AppColors.muted),
          ),
        ),
      ],
    );
  }
}

/// 16 Clasificar residuo con Visión Computacional e IA (886:912)
class P16ScanProductScreen extends StatefulWidget {
  const P16ScanProductScreen({super.key});

  @override
  State<P16ScanProductScreen> createState() => _P16ScanProductScreenState();
}

class _P16ScanProductScreenState extends State<P16ScanProductScreen> {
  final ImagePicker _picker = ImagePicker();
  Uint8List? _previewBytes;

  Future<void> _pickAndClassify(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 88,
      );
      if (file == null || !mounted) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => _previewBytes = bytes);

      final state = PecoxScope.of(context);
      final isClearAndValid = await state.classifyWasteImage(
        imageBytes: bytes,
        filenameHint: file.name,
      );
      if (!mounted) return;
      Navigator.of(context).pushNamed(
        isClearAndValid ? AppRoutes.p18ProductResult : AppRoutes.p17ProductHelp,
      );
    } catch (_) {
      if (!mounted) return;
      PecoxFeedback.showInfo(
        context,
        'Cámara no disponible en este entorno. Usando clasificador sobre muestra.',
      );
      _runPresetScenario('pet');
    }
  }

  Future<void> _runPresetScenario(String scenario) async {
    final state = PecoxScope.of(context);
    final isClearAndValid = await state.classifyWasteImage(
      imageBytes: _previewBytes,
      presetScenario: scenario,
    );
    if (!mounted) return;
    Navigator.of(context).pushNamed(
      isClearAndValid ? AppRoutes.p18ProductResult : AppRoutes.p17ProductHelp,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = PecoxScope.of(context);
    return Scaffold(
      backgroundColor: AppColors.softAlt,
      body: Column(
        children: [
          const P2Header(title: 'Identificar botella'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                children: [
                  Text(
                    'Toma una foto del envase para que el modelo de Visión Computacional identifique el material y valide si la estación lo acepta (No suma puntos).',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  PecoxSurfaceCard(
                    onTap: () => _pickAndClassify(ImageSource.camera),
                    gradient: AppGradients.mintSurfaceGradient,
                    borderColor: AppColors.borderSage,
                    borderRadius: AppRadii.xl,
                    padding: const EdgeInsets.all(20),
                    child: SizedBox(
                      height: 230,
                      width: double.infinity,
                      child: Center(
                        child: Container(
                          width: 196,
                          height: 196,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: AppColors.green,
                              width: 2.5,
                            ),
                            borderRadius: BorderRadius.circular(AppRadii.lg),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: state.isClassifyingWaste
                              ? Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const CircularProgressIndicator(
                                      color: AppColors.green,
                                      strokeWidth: 3,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Evaluando nitidez y material...',
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.green,
                                      ),
                                    ),
                                  ],
                                )
                              : (_previewBytes != null
                                  ? Image.memory(
                                      _previewBytes!,
                                      fit: BoxFit.cover,
                                    )
                                  : Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.camera_enhance_rounded,
                                          size: 56,
                                          color: AppColors.green,
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          'BOTELLA PET 500 ml',
                                          style: GoogleFonts.montserrat(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.green,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Toca para capturar foto',
                                          style: GoogleFonts.inter(
                                            fontSize: 11,
                                            color: AppColors.muted,
                                          ),
                                        ),
                                      ],
                                    )),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      PecoxStatusBadge.active('Buena iluminación'),
                      SizedBox(width: 8),
                      PecoxStatusBadge(
                        label: 'HuggingFace · Trash-Net',
                        tone: PecoxStatusTone.neutral,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Coloca una sola botella dentro del marco para evitar opacidad.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: GcPillButton(
                          label: 'Cámara IA',
                          isPrimary: true,
                          onPressed: () => _pickAndClassify(ImageSource.camera),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GcPillButton(
                          label: 'Subir foto',
                          onPressed: () =>
                              _pickAndClassify(ImageSource.gallery),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  GcPillButton(
                    label: 'Ver resultado detectado (PET)',
                    isPrimary: true,
                    onPressed: () => _runPresetScenario('pet'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: GcPillButton(
                          label: 'No reconoce / Opaca',
                          onPressed: () => _runPresetScenario('opaque'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GcPillButton(
                          label: 'Probar Vidrio/Lata',
                          onPressed: () => _runPresetScenario('glass'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const GcCitizenBottomNav(currentIndex: 2),
    );
  }
}

/// 17 Producto · ayuda de detección (886:941) — Heurística #9 Recuperación de Errores IA
class P17ProductHelpScreen extends StatelessWidget {
  const P17ProductHelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ai = PecoxScope.of(context).lastAiResult;
    return Scaffold(
      backgroundColor: AppColors.softAlt,
      body: Column(
        children: [
          const P2Header(title: 'Mejora la detección'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                children: [
                  const PecoxStatusBadge.warning(
                    'Poca iluminación / Imagen opaca',
                  ),
                  const SizedBox(height: 14),
                  PecoxSurfaceCard(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: AppColors.statusWarningBg,
                            borderRadius: BorderRadius.circular(AppRadii.md),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: ai.imageBytes != null
                              ? Image.memory(ai.imageBytes!, fit: BoxFit.cover)
                              : const Icon(
                                  Icons.blur_on_rounded,
                                  size: 30,
                                  color: AppColors.statusWarning,
                                ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Diagnóstico del Filtro Óptico',
                                style: GoogleFonts.montserrat(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.navy,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Brillo: ${ai.brightnessScore.toStringAsFixed(0)}% · Nitidez: ${ai.sharpnessScore.toStringAsFixed(0)}% (Umbral mínimo: 70%)',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.statusWarning,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  PecoxSurfaceCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Prueba lo siguiente',
                          style: GoogleFonts.montserrat(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const _DetailItem(
                          icon: Icons.center_focus_strong_rounded,
                          text: 'Acerca la botella al centro del marco',
                        ),
                        const SizedBox(height: 10),
                        const _DetailItem(
                          icon: Icons.wb_sunny_rounded,
                          text: 'Busca una zona con mejor iluminación',
                        ),
                        const SizedBox(height: 10),
                        const _DetailItem(
                          icon: Icons.flip_rounded,
                          text: 'Limpia el lente si la imagen se ve opaca y evita reflejos',
                        ),
                        const SizedBox(height: 10),
                        const _DetailItem(
                          icon: Icons.qr_code_rounded,
                          text: 'Muestra la etiqueta o símbolo PET (1)',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  GcPillButton(
                    label: 'Volver a escanear',
                    isPrimary: true,
                    onPressed: () => Navigator.of(context).pushReplacementNamed(
                      AppRoutes.p16ScanProduct,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GcPillButton(
                    label: 'Ver guía manual PET',
                    onPressed: () => Navigator.of(context).pushNamed(
                      AppRoutes.gcStatePublicPetSheet,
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

/// 18 Resultado del producto (886:954) — Resultado de Visión Computacional
class P18ProductResultScreen extends StatelessWidget {
  const P18ProductResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ai = PecoxScope.of(context).lastAiResult;
    final pct = (ai.confidence * 100).toStringAsFixed(1);

    return Scaffold(
      backgroundColor: AppColors.softAlt,
      body: Column(
        children: [
          const P2Header(title: 'Resultado'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                children: [
                  ai.acceptedByStation
                      ? const PecoxStatusBadge.active(
                          'Aceptado en estación · PET 500 ml',
                        )
                      : const PecoxStatusBadge.warning(
                          'Material no admitido en estación PET',
                        ),
                  const SizedBox(height: 14),
                  PecoxSurfaceCard(
                    gradient: AppGradients.ecoWalletGradient,
                    borderColor: null,
                    borderRadius: AppRadii.xl,
                    padding: const EdgeInsets.symmetric(
                      vertical: 24,
                      horizontal: 20,
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          if (ai.imageBytes != null)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(AppRadii.md),
                              child: Image.memory(
                                ai.imageBytes!,
                                width: 110,
                                height: 110,
                                fit: BoxFit.cover,
                              ),
                            )
                          else
                            Icon(
                              ai.acceptedByStation
                                  ? Icons.local_drink_rounded
                                  : Icons.wine_bar_rounded,
                              size: 64,
                              color: AppColors.mint,
                            ),
                          const SizedBox(height: 10),
                          Text(
                            ai.acceptedByStation
                                ? 'BOTELLA PET · TIPO 1'
                                : 'CLASIFICACIÓN: ${ai.rawLabel.toUpperCase()}',
                            style: GoogleFonts.montserrat(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            ai.modelUsed,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: AppColors.mint,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    ai.detectedMaterial,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.montserrat(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ai.recommendation,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      height: 1.45,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  PecoxSurfaceCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Certeza del modelo ML',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.navy,
                              ),
                            ),
                            Text(
                              '$pct%',
                              style: GoogleFonts.montserrat(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.green,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                          child: LinearProgressIndicator(
                            value: ai.confidence.clamp(0.0, 1.0),
                            minHeight: 8,
                            backgroundColor: AppColors.pointsCard,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.green,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Calidad óptica: ${ai.imageQuality} · Brillo ${ai.brightnessScore.toStringAsFixed(0)}% · Nitidez ${ai.sharpnessScore.toStringAsFixed(0)}%\n'
                          'Ficha vinculada: ${ai.relatedSpecCode} · Pre-validación (No suma puntos)',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            height: 1.45,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  GcPillButton(
                    label: 'Buscar estación cercana',
                    isPrimary: true,
                    onPressed: () => Navigator.of(context).pushNamed(
                      AppRoutes.p10Map,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GcPillButton(
                    label: 'Ver ficha técnica PET',
                    onPressed: () => Navigator.of(context).pushNamed(
                      AppRoutes.gcStatePublicPetSheet,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const GcCitizenBottomNav(currentIndex: 2),
    );
  }
}
