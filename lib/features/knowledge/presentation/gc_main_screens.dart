import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/state/pecox_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/gc_bottom_nav.dart';
import '../../../shared/widgets/gc_header.dart';
import '../../../shared/widgets/gc_info_box.dart';
import '../../../shared/widgets/gc_knowledge_card.dart';
import '../../../shared/widgets/gc_pill_button.dart';
import '../../../shared/widgets/pecox_surface_card.dart';

/// GC 01 Centro de conocimiento (1203:828)
class Gc01CenterScreen extends StatelessWidget {
  const Gc01CenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = PecoxScope.of(context);
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      body: Column(
        children: [
          const GcHeader(title: 'Conocimiento PECOX'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SESIÓN ACTIVA · ${state.roleDisplayBadge} (${state.teamUserArea.toUpperCase()})',
                    style: AppTypography.pageEyebrow,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Hola, ${state.teamUserName}',
                    style: AppTypography.pageTitle,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Centro de Gestión del Conocimiento · Guías y experiencias operativas.',
                    style: AppTypography.pageSubtitle,
                  ),
                  const SizedBox(height: 16),
                  PecoxSurfaceCard(
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.gcStateSearch,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          LucideIcons.search,
                          size: 19,
                          color: AppColors.green,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Buscar material o procedimiento...',
                            style: AppTypography.pageSubtitle,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _GcFilterTab(
                          label: 'Biblioteca',
                          isSelected: true,
                          onTap: () {},
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _GcFilterTab(
                          label: 'Pendientes (1)',
                          isSelected: false,
                          onTap: () => Navigator.of(context).pushNamed(
                            AppRoutes.gcStatePending,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  GcKnowledgeCard(
                    tipo: 'MATERIALES · APROBADA',
                    titulo: 'Criterios para recibir PET',
                    detalle: 'Andrea Vega · v1.2 · público',
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.gc02Sheet,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GcKnowledgeCard(
                    tipo: 'MANTENIMIENTO · LECCIÓN',
                    titulo: 'Resolver un atasco de recepción',
                    detalle: 'Rosa Huamán · v1.0 · interno',
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.gcStateLesson,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GcKnowledgeCard(
                    tipo: 'ATENCIÓN · PREGUNTA FRECUENTE',
                    titulo: '¿Por qué se rechaza un artículo?',
                    detalle: 'Equipo de atención · v1.0',
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.gcStateFaq,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GcPillButton(
                    label: 'Registrar una experiencia',
                    isPrimary: true,
                    onPressed: () => Navigator.of(context).pushNamed(
                      AppRoutes.gc03RegisterExperience,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const GcTeamBottomNav(currentIndex: 0),
    );
  }
}

/// GC 02 Ficha de conocimiento (1203:906)
class Gc02SheetScreen extends StatelessWidget {
  const Gc02SheetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          const GcHeader(title: 'Ficha de conocimiento'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('MAT-PET-01 · APROBADA', style: AppTypography.pageEyebrow),
                  const SizedBox(height: 12),
                  Text(
                    'Criterios para recibir PET',
                    style: AppTypography.pageTitle,
                  ),
                  const SizedBox(height: 12),
                  const GcInfoBox(
                    title: 'VERSIÓN 1.2 · CONTENIDO PÚBLICO',
                    body: 'Responsable: Andrea Vega\n'
                        'Revisión: 10 nov 2026 · próxima: 10 dic 2026',
                  ),
                  const SizedBox(height: 12),
                  Text('ANTES DE DEPOSITAR', style: AppTypography.boxTitle),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _StepRow(
                          numLabel: '01',
                          text: 'Vacía por completo la botella.',
                        ),
                        const SizedBox(height: 10),
                        _StepRow(
                          numLabel: '02',
                          text: 'Entrégala limpia y seca.',
                        ),
                        const SizedBox(height: 10),
                        _StepRow(
                          numLabel: '03',
                          text: 'Introduce una pieza a la vez.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const GcInfoBox(
                    title: 'Revisa los límites de la estación',
                    body:
                        'El tamaño y el estado del material deben cumplir la ficha técnica vigente.',
                  ),
                  const SizedBox(height: 12),
                  const GcInfoBox(
                    title: 'Trazabilidad',
                    body: 'Fuente: estándar operativo PECOX\n'
                        'Categoría: materiales y calidad\n'
                        'Estado anterior: versión 1.1 reemplazada',
                  ),
                  const SizedBox(height: 12),
                  GcPillButton(
                    label: 'Ver responsable y conocimientos',
                    onPressed: () => Navigator.of(context).pushNamed(
                      AppRoutes.gc04KnowledgeMap,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GcPillButton(
                    label: 'Me fue útil',
                    isPrimary: true,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('¡Gracias por tu valoración!'),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const GcTeamBottomNav(currentIndex: 0),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.numLabel, required this.text});

  final String numLabel;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 28,
          child: Text(numLabel, style: AppTypography.boxTitle),
        ),
        Expanded(child: Text(text, style: AppTypography.boxBody)),
      ],
    );
  }
}

/// GC 03 Registrar y revisar experiencia (1203:970)
class Gc03RegisterExperienceScreen extends StatelessWidget {
  const Gc03RegisterExperienceScreen({
    super.key,
    this.isReviewMode = false,
  });

  final bool isReviewMode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          const GcHeader(title: 'Registrar experiencia'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'BORRADOR · MANTENIMIENTO',
                    style: AppTypography.pageEyebrow,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Comparte lo que aprendiste',
                    style: AppTypography.pageTitle,
                  ),
                  const SizedBox(height: 12),
                  const _GcFieldBox(
                    label: 'TÍTULO',
                    value: 'Atasco por una botella con líquido',
                  ),
                  const SizedBox(height: 12),
                  const _GcFieldBox(
                    label: 'PROBLEMA Y CAUSA',
                    value:
                        'El ingreso se detuvo. Se encontró una botella con líquido en la recepción.',
                  ),
                  const SizedBox(height: 12),
                  const _GcFieldBox(
                    label: 'SOLUCIÓN APLICADA',
                    value:
                        'Se realizó la parada segura, se retiró el material y se comprobó la recuperación.',
                  ),
                  const SizedBox(height: 12),
                  const _GcFieldBox(
                    label: 'AUTOR Y FECHA',
                    value: 'Javier Salazar · 10 nov 2026',
                  ),
                  const SizedBox(height: 12),
                  const GcInfoBox(
                    title: 'EVIDENCIA ADJUNTA',
                    body: 'Foto de inspección · caso INC-004',
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Rosa Huamán revisará el caso antes de publicarlo.',
                    style: AppTypography.boxBody,
                  ),
                  const SizedBox(height: 12),
                  GcPillButton(
                    label: isReviewMode
                        ? 'Aprobar y publicar'
                        : 'Enviar a revisión',
                    isPrimary: true,
                    onPressed: () {
                      final state = PecoxScope.of(context);
                      if (isReviewMode && !state.canApprovePublication) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Rol actual (${state.teamUserRole.toUpperCase()}): Solo una Revisora o Admin TI puede aprobar publicaciones.',
                            ),
                          ),
                        );
                        return;
                      }
                      Navigator.of(context).pushNamed(
                        isReviewMode
                            ? AppRoutes.gcStateLesson
                            : AppRoutes.gcStatePending,
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  GcPillButton(
                    label: 'Guardar borrador',
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Borrador guardado')),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const GcTeamBottomNav(currentIndex: 2),
    );
  }
}

class _GcFieldBox extends StatelessWidget {
  const _GcFieldBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.pageEyebrow),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: AppColors.white,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppRadii.sm),
          ),
          child: Text(value, style: AppTypography.boxBody),
        ),
      ],
    );
  }
}

/// GC 04 Mapa de conocimiento (1203:1035)
class Gc04KnowledgeMapScreen extends StatelessWidget {
  const Gc04KnowledgeMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          const GcHeader(title: 'Mapa de conocimiento'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PERSONAS Y CAPACIDADES',
                    style: AppTypography.pageEyebrow,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Encuentra a quien sabe',
                    style: AppTypography.pageTitle,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Responsables del conocimiento crítico.',
                    style: AppTypography.pageSubtitle,
                  ),
                  const SizedBox(height: 12),
                  GcKnowledgeCard(
                    tipo: 'COORDINACIÓN AMBIENTAL',
                    titulo: 'Andrea Vega',
                    detalle: 'Materiales admitidos y criterios de calidad',
                    iconAsset: 'assets/icons/icon_people.svg',
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.gc02Sheet,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GcKnowledgeCard(
                    tipo: 'MANTENIMIENTO',
                    titulo: 'Rosa Huamán',
                    detalle: 'Atascos, limpieza y parada segura',
                    iconAsset: 'assets/icons/icon_people.svg',
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.gcStateExpert,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GcKnowledgeCard(
                    tipo: 'TECNOLOGÍAS DE INFORMACIÓN',
                    titulo: 'Diego Paredes',
                    detalle: 'Integración, permisos y respaldos',
                    iconAsset: 'assets/icons/icon_people.svg',
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.gc05UsersPermissions,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GcKnowledgeCard(
                    tipo: 'OPERACIONES',
                    titulo: 'Javier Salazar',
                    detalle: 'Retiro de material, pesaje y conciliación',
                    iconAsset: 'assets/icons/icon_people.svg',
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.gcStateLesson,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const GcTeamBottomNav(currentIndex: 1),
    );
  }
}

/// GC 05 Usuarios y permisos (1203:1115)
class Gc05UsersPermissionsScreen extends StatelessWidget {
  const Gc05UsersPermissionsScreen({
    super.key,
    this.rosaRole,
    this.rosaDetail,
  });

  final String? rosaRole;
  final String? rosaDetail;

  @override
  Widget build(BuildContext context) {
    final state = PecoxScope.of(context);
    final effectiveRosaRole = rosaRole ??
        (state.rosaIsReviewer
            ? 'REVISORA · MANTENIMIENTO'
            : 'COLABORADORA · MANTENIMIENTO');
    final effectiveRosaDetail = rosaDetail ??
        (state.rosaIsReviewer
            ? 'Consulta, revisión y aprobación en su área'
            : 'Consulta interna y registro de experiencias');
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          const GcHeader(title: 'Usuarios y permisos'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ACCESO RESTRINGIDO · TI',
                    style: AppTypography.pageEyebrow,
                  ),
                  const SizedBox(height: 12),
                  Text('Permisos por función', style: AppTypography.pageTitle),
                  const SizedBox(height: 12),
                  Text(
                    'Sesión activa: ${state.teamUserName} (${state.teamUserRole.toUpperCase()})',
                    style: AppTypography.pageSubtitle,
                  ),
                  const SizedBox(height: 12),
                  const GcInfoBox(
                    title: 'Cada persona, el acceso necesario',
                    body:
                        'El personal aporta experiencias. Los responsables autorizados revisan y publican.',
                  ),
                  const SizedBox(height: 12),
                  const GcKnowledgeCard(
                    tipo: 'REVISORA · MATERIALES',
                    titulo: 'Andrea Vega',
                    detalle: 'Consulta, revisión y aprobación en su área',
                    iconAsset: 'assets/icons/icon_shield.svg',
                  ),
                  const SizedBox(height: 12),
                  GcKnowledgeCard(
                    tipo: effectiveRosaRole,
                    titulo: 'Rosa Huamán',
                    detalle: effectiveRosaDetail,
                    iconAsset: 'assets/icons/icon_shield.svg',
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.gcStatePermissions,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const GcKnowledgeCard(
                    tipo: 'ADMINISTRADOR DE ACCESOS',
                    titulo: 'Diego Paredes',
                    detalle: 'Cuentas, permisos y respaldo del sistema',
                    iconAsset: 'assets/icons/icon_shield.svg',
                  ),
                  const SizedBox(height: 12),
                  const GcInfoBox(
                    title: 'Acceso ciudadano',
                    body: 'Los vecinos solo consultan el contenido público.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const GcTeamBottomNav(currentIndex: 3),
    );
  }
}

/// GC 06 Indicadores y reportes con gráficos reales fl_chart (1203:1186)
class Gc06IndicatorsReportsScreen extends StatelessWidget {
  const Gc06IndicatorsReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      body: Column(
        children: [
          const GcHeader(title: 'Indicadores y reportes'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('RED OPERATIVA PECOX', style: AppTypography.pageEyebrow),
                  const SizedBox(height: 6),
                  Text('Aprender para mejorar', style: AppTypography.pageTitle),
                  const SizedBox(height: 4),
                  Text(
                    'Piloto El Porvenir · Noviembre 2026',
                    style: AppTypography.pageSubtitle,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: PecoxSurfaceCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircularPercentIndicator(
                                radius: 28,
                                lineWidth: 5.5,
                                percent: 0.33,
                                animation: true,
                                animationDuration: 700,
                                circularStrokeCap: CircularStrokeCap.round,
                                backgroundColor: AppColors.borderLight,
                                progressColor: AppColors.green,
                                center: Text(
                                  '33%',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.green,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Conocimiento vigente',
                                style: AppTypography.boxTitle
                                    .copyWith(color: AppColors.navy),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '10 de 30 unidades críticas',
                                style: AppTypography.cardDetail,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PecoxSurfaceCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  gradient: AppGradients.ecoWalletGradient,
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.md),
                                ),
                                child: const Icon(
                                  LucideIcons.award,
                                  size: 26,
                                  color: AppColors.white,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '4 lecciones aprobadas',
                                style: AppTypography.boxTitle
                                    .copyWith(color: AppColors.navy),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Publicadas en el periodo',
                                style: AppTypography.cardDetail,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ).animate().fadeIn(duration: 360.ms).slideY(begin: 0.05),
                  const SizedBox(height: 14),
                  // Gráfico de barras semanal fl_chart: Botellas PET validadas
                  PecoxSurfaceCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Botellas PET validadas',
                              style: AppTypography.cardTitle,
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.pointsCard,
                                borderRadius:
                                    BorderRadius.circular(AppRadii.pill),
                              ),
                              child: Text(
                                '+28% vs sem. ant.',
                                style: GoogleFonts.inter(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.green,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Evolución semanal · Estación EST_PECOX_01',
                          style: AppTypography.cardDetail,
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          height: 165,
                          child: BarChart(
                            BarChartData(
                              maxY: 160,
                              alignment: BarChartAlignment.spaceAround,
                              gridData: FlGridData(
                                show: true,
                                drawVerticalLine: false,
                                horizontalInterval: 40,
                                getDrawingHorizontalLine: (_) => const FlLine(
                                  color: AppColors.borderLight,
                                  strokeWidth: 1,
                                ),
                              ),
                              borderData: FlBorderData(show: false),
                              titlesData: FlTitlesData(
                                topTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                rightTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                leftTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 28,
                                    getTitlesWidget: (value, meta) {
                                      const labels = [
                                        'Sem 1',
                                        'Sem 2',
                                        'Sem 3',
                                        'Sem 4',
                                      ];
                                      final idx = value.toInt();
                                      if (idx < 0 || idx >= labels.length) {
                                        return const SizedBox.shrink();
                                      }
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 8),
                                        child: Text(
                                          labels[idx],
                                          style: GoogleFonts.inter(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.muted,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              barGroups: [
                                _buildBarGroup(0, 68),
                                _buildBarGroup(1, 94),
                                _buildBarGroup(2, 118),
                                _buildBarGroup(3, 148),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 90.ms, duration: 380.ms)
                      .slideY(begin: 0.05),
                  const SizedBox(height: 14),
                  // Gráfico Donut fl_chart: Reutilización de conocimiento SECI
                  PecoxSurfaceCard(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 96,
                          height: 96,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              PieChart(
                                PieChartData(
                                  sectionsSpace: 3,
                                  centerSpaceRadius: 28,
                                  sections: [
                                    PieChartSectionData(
                                      value: 60,
                                      color: AppColors.green,
                                      radius: 17,
                                      showTitle: false,
                                    ),
                                    PieChartSectionData(
                                      value: 40,
                                      color: AppColors.borderLight,
                                      radius: 15,
                                      showTitle: false,
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '60%',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.navy,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Reutilización SECI',
                                style: AppTypography.cardTitle,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '3 de 5 incidencias cerradas aplicaron una lección aprobada del SGC.',
                                style: AppTypography.boxBody,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const GcInfoBox(
                    title: '7 de 10 revisiones dentro del plazo',
                    body: 'Prioridad: revisar los 3 contenidos restantes.',
                  ),
                  const SizedBox(height: 16),
                  GcPillButton(
                    label: 'Preparar reporte del periodo',
                    icon: LucideIcons.chartBar,
                    isPrimary: true,
                    onPressed: () => Navigator.of(context).pushNamed(
                      AppRoutes.gcStateReport,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Los resultados se calculan con registros del periodo y conservan su evidencia.',
                    style: AppTypography.boxBody,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const GcTeamBottomNav(currentIndex: 4),
    );
  }

  static BarChartGroupData _buildBarGroup(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          width: 26,
          gradient: AppGradients.ecoWalletGradient,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: 160,
            color: AppColors.canvasBg,
          ),
        ),
      ],
    );
  }
}

class _GcFilterTab extends StatelessWidget {
  const _GcFilterTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.green : AppColors.white,
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: Container(
          height: 42,
          decoration: BoxDecoration(
            border: isSelected ? null : Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTypography.filterLabel(isSelected: isSelected),
          ),
        ),
      ),
    );
  }
}
