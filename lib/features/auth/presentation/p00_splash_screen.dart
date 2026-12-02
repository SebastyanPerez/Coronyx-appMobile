import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';

class P00SplashScreen extends StatefulWidget {
  const P00SplashScreen({super.key});

  @override
  State<P00SplashScreen> createState() => _P00SplashScreenState();
}

class _P00SplashScreenState extends State<P00SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2500),
  );
  Timer? _transition;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_transition != null) return;

    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _intro.value = 1;
    } else {
      _intro.forward();
    }

    _transition = Timer(const Duration(seconds: 5), _openOnboarding);
  }

  void _openOnboarding() {
    if (mounted && ModalRoute.isCurrentOf(context) == true) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.onboarding);
    }
  }

  @override
  void dispose() {
    _transition?.cancel();
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F7E9),
        body: LayoutBuilder(
          builder: (context, bounds) {
            final compact = bounds.maxHeight < 580;
            return Stack(
              fit: StackFit.expand,
              children: [
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFFF8F7E9),
                        Color(0xFFF6F7EB),
                        Color(0xFFE9F1E2),
                      ],
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: ExcludeSemantics(
                    child: SizedBox(
                      height: math.min(bounds.maxHeight * .51, 353),
                      width: double.infinity,
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _RecyclingLandscapePainter(
                            intro: _intro,
                            reduceMotion: reduceMotion,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Align(
                    alignment: const Alignment(0, -.31),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: _BrandReveal(
                        intro: _intro,
                        reduceMotion: reduceMotion,
                        compact: compact,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BrandReveal extends StatelessWidget {
  const _BrandReveal({
    required this.intro,
    required this.reduceMotion,
    required this.compact,
  });

  final Animation<double> intro;
  final bool reduceMotion;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final markSize = compact ? 60.0 : 76.0;

    return Semantics(
      header: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Reveal(
            animation: intro,
            reduceMotion: reduceMotion,
            start: .04,
            end: .34,
            scaleFrom: .64,
            child: ExcludeSemantics(
              child: Container(
                width: markSize,
                height: markSize,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.emeraldRich, AppColors.emeraldDeep],
                  ),
                  borderRadius: BorderRadius.circular(markSize * .32),
                  border: Border.all(color: AppColors.green),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x30064E3B),
                      blurRadius: 23,
                      offset: Offset(0, 9),
                    ),
                  ],
                ),
                child: Icon(
                  LucideIcons.recycle,
                  size: markSize * .53,
                  color: AppColors.mint,
                ),
              ),
            ),
          ),
          SizedBox(height: compact ? 12 : 17),
          _Reveal(
            animation: intro,
            reduceMotion: reduceMotion,
            start: .23,
            end: .51,
            child: Text(
              'PECOX',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.emeraldDeep,
                fontSize: compact ? 43 : 56,
                fontWeight: FontWeight.w800,
                letterSpacing: -2.3,
                height: 1.05,
              ),
            ),
          ),
          const SizedBox(height: 8),
          _Reveal(
            animation: intro,
            reduceMotion: reduceMotion,
            start: .35,
            end: .63,
            child: Text(
              'Estaciones inteligentes de reciclaje',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: AppColors.emeraldRich,
                fontSize: compact ? 14 : 16,
                fontWeight: FontWeight.w500,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Reveal extends StatelessWidget {
  const _Reveal({
    required this.animation,
    required this.reduceMotion,
    required this.start,
    required this.end,
    required this.child,
    this.scaleFrom = 1,
  });

  final Animation<double> animation;
  final bool reduceMotion;
  final double start;
  final double end;
  final double scaleFrom;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (reduceMotion) return child;

    final curve = Interval(start, end, curve: Curves.easeOutCubic);
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final progress = curve.transform(animation.value);
        return Opacity(
          opacity: progress,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - progress)),
            child: Transform.scale(
              scale: scaleFrom + (1 - scaleFrom) * progress,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

/// Paisaje original de la estación, dibujado en capas para animar la entrada.
class _RecyclingLandscapePainter extends CustomPainter {
  _RecyclingLandscapePainter({required this.intro, required this.reduceMotion})
    : super(repaint: reduceMotion ? null : intro);

  final Animation<double> intro;
  final bool reduceMotion;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final progress = reduceMotion ? 1.0 : intro.value;
    final arrival = const Interval(
      0,
      .58,
      curve: Curves.easeOutCubic,
    ).transform(progress);

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / 440, size.height / 330);

    // El sol y la estación se asientan sobre un paisaje en capas.
    final glow = Paint()
      ..shader =
          const RadialGradient(
            colors: [Color(0xF8FFF1BB), Color(0x00FFF1BB)],
            stops: [.18, 1],
          ).createShader(
            Rect.fromCircle(center: const Offset(343, 84), radius: 91),
          );
    canvas.drawCircle(const Offset(343, 84), 91, glow);
    canvas.drawCircle(
      Offset(343, 84 + 14 * (1 - arrival)),
      21,
      Paint()..color = const Color(0xFFF5DEA2),
    );

    final distantHills = Path()
      ..moveTo(0, 157)
      ..cubicTo(69, 146, 95, 114, 140, 119)
      ..cubicTo(171, 122, 197, 145, 224, 145)
      ..cubicTo(263, 145, 278, 111, 323, 113)
      ..cubicTo(362, 115, 398, 148, 440, 144)
      ..lineTo(440, 330)
      ..lineTo(0, 330)
      ..close();
    canvas.drawPath(distantHills, Paint()..color = const Color(0xFFDCE8CB));

    final hills = Path()
      ..moveTo(0, 182)
      ..cubicTo(46, 156, 105, 151, 158, 165)
      ..cubicTo(207, 179, 227, 185, 275, 172)
      ..cubicTo(339, 154, 390, 147, 440, 179)
      ..lineTo(440, 330)
      ..lineTo(0, 330)
      ..close();
    canvas.drawPath(hills, Paint()..color = const Color(0xFFB7D0AC));

    final meadow = Path()
      ..moveTo(0, 213)
      ..cubicTo(81, 216, 120, 177, 189, 188)
      ..cubicTo(260, 206, 304, 209, 363, 187)
      ..cubicTo(396, 175, 422, 178, 440, 188)
      ..lineTo(440, 330)
      ..lineTo(0, 330)
      ..close();
    canvas.drawPath(meadow, Paint()..color = const Color(0xFF9EC49A));

    final foreground = Path()
      ..moveTo(0, 265)
      ..cubicTo(115, 211, 200, 251, 284, 243)
      ..cubicTo(357, 237, 408, 214, 440, 218)
      ..lineTo(440, 330)
      ..lineTo(0, 330)
      ..close();
    canvas.drawPath(
      foreground,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF81AB82), Color(0xFF62956E)],
        ).createShader(const Rect.fromLTWH(0, 220, 440, 110)),
    );

    final walkway = Path()
      ..moveTo(272, 236)
      ..cubicTo(224, 255, 268, 277, 138, 330)
      ..lineTo(273, 330)
      ..cubicTo(344, 277, 273, 258, 307, 236)
      ..close();
    canvas.drawPath(walkway, Paint()..color = const Color(0xFFE3E5BC));

    _drawTree(canvas, const Offset(68, 217), .79, const Color(0xFF518B68));
    _drawTree(canvas, const Offset(102, 216), .55, const Color(0xFF6AA076));
    _drawTree(canvas, const Offset(386, 199), .56, const Color(0xFF6AA076));
    _drawTree(canvas, const Offset(415, 201), .77, const Color(0xFF59936D));
    _drawGrass(canvas, const Offset(46, 285), .95);
    _drawGrass(canvas, const Offset(101, 310), .68);
    _drawGrass(canvas, const Offset(373, 272), .76);
    _drawGrass(canvas, const Offset(393, 301), 1);

    final stationEntry = const Interval(
      .11,
      .56,
      curve: Curves.easeOutCubic,
    ).transform(progress);
    canvas.save();
    canvas.translate(284, 234 + 12 * (1 - stationEntry));
    canvas.scale(.9 + .1 * stationEntry);
    _drawStation(canvas, progress);
    canvas.restore();

    canvas.restore();
  }

  void _drawTree(Canvas canvas, Offset origin, double scale, Color canopy) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(scale);
    canvas.drawOval(
      const Rect.fromLTWH(-22, -3, 47, 10),
      Paint()..color = const Color(0x29536E46),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(-3, -35, 4, 1, const Radius.circular(3)),
      Paint()..color = const Color(0xFF726D49),
    );
    final leaves = Path()
      ..moveTo(-21, -26)
      ..cubicTo(-32, -33, -28, -51, -15, -55)
      ..cubicTo(-20, -70, 5, -80, 16, -61)
      ..cubicTo(31, -61, 35, -38, 21, -31)
      ..cubicTo(14, -19, -11, -17, -21, -26)
      ..close();
    canvas.drawPath(leaves, Paint()..color = canopy);
    canvas.drawOval(
      const Rect.fromLTWH(-15, -62, 16, 23),
      Paint()..color = const Color(0x20DDF0B9),
    );
    canvas.restore();
  }

  void _drawGrass(Canvas canvas, Offset origin, double scale) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(scale);
    final blades = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(-2, -9, -10, -12)
      ..moveTo(0, 0)
      ..quadraticBezierTo(1, -12, 4, -18)
      ..moveTo(0, 0)
      ..quadraticBezierTo(6, -8, 12, -10);
    canvas.drawPath(
      blades,
      Paint()
        ..color = const Color(0xFF427958)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2.2,
    );
    canvas.restore();
  }

  void _drawStation(Canvas canvas, double progress) {
    canvas.drawOval(
      const Rect.fromLTWH(-63, -8, 133, 25),
      Paint()..color = const Color(0x33829B6A),
    );

    final casingSide = Path()
      ..moveTo(36, -131)
      ..lineTo(56, -118)
      ..quadraticBezierTo(62, -114, 62, -103)
      ..lineTo(62, -13)
      ..quadraticBezierTo(62, -5, 55, -2)
      ..lineTo(35, 5)
      ..close();
    canvas.drawPath(casingSide, Paint()..color = const Color(0xFF20564A));

    final outline = RRect.fromLTRBR(
      -53,
      -134,
      43,
      6,
      const Radius.circular(14),
    );
    canvas.drawRRect(outline, Paint()..color = AppColors.emeraldDeep);
    canvas.drawRRect(
      outline.deflate(3),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF387C65), Color(0xFF246452)],
        ).createShader(outline.outerRect),
    );

    final panel = RRect.fromLTRBR(-37, -115, 27, -49, const Radius.circular(9));
    canvas.drawRRect(panel, Paint()..color = const Color(0xFFE8EDCC));
    canvas.drawRRect(
      RRect.fromLTRBR(-27, -106, 17, -79, const Radius.circular(5)),
      Paint()..color = AppColors.emeraldDeep,
    );
    final lit = const Interval(
      .33,
      .69,
      curve: Curves.easeOutCubic,
    ).transform(progress);
    canvas.drawCircle(
      const Offset(-17, -92),
      3,
      Paint()
        ..color = Color.lerp(const Color(0xFF447B66), AppColors.mint, lit)!,
    );
    canvas.drawRRect(
      RRect.fromLTRBR(-9, -94, 9, -90, const Radius.circular(2)),
      Paint()..color = AppColors.mintGlow.withValues(alpha: .4 + .6 * lit),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(-25, -70, 15, -58, const Radius.circular(5)),
      Paint()..color = const Color(0xFF4B6953),
    );

    final leaf = Path()
      ..moveTo(-15, -15)
      ..cubicTo(-18, -32, -4, -40, 10, -37)
      ..cubicTo(8, -24, 2, -14, -15, -15)
      ..close();
    canvas.drawPath(leaf, Paint()..color = const Color(0xFFC2E6AE));
    canvas.drawLine(
      const Offset(-19, -11),
      const Offset(2, -31),
      Paint()
        ..color = const Color(0xFF246452)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _RecyclingLandscapePainter oldDelegate) =>
      intro != oldDelegate.intro || reduceMotion != oldDelegate.reduceMotion;
}
