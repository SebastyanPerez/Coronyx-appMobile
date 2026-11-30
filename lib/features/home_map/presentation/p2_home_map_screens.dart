import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/state/pecox_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/gc_bottom_nav.dart';
import '../../../shared/widgets/gc_pill_button.dart';
import '../../../shared/widgets/p2_common_widgets.dart';
import '../../../shared/widgets/pecox_eco_wallet_card.dart';
import '../../../shared/widgets/pecox_feedback.dart';
import '../../../shared/widgets/pecox_status_badge.dart';
import '../../../shared/widgets/pecox_surface_card.dart';

/// 09 Inicio mejorado (886:726)
class P09HomeScreen extends StatelessWidget {
  const P09HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = PecoxScope.of(context);
    return Scaffold(
      backgroundColor: AppColors.softAlt,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            gradient: AppGradients.ecoWalletGradient,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x28006C49),
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            LucideIcons.recycle,
                            color: AppColors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'PECOX',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                                color: AppColors.emeraldDeep,
                                height: 1.05,
                              ),
                            ),
                            Text(
                              'Red Inteligente · Piloto',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.green,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  PecoxSurfaceCard(
                    onTap: () => Navigator.of(context).pushNamed(
                      state.unreadNotificationsCount > 0
                          ? AppRoutes.p29NotificationsUnread
                          : AppRoutes.p30NotificationsRead,
                    ),
                    borderRadius: AppRadii.pill,
                    padding: const EdgeInsets.all(11),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Icon(
                          LucideIcons.bell,
                          size: 20,
                          color: AppColors.navy,
                        ),
                        if (state.unreadNotificationsCount > 0)
                          Positioned(
                            right: -1,
                            top: -1,
                            child: Container(
                              width: 9,
                              height: 9,
                              decoration: BoxDecoration(
                                color: AppColors.statusActive,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.white,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                '¡BIENVENIDO!',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.9,
                  color: AppColors.green,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Hola, ${state.userName.split(' ').first}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 16),
              PecoxEcoWalletCard(
                points: state.pointsBalance,
                goalPoints: 500,
                rewardLabel: 'Canasta básica',
                streakDays: state.streakDays,
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.p19Rewards),
              )
                  .animate()
                  .fadeIn(duration: 360.ms)
                  .slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
              const SizedBox(height: 16),
              PecoxSurfaceCard(
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.p12ScanQr),
                gradient: AppGradients.mintSurfaceGradient,
                borderColor: AppColors.borderSage,
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: AppGradients.ecoWalletGradient,
                        borderRadius: BorderRadius.circular(AppRadii.md),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x30006C49),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        LucideIcons.scanLine,
                        color: AppColors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  'Escanear QR de estación',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.navy,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.green,
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.pill),
                                ),
                                child: Text(
                                  '+50 pts',
                                  style: GoogleFonts.inter(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Deposita botellas PET de 500 ml y reclama puntos reales',
                            style: GoogleFonts.inter(
                              fontSize: 12.5,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      LucideIcons.chevronRight,
                      size: 18,
                      color: AppColors.green,
                    ),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(delay: 90.ms, duration: 360.ms)
                  .slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
              const SizedBox(height: 24),
              Text(
                'ACCIONES RÁPIDAS',
                style: GoogleFonts.inter(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _QuickActionCard(
                      icon: LucideIcons.mapPin,
                      title: 'Mapa',
                      subtitle: 'Estaciones GPS',
                      onTap: () => Navigator.of(context).pushNamed(
                        AppRoutes.p10Map,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickActionCard(
                      icon: LucideIcons.cpu,
                      title: 'IA · PET',
                      subtitle: 'Validar envase',
                      onTap: () => Navigator.of(context).pushNamed(
                        AppRoutes.p16ScanProduct,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickActionCard(
                      icon: LucideIcons.gift,
                      title: 'Premios',
                      subtitle: 'Canjea puntos',
                      onTap: () => Navigator.of(context).pushNamed(
                        AppRoutes.p19Rewards,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'RACHA E IMPACTO AMBIENTAL',
                style: GoogleFonts.inter(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _ImpactCard(
                      icon: LucideIcons.flame,
                      iconColor: AppColors.statusWarning,
                      iconBg: AppColors.statusWarningBg,
                      title: '${state.streakDays} días seguidos',
                      subtitle: '${state.bottlesCount} botellas PET válidas',
                      onTap: () => Navigator.of(context).pushNamed(
                        AppRoutes.p31Achievements,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ImpactCard(
                      icon: LucideIcons.leaf,
                      iconColor: AppColors.green,
                      iconBg: AppColors.pointsCard,
                      title: '${state.kgRecycled} kg reciclados',
                      subtitle: '${state.co2Saved} kg CO₂ evitados',
                      onTap: () => Navigator.of(context).pushNamed(
                        AppRoutes.p32EnvironmentalEd,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              PecoxSurfaceCard(
                onTap: () => Navigator.of(context).pushNamed(
                  AppRoutes.gcStatePublic,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 15,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.mintSurface,
                        borderRadius: BorderRadius.circular(AppRadii.md),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: const Icon(
                        LucideIcons.bookOpen,
                        color: AppColors.green,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Guía PET y Conocimiento PECOX',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Requisitos de botellas y preguntas frecuentes',
                            style: GoogleFonts.inter(
                              fontSize: 12.5,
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
            ],
          ),
        ),
      ),
      bottomNavigationBar: const GcCitizenBottomNav(currentIndex: 0),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PecoxSurfaceCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.pointsCard,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: AppColors.green),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: AppColors.grayText,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _ImpactCard extends StatelessWidget {
  const _ImpactCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PecoxSurfaceCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.grayText,
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _openDirections(BuildContext context, LatLng point) async {
  final uri = Uri.parse(
    'https://www.google.com/maps/search/?api=1&query=${point.latitude},${point.longitude}',
  );
  final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!launched && context.mounted) {
    PecoxFeedback.showError(
      context,
      'No se pudo abrir la aplicación de mapas.',
    );
  }
}

/// 10 Mapa mejorado con detección GPS en tiempo real (886:770)
class P10MapScreen extends StatefulWidget {
  const P10MapScreen({super.key});

  @override
  State<P10MapScreen> createState() => _P10MapScreenState();
}

class _P10MapScreenState extends State<P10MapScreen> {
  final MapController _mapController = MapController();
  int _filterIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _locateUser(silent: true);
    });
  }

  Future<void> _locateUser({bool silent = false}) async {
    final state = PecoxScope.of(context);
    final ok = await state.detectRealTimeLocation();
    if (!mounted) return;
    _mapController.move(state.selectedStation.point, 16.0);
    if (!silent) {
      if (ok) {
        PecoxFeedback.showSuccess(
          context,
          'Ubicación GPS en tiempo real actualizada.',
        );
      } else {
        PecoxFeedback.showInfo(
          context,
          'Usando ubicación de referencia (activa el permiso GPS del navegador/móvil).',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = PecoxScope.of(context);
    final allStations = state.stations;
    final stations = _filterIndex == 1
        ? allStations.where((s) => s.isActive).toList()
        : allStations;
    final safeIndex = state.selectedStationIndex.clamp(0, stations.length - 1);
    final selected = stations[safeIndex];

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          P2Header(
            title: 'Mapa de estaciones',
            trailing: InkWell(
              onTap: () => _locateUser(silent: false),
              borderRadius: BorderRadius.circular(AppRadii.pill),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.pointsCard,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      state.hasLiveGps
                          ? Icons.my_location_rounded
                          : Icons.location_searching_rounded,
                      size: 14,
                      color: AppColors.green,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      state.isLocating
                          ? 'GPS...'
                          : (state.hasLiveGps ? 'GPS Activo' : 'Mi GPS'),
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 12),
            child: P2FilterChips(
              labels: const ['Todas', 'Activas ahora', 'Solo PET 500 ml'],
              selectedIndex: _filterIndex,
              onSelected: (i) {
                HapticFeedback.selectionClick();
                setState(() => _filterIndex = i);
                state.selectStation(0);
              },
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: selected.point,
                    initialZoom: 15.8,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://a.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}@2x.png',
                      userAgentPackageName: 'com.pecox.app',
                    ),
                    MarkerLayer(
                      markers: [
                        // Pin de ubicación actual del usuario en tiempo real
                        Marker(
                          point: state.userLocation,
                          width: 42,
                          height: 42,
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF2563EB).withValues(
                                alpha: 0.22,
                              ),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: const Color(0xFF2563EB),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.white,
                                  width: 2.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                        ...List.generate(stations.length, (index) {
                          final station = stations[index];
                          final isSelected = index == safeIndex;
                          return Marker(
                            point: station.point,
                            width: 48,
                            height: 48,
                            child: GestureDetector(
                              onTap: () {
                                HapticFeedback.lightImpact();
                                state.selectStation(index);
                              },
                              child: AnimatedScale(
                                scale: isSelected ? 1.15 : 0.95,
                                duration: const Duration(milliseconds: 180),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? (station.isActive
                                            ? AppColors.green
                                            : AppColors.statusError)
                                        : AppColors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: station.isActive
                                          ? AppColors.green
                                          : AppColors.statusError,
                                      width: 2.5,
                                    ),
                                    boxShadow: AppShadows.cardShadow,
                                  ),
                                  child: Icon(
                                    Icons.recycling_rounded,
                                    size: 22,
                                    color: isSelected
                                        ? AppColors.white
                                        : (station.isActive
                                            ? AppColors.green
                                            : AppColors.statusError),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ],
                ),
                DraggableScrollableSheet(
                  initialChildSize: 0.42,
                  minChildSize: 0.28,
                  maxChildSize: 0.62,
                  builder: (context, scrollController) {
                    return Container(
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                        boxShadow: AppShadows.navShadow,
                      ),
                      child: ListView(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                        children: [
                          Center(
                            child: Container(
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: AppColors.borderSage,
                                borderRadius: BorderRadius.circular(
                                  AppRadii.pill,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              selected.isActive
                                  ? const PecoxStatusBadge.active(
                                      'Estación Activa',
                                    )
                                  : const PecoxStatusBadge.error(
                                      'Fuera de servicio',
                                    ),
                              const Spacer(),
                              Text(
                                selected.distance,
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.green,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            selected.name,
                            style: GoogleFonts.montserrat(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            selected.zone,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: 14),
                          PecoxSurfaceCard(
                            gradient: AppGradients.mintSurfaceGradient,
                            borderColor: AppColors.borderSage,
                            boxShadow: null,
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.local_drink_rounded,
                                  color: AppColors.green,
                                  size: 22,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Acepta únicamente botellas PET de 500 ml vacías y limpias (+50 pts c/u).',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.navy,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: GcPillButton(
                                  label: 'Ver detalle',
                                  onPressed: () =>
                                      Navigator.of(context).pushNamed(
                                    AppRoutes.p11PointDetail,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: GcPillButton(
                                  label: 'Escanear QR',
                                  isPrimary: true,
                                  onPressed: selected.isActive
                                      ? () => Navigator.of(context).pushNamed(
                                            AppRoutes.p12ScanQr,
                                          )
                                      : () => PecoxFeedback.showInfo(
                                            context,
                                            'Esta estación está fuera de servicio temporalmente.',
                                          ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const GcCitizenBottomNav(currentIndex: 1),
    );
  }
}

/// 11 Detalle del punto (886:809)
class P11PointDetailScreen extends StatelessWidget {
  const P11PointDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final station = PecoxScope.of(context).selectedStation;

    return Scaffold(
      backgroundColor: AppColors.softAlt,
      body: Column(
        children: [
          const P2Header(title: 'Detalle de estación'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PecoxSurfaceCard(
                    gradient: AppGradients.ecoWalletGradient,
                    borderColor: null,
                    borderRadius: AppRadii.xl,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(
                                  AppRadii.pill,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: const BoxDecoration(
                                      color: AppColors.mint,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Estación Activa',
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            const Icon(
                              Icons.recycling_rounded,
                              color: AppColors.mint,
                              size: 28,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          station.name,
                          style: GoogleFonts.montserrat(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${station.distance} · ${station.zone}',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: AppColors.white.withValues(alpha: 0.9),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(
                              Icons.schedule_rounded,
                              size: 16,
                              color: AppColors.mint,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              station.schedule,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.mint,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'REQUISITOS DE BOTELLA (MVP PET)',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const _RequirementRow(
                    icon: Icons.local_drink_rounded,
                    title: 'Solo plástico PET de 500 ml',
                    subtitle:
                        'Botellas estándar de agua o gaseosa (no vidrio ni latas).',
                  ),
                  const SizedBox(height: 10),
                  const _RequirementRow(
                    icon: Icons.water_drop_outlined,
                    title: 'Vacía y sin líquido',
                    subtitle:
                        'La estación valida el peso exacto antes de abrir la compuerta.',
                  ),
                  const SizedBox(height: 10),
                  const _RequirementRow(
                    icon: Icons.verified_rounded,
                    title: 'Presiona "Recibir QR" en la máquina',
                    subtitle:
                        'Al terminar, escanea el código generado para sumar tus puntos.',
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: GcPillButton(
                          label: 'Cómo llegar',
                          onPressed: () =>
                              _openDirections(context, station.point),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GcPillButton(
                          label: 'Escanear QR aquí',
                          isPrimary: true,
                          onPressed: () => Navigator.of(context).pushNamed(
                            AppRoutes.p12ScanQr,
                          ),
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
      bottomNavigationBar: const GcCitizenBottomNav(currentIndex: 1),
    );
  }
}

class _RequirementRow extends StatelessWidget {
  const _RequirementRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return PecoxSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.pointsCard,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: AppColors.green),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
