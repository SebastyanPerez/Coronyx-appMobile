import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import 'gc_pill_button.dart';

class CapturedCameraPhoto {
  const CapturedCameraPhoto({
    required this.bytes,
    required this.filename,
  });

  final Uint8List bytes;
  final String filename;
}

/// Visor modal de cámara en vivo compatible con Laptop Web (webcam vía getUserMedia),
/// PWA Móvil y Android/iOS nativo (`enableAudio: false` para pedir solo permiso de cámara).
class PecoxLiveCameraDialog extends StatefulWidget {
  const PecoxLiveCameraDialog({super.key});

  static Future<CapturedCameraPhoto?> show(BuildContext context) {
    return showDialog<CapturedCameraPhoto>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PecoxLiveCameraDialog(),
    );
  }

  @override
  State<PecoxLiveCameraDialog> createState() => _PecoxLiveCameraDialogState();
}

class _PecoxLiveCameraDialogState extends State<PecoxLiveCameraDialog> {
  List<CameraDescription> _cameras = const [];
  int _selectedIdx = 0;
  CameraController? _controller;
  bool _initializing = true;
  bool _capturing = false;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _setupCameras();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _setupCameras() async {
    setState(() {
      _initializing = true;
      _errorMsg = null;
    });
    try {
      final list = await availableCameras();
      if (!mounted) return;
      if (list.isEmpty) {
        setState(() {
          _initializing = false;
          _errorMsg =
              'No se detectó ninguna cámara conectada en este dispositivo.';
        });
        return;
      }
      _cameras = list;
      // En celular preferimos la cámara trasera; en laptop usa la webcam disponible
      final backIdx = list.indexWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
      );
      _selectedIdx = backIdx >= 0 ? backIdx : 0;
      await _initController(_cameras[_selectedIdx]);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _initializing = false;
        _errorMsg =
            'Permiso de cámara denegado o cámara ocupada por otra aplicación. Habilita el permiso en el ícono del candado del navegador.';
      });
    }
  }

  Future<void> _initController(CameraDescription desc) async {
    final prev = _controller;
    _controller = null;
    await prev?.dispose();

    final ctrl = CameraController(
      desc,
      ResolutionPreset.medium,
      enableAudio: false,
    );
    try {
      await ctrl.initialize();
      if (!mounted) {
        await ctrl.dispose();
        return;
      }
      setState(() {
        _controller = ctrl;
        _initializing = false;
        _errorMsg = null;
      });
    } catch (_) {
      await ctrl.dispose();
      if (!mounted) return;
      setState(() {
        _initializing = false;
        _errorMsg =
            'No se pudo iniciar la cámara. Verifica que hayas aceptado el permiso del navegador.';
      });
    }
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2 || _initializing) return;
    setState(() => _initializing = true);
    _selectedIdx = (_selectedIdx + 1) % _cameras.length;
    await _initController(_cameras[_selectedIdx]);
  }

  Future<void> _capturePhoto() async {
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized || _capturing) return;
    setState(() => _capturing = true);
    try {
      final XFile shot = await ctrl.takePicture();
      final bytes = await shot.readAsBytes();
      if (!mounted) return;
      Navigator.of(context).pop(
        CapturedCameraPhoto(
          bytes: bytes,
          filename: shot.name.isNotEmpty ? shot.name : 'captura_camara.jpg',
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _capturing = false;
        _errorMsg = 'No se pudo capturar la imagen. Intenta nuevamente.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.xl),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.photo_camera_rounded,
                    color: AppColors.green,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Cámara PECOX en vivo',
                      style: GoogleFonts.montserrat(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                  if (_cameras.length > 1)
                    IconButton(
                      onPressed: _switchCamera,
                      icon: const Icon(
                        Icons.cameraswitch_rounded,
                        color: AppColors.green,
                      ),
                    ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.lg),
                child: Container(
                  height: 310,
                  width: double.infinity,
                  color: AppColors.navy,
                  child: _initializing
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const CircularProgressIndicator(
                              color: AppColors.mint,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Activando cámara...',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: AppColors.white,
                              ),
                            ),
                          ],
                        )
                      : (_errorMsg != null
                          ? Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.videocam_off_rounded,
                                    color: AppColors.mint,
                                    size: 42,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    _errorMsg!,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.inter(
                                      fontSize: 13,
                                      height: 1.4,
                                      color: AppColors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  GcPillButton(
                                    label: 'Reintentar cámara',
                                    isPrimary: true,
                                    onPressed: _setupCameras,
                                  ),
                                ],
                              ),
                            )
                          : Stack(
                              fit: StackFit.expand,
                              alignment: Alignment.center,
                              children: [
                                FittedBox(
                                  fit: BoxFit.cover,
                                  clipBehavior: Clip.hardEdge,
                                  child: SizedBox(
                                    width: _controller!
                                            .value.previewSize?.height ??
                                        320,
                                    height:
                                        _controller!.value.previewSize?.width ??
                                            320,
                                    child: CameraPreview(_controller!),
                                  ),
                                ),
                                Center(
                                  child: Container(
                                    width: 190,
                                    height: 220,
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: AppColors.mint,
                                        width: 2.2,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        AppRadii.lg,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            )),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Centra un solo envase bien iluminado dentro del recuadro verde.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 16),
              if (_errorMsg == null && !_initializing)
                GcPillButton(
                  label: _capturing ? 'Capturando...' : 'Capturar foto ahora',
                  isPrimary: true,
                  onPressed: _capturePhoto,
                ),
              const SizedBox(height: 8),
              GcPillButton(
                label: 'Cancelar',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
