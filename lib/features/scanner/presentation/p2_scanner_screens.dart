import 'dart:math' as math;
import 'dart:ui' show FontFeature;
import 'package:confetti/confetti.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/state/pecox_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/gc_bottom_nav.dart';
import '../../../shared/widgets/gc_pill_button.dart';
import '../../../shared/widgets/p2_common_widgets.dart';
import '../../../shared/widgets/pecox_feedback.dart';
import '../../../shared/widgets/pecox_live_camera_dialog.dart';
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
          onPressed: () async {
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
            final ok = await state.claimTicketWithBackend(code);
            if (!context.mounted) return;
            Navigator.of(context).pushNamed(
              ok ? AppRoutes.p13QrValidating : AppRoutes.p14QrError,
            );
          },
        ),
      ],
    ),
  );
}

/// 12 Escáner QR con Cámara Real en Vivo (Webcam Laptop y Cámara Móvil) (886:848)
class P12ScanQrScreen extends StatefulWidget {
  const P12ScanQrScreen({super.key});

  @override
  State<P12ScanQrScreen> createState() => _P12ScanQrScreenState();
}

class _P12ScanQrScreenState extends State<P12ScanQrScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scanController;
  final MobileScannerController _qrController = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    returnImage: false,
  );
  bool _processingScan = false;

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
    _qrController.dispose();
    super.dispose();
  }

  Future<void> _onBarcodeDetected(BarcodeCapture capture) async {
    if (_processingScan) return;
    String? detected;
    for (final b in capture.barcodes) {
      final raw = b.rawValue?.trim();
      if (raw != null && raw.isNotEmpty) {
        detected = raw;
        break;
      }
    }
    if (detected == null) return;

    setState(() => _processingScan = true);
    HapticFeedback.mediumImpact();
    await _qrController.stop();
    if (!mounted) return;

    final state = PecoxScope.of(context);
    final ok = await state.claimTicketWithBackend(detected);
    if (!mounted) return;

    await Navigator.of(context).pushNamed(
      ok ? AppRoutes.p13QrValidating : AppRoutes.p14QrError,
    );

    if (!mounted) return;
    setState(() => _processingScan = false);
    await _qrController.start();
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
                    'Acerca el código QR de la estación PECOX a la cámara de tu laptop o celular.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 18),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.xl),
                    child: Container(
                      height: 280,
                      width: double.infinity,
                      color: AppColors.navy,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
                            child: MobileScanner(
                              controller: _qrController,
                              onDetect: _onBarcodeDetected,
                              errorBuilder: (context, error, _) {
                                return Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.videocam_off_rounded,
                                        color: AppColors.mint,
                                        size: 42,
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        'Acepta el permiso de cámara en tu navegador o dispositivo para escanear códigos QR.',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.inter(
                                          fontSize: 12,
                                          height: 1.4,
                                          color: AppColors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      GcPillButton(
                                        label: 'Activar cámara',
                                        isPrimary: true,
                                        onPressed: () => _qrController.start(),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                          IgnorePointer(
                            child: Container(
                              width: 196,
                              height: 196,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppColors.mint,
                                  width: 2.5,
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppRadii.lg,
                                ),
                              ),
                            ),
                          ),
                          IgnorePointer(
                            child: AnimatedBuilder(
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
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  PecoxStatusBadge.active(
                    _processingScan
                        ? 'Validando código QR...'
                        : 'Cámara QR activa en tiempo real',
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Mantén el código frente al lente. La lectura es automática.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 20),
                  GcPillButton(
                    label: 'Cambiar cámara (Frontal / Trasera)',
                    icon: LucideIcons.camera,
                    onPressed: () => _qrController.switchCamera(),
                  ),
                  const SizedBox(height: 12),
                  GcPillButton(
                    label: 'Ingresar código manual',
                    icon: LucideIcons.qrCode,
                    isPrimary: true,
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
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              child: Column(
                children: [
                  Container(
                    width: 92,
                    height: 92,
                    decoration: BoxDecoration(
                      gradient: AppGradients.ecoWalletGradient,
                      shape: BoxShape.circle,
                      boxShadow: AppShadows.heroShadow,
                      border: Border.all(
                        color: AppColors.mintGlow.withValues(alpha: 0.6),
                        width: 2.5,
                      ),
                    ),
                    child: const Icon(
                      LucideIcons.check,
                      size: 46,
                      color: AppColors.white,
                    ),
                  )
                      .animate()
                      .scale(
                        begin: const Offset(0.6, 0.6),
                        end: const Offset(1.0, 1.0),
                        duration: 500.ms,
                        curve: Curves.easeOutBack,
                      )
                      .fadeIn(duration: 350.ms),
                  const SizedBox(height: 20),
                  Text(
                    '¡Reciclaje registrado!',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TweenAnimationBuilder<int>(
                    tween: IntTween(begin: 0, end: state.lastEarnedPoints),
                    duration: const Duration(milliseconds: 650),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      return Text(
                        '+$value pts',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 44,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1.0,
                          color: AppColors.green,
                          fontFeatures: const [FontFeature.tabularFigures()],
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
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Detalle del registro',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const _DetailItem(
                          icon: LucideIcons.recycle,
                          text: 'Material: Botella PET (500 ml)',
                        ),
                        const SizedBox(height: 10),
                        const _DetailItem(
                          icon: LucideIcons.mapPin,
                          text: 'Estación PECOX · Nodo Principal',
                        ),
                        const SizedBox(height: 10),
                        _DetailItem(
                          icon: LucideIcons.clock,
                          text: 'Ticket ${state.lastClaimedCode} · Validado hoy',
                        ),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 140.ms, duration: 380.ms)
                      .slideY(begin: 0.06, end: 0, curve: Curves.easeOutCubic),
                  const SizedBox(height: 28),
                  GcPillButton(
                    label: 'Ir a recompensas',
                    icon: LucideIcons.gift,
                    isPrimary: true,
                    onPressed: () =>
                        Navigator.of(context).pushReplacementNamed(
                      AppRoutes.p19Rewards,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GcPillButton(
                    label: 'Volver al inicio',
                    icon: LucideIcons.house,
                    onPressed: () =>
                        Navigator.of(context).pushReplacementNamed(
                      AppRoutes.p09Home,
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

  Future<void> _captureFromLiveCamera() async {
    final shot = await PecoxLiveCameraDialog.show(context);
    if (shot == null || !mounted) return;
    setState(() => _previewBytes = shot.bytes);

    final state = PecoxScope.of(context);
    final isClearAndValid = await state.classifyWasteImage(
      imageBytes: shot.bytes,
      filenameHint: shot.filename,
    );
    if (!mounted) return;
    Navigator.of(context).pushNamed(
      isClearAndValid ? AppRoutes.p18ProductResult : AppRoutes.p17ProductHelp,
    );
  }

  Future<void> _pickAndClassify(ImageSource source) async {
    if (source == ImageSource.camera) {
      await _captureFromLiveCamera();
      return;
    }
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
        'Cámara no disponible en este navegador. Usa la opción "Subir foto".',
      );
    }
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
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          child: Image.asset(
                                            'assets/images/onboarding_pet.jpg',
                                            width: 112,
                                            height: 112,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          'BOTELLA PET 500 ml',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.green,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          'Toca para capturar foto',
                                          style: GoogleFonts.inter(
                                            fontSize: 11.5,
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
                        label: 'Open-Set IA · TinyCLIP',
                        tone: PecoxStatusTone.neutral,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Coloca una sola botella dentro del marco para evitar opacidad.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 12.5,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 20),
                  GcPillButton(
                    label: 'Tomar foto con cámara',
                    icon: LucideIcons.camera,
                    isPrimary: true,
                    onPressed: () => _pickAndClassify(ImageSource.camera),
                  ),
                  const SizedBox(height: 12),
                  GcPillButton(
                    label: 'Subir foto desde dispositivo',
                    icon: LucideIcons.upload,
                    onPressed: () => _pickAndClassify(ImageSource.gallery),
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

/// 17 Producto · ayuda y recuperación cuando es opaca o fuera de categoría (886:941)
class P17ProductHelpScreen extends StatefulWidget {
  const P17ProductHelpScreen({super.key});

  @override
  State<P17ProductHelpScreen> createState() => _P17ProductHelpScreenState();
}

class _P17ProductHelpScreenState extends State<P17ProductHelpScreen> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _retryPickAndClassify(ImageSource source) async {
    if (source == ImageSource.camera) {
      final shot = await PecoxLiveCameraDialog.show(context);
      if (shot == null || !mounted) return;
      final state = PecoxScope.of(context);
      final isValidMaterial = await state.classifyWasteImage(
        imageBytes: shot.bytes,
        filenameHint: shot.filename,
      );
      if (!mounted) return;
      if (isValidMaterial) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.p18ProductResult);
      } else {
        setState(() {});
      }
      return;
    }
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

      final state = PecoxScope.of(context);
      final isValidMaterial = await state.classifyWasteImage(
        imageBytes: bytes,
        filenameHint: file.name,
      );
      if (!mounted) return;
      if (isValidMaterial) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.p18ProductResult);
      } else {
        setState(() {});
      }
    } catch (_) {
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(AppRoutes.p16ScanProduct);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = PecoxScope.of(context);
    final ai = state.lastAiResult;
    final isOutOfCategory =
        ai.imageQuality == 'OPTIMA' && ai.rawLabel == 'no_apto';
    final pct = (ai.confidence * 100).toStringAsFixed(1);

    return Scaffold(
      backgroundColor: AppColors.softAlt,
      body: Column(
        children: [
          P2Header(
            title: isOutOfCategory
                ? 'Objeto fuera de categoría'
                : 'Mejora la detección',
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                children: [
                  isOutOfCategory
                      ? const PecoxStatusBadge.error(
                          'No corresponde a ningún envase reciclable',
                        )
                      : const PecoxStatusBadge.warning(
                          'Poca iluminación / Imagen opaca',
                        ),
                  const SizedBox(height: 14),
                  PecoxSurfaceCard(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            color: isOutOfCategory
                                ? AppColors.statusErrorBg
                                : AppColors.statusWarningBg,
                            borderRadius: BorderRadius.circular(AppRadii.md),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: ai.imageBytes != null
                              ? Image.memory(ai.imageBytes!, fit: BoxFit.cover)
                              : Icon(
                                  isOutOfCategory
                                      ? Icons.block_rounded
                                      : Icons.blur_on_rounded,
                                  size: 32,
                                  color: isOutOfCategory
                                      ? AppColors.statusError
                                      : AppColors.statusWarning,
                                ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isOutOfCategory
                                    ? ai.detectedMaterial
                                    : 'Diagnóstico del Filtro Óptico',
                                style: GoogleFonts.montserrat(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.navy,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isOutOfCategory
                                    ? '${ai.recommendation} (Certeza IA: $pct%)'
                                    : 'Brillo: ${ai.brightnessScore.toStringAsFixed(0)}% · Nitidez: ${ai.sharpnessScore.toStringAsFixed(0)}%',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  height: 1.35,
                                  fontWeight: FontWeight.w500,
                                  color: isOutOfCategory
                                      ? AppColors.statusError
                                      : AppColors.statusWarning,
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
                          isOutOfCategory
                              ? '¿Qué objetos puedes clasificar?'
                              : 'Prueba lo siguiente',
                          style: GoogleFonts.montserrat(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _DetailItem(
                          icon: Icons.local_drink_rounded,
                          text: isOutOfCategory
                              ? 'Botellas plásticas PET de 500 ml (aceptadas en estación)'
                              : 'Acerca la botella al centro del marco',
                        ),
                        const SizedBox(height: 10),
                        _DetailItem(
                          icon: isOutOfCategory
                              ? Icons.recycling_rounded
                              : Icons.wb_sunny_rounded,
                          text: isOutOfCategory
                              ? 'Envases de vidrio, latas de aluminio, papel o cajas de cartón'
                              : 'Busca una zona con mejor iluminación',
                        ),
                        const SizedBox(height: 10),
                        _DetailItem(
                          icon: Icons.center_focus_strong_rounded,
                          text: isOutOfCategory
                              ? 'Enfoca un solo envase limpio, sin personas, calzado ni paisajes'
                              : 'Limpia el lente si la imagen se ve opaca y evita reflejos',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  if (state.isClassifyingWaste)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: CircularProgressIndicator(color: AppColors.green),
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: GcPillButton(
                            label: 'Tomar de nuevo',
                            isPrimary: true,
                            onPressed: () =>
                                _retryPickAndClassify(ImageSource.camera),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GcPillButton(
                            label: 'Subir otra foto',
                            isPrimary: true,
                            onPressed: () =>
                                _retryPickAndClassify(ImageSource.gallery),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 12),
                  GcPillButton(
                    label: 'Volver a la pantalla de escaneo',
                    onPressed: () => Navigator.of(context).pushReplacementNamed(
                      AppRoutes.p16ScanProduct,
                    ),
                  ),
                  const SizedBox(height: 10),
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

/// 18 Resultado del producto (886:954) — Resultado de Visión Computacional
class P18ProductResultScreen extends StatelessWidget {
  const P18ProductResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ai = PecoxScope.of(context).lastAiResult;
    final pct = (ai.confidence * 100).toStringAsFixed(1);
    final isNonRecyclableObject = ai.rawLabel == 'no_apto';

    final LinearGradient heroGradient = ai.acceptedByStation
        ? AppGradients.ecoWalletGradient
        : (isNonRecyclableObject
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF991B1B), Color(0xFFDC2626)],
              )
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF92400E), Color(0xFFD97706)],
              ));

    final Color accentColor = ai.acceptedByStation
        ? AppColors.green
        : (isNonRecyclableObject
            ? AppColors.statusError
            : AppColors.statusWarning);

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
                  if (ai.acceptedByStation)
                    const PecoxStatusBadge.active(
                      'Aceptado en estación · PET 500 ml',
                    )
                  else if (isNonRecyclableObject)
                    const PecoxStatusBadge.error(
                      'Producto no apto · No es un envase válido',
                    )
                  else
                    const PecoxStatusBadge.warning(
                      'Material reciclable no admitido en estación PET',
                    ),
                  const SizedBox(height: 14),
                  PecoxSurfaceCard(
                    gradient: heroGradient,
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
                                  : (isNonRecyclableObject
                                      ? Icons.block_rounded
                                      : Icons.wine_bar_rounded),
                              size: 64,
                              color: AppColors.white,
                            ),
                          const SizedBox(height: 10),
                          Text(
                            ai.acceptedByStation
                                ? 'BOTELLA PET · TIPO 1'
                                : (isNonRecyclableObject
                                    ? 'RECHAZADO · OBJETO NO APTO'
                                    : 'CLASIFICACIÓN: ${ai.rawLabel.toUpperCase()}'),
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
                              color: AppColors.white.withValues(alpha: 0.85),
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
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircularPercentIndicator(
                              radius: 34,
                              lineWidth: 6.5,
                              percent: ai.confidence.clamp(0.0, 1.0),
                              animation: true,
                              animationDuration: 750,
                              circularStrokeCap: CircularStrokeCap.round,
                              backgroundColor: AppColors.borderLight,
                              progressColor: accentColor,
                              center: Text(
                                '$pct%',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: accentColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isNonRecyclableObject
                                        ? 'Certeza de rechazo ML'
                                        : 'Certeza del modelo IA',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.navy,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Ficha vinculada: ${ai.relatedSpecCode} · Pre-validación (no suma puntos)',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      height: 1.35,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _AiMetricPill(
                                label: 'Óptica',
                                value: ai.imageQuality,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _AiMetricPill(
                                label: 'Brillo',
                                value:
                                    '${ai.brightnessScore.toStringAsFixed(0)}%',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _AiMetricPill(
                                label: 'Nitidez',
                                value:
                                    '${ai.sharpnessScore.toStringAsFixed(0)}%',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 100.ms, duration: 380.ms)
                      .slideY(begin: 0.05, end: 0),
                  const SizedBox(height: 20),
                  GcPillButton(
                    label: 'Buscar estación cercana',
                    icon: LucideIcons.mapPin,
                    isPrimary: true,
                    onPressed: () =>
                        Navigator.of(context).pushNamed(AppRoutes.p10Map),
                  ),
                  const SizedBox(height: 10),
                  GcPillButton(
                    label: 'Tomar o subir otra foto',
                    icon: LucideIcons.camera,
                    onPressed: () => Navigator.of(context).pushReplacementNamed(
                      AppRoutes.p16ScanProduct,
                    ),
                  ),
                  const SizedBox(height: 10),
                  GcPillButton(
                    label: 'Ver ficha técnica PET',
                    icon: LucideIcons.bookOpen,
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

class _AiMetricPill extends StatelessWidget {
  const _AiMetricPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.canvasBg,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: AppColors.grayText,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: AppColors.navy,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
