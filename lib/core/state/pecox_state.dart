import 'dart:convert';
import 'dart:typed_data';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import '../services/pecox_api_service.dart';

class PecoxAiClassificationResult {
  const PecoxAiClassificationResult({
    this.imageBytes,
    required this.imageQuality,
    required this.brightnessScore,
    required this.sharpnessScore,
    required this.rawLabel,
    required this.detectedMaterial,
    required this.confidence,
    required this.isPet500ml,
    required this.acceptedByStation,
    required this.recommendation,
    this.modelUsed = 'HuggingFace · prithivMLmods/Trash-Net (SigLIP-2)',
    this.relatedSpecCode = 'MAT-PET-01',
  });

  final Uint8List? imageBytes;
  final String imageQuality;
  final double brightnessScore;
  final double sharpnessScore;
  final String rawLabel;
  final String detectedMaterial;
  final double confidence;
  final bool isPet500ml;
  final bool acceptedByStation;
  final String recommendation;
  final String modelUsed;
  final String relatedSpecCode;
}

class PecoxStation {
  const PecoxStation({
    required this.id,
    required this.name,
    required this.zone,
    required this.distance,
    required this.schedule,
    required this.point,
    required this.isActive,
  });

  final String id;
  final String name;
  final String zone;
  final String distance;
  final String schedule;
  final LatLng point;
  final bool isActive;
}

class PecoxRedemptionItem {
  const PecoxRedemptionItem({
    required this.title,
    required this.code,
    required this.points,
    required this.dateText,
    required this.tabIndex,
  });

  final String title;
  final String code;
  final int points;
  final String dateText;
  final int tabIndex;
}

class PecoxNotificationItem {
  const PecoxNotificationItem({
    required this.icon,
    required this.title,
    required this.body,
    required this.time,
    required this.unread,
  });

  final IconData icon;
  final String title;
  final String body;
  final String time;
  final bool unread;

  PecoxNotificationItem copyWith({bool? unread}) {
    return PecoxNotificationItem(
      icon: icon,
      title: title,
      body: body,
      time: time,
      unread: unread ?? this.unread,
    );
  }
}

/// Controlador central reactivo de PECOX (Billetera, QR, Canjes, GPS en vivo y SGC).
class PecoxController extends ChangeNotifier {
  PecoxController();

  static final PecoxController instance = PecoxController();

  // Estado global de Autenticación y Rol Activo
  bool isAuthenticated = false;
  String currentUserId = '00000000-0000-0000-0000-000000000001';
  String currentRole = 'ciudadano'; // 'ciudadano' | 'colaborador' | 'revisor' | 'admin_ti'

  // Borrador temporal para flujo de registro ciudadano en 2 pasos (P05 -> P06)
  String pendingRegName = '';
  String pendingRegDocType = 'DNI';
  String pendingRegDni = '';
  String pendingRegEmail = '';
  String lastAttemptedEmail = '';
  String lastResetEmail = '';
  final Map<String, Map<String, dynamic>> _localRegisteredUsers = {};

  /// Hook exclusivo para pruebas automatizadas (`flutter test`) sin exponer
  /// ninguna credencial real en el código cliente de producción.
  Future<Map<String, dynamic>?> Function(String email, String password)?
      testAuthOverride;

  // Perfil y Billetera
  String userName = 'Luis Gamboa';
  String userEmail = 'luis@pecox.app';
  String userDocType = 'DNI';
  String userDni = '••••5678';

  String get userInitials {
    final parts = userName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'PX';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  bool get isTeamRole =>
      currentRole == 'colaborador' ||
      currentRole == 'revisor' ||
      currentRole == 'admin_ti';

  String get homeRouteForCurrentRole =>
      isTeamRole ? '/gc01-centro-conocimiento' : '/p09-inicio';

  int pointsBalance = 200;
  int streakDays = 4;
  int bottlesCount = 24;
  int kgRecycled = 10;
  int co2Saved = 5;

  // Último ticket QR reclamado
  int lastEarnedPoints = 50;
  String lastClaimedCode = 'PCX-4821';
  final Set<String> _claimedCodes = {'PCX-USADO'};

  // Canjes
  String selectedRewardTitle = 'Detergente Multiusos';
  int selectedRewardCost = 80;
  String lastRedemptionCode = 'PCX-8042';
  int _couponCounter = 8043;

  final List<PecoxRedemptionItem> redemptions = [
    const PecoxRedemptionItem(
      title: 'Detergente Multiusos',
      code: 'PCX-8042',
      points: 80,
      dateText: 'Disponible hasta 30/07/2026',
      tabIndex: 0,
    ),
    const PecoxRedemptionItem(
      title: 'Aceite de cocina 1L',
      code: 'PCX-1108',
      points: 120,
      dateText: 'Utilizado el 02/07/2026',
      tabIndex: 1,
    ),
  ];

  // Notificaciones
  List<PecoxNotificationItem> notifications = [
    const PecoxNotificationItem(
      icon: Icons.stars_rounded,
      title: 'Tienes puntos por canjear',
      body: '200 pts acumulados. Revisa las recompensas disponibles.',
      time: 'Hace 5 min',
      unread: true,
    ),
    const PecoxNotificationItem(
      icon: Icons.location_on_rounded,
      title: 'Estación cercana activa',
      body:
          'Estación PECOX · Nodo Principal cerca de tu ubicación. Recibe botellas PET de 500 ml.',
      time: 'Hace 2 h',
      unread: true,
    ),
    const PecoxNotificationItem(
      icon: Icons.local_fire_department_rounded,
      title: 'No pierdas tu racha',
      body: 'Llevas 4 días seguidos. Recicla hoy para mantenerla.',
      time: 'Hace 4 h',
      unread: true,
    ),
    const PecoxNotificationItem(
      icon: Icons.card_giftcard_rounded,
      title: 'Nueva recompensa disponible',
      body: 'Se agregó un nuevo premio a Abarrotes.',
      time: 'Hace 3 días',
      unread: false,
    ),
    const PecoxNotificationItem(
      icon: Icons.person_outline_rounded,
      title: 'Actualiza tu perfil',
      body: 'Agrega una foto para personalizar tu cuenta.',
      time: 'Hace 5 días',
      unread: false,
    ),
  ];

  int get unreadNotificationsCount =>
      notifications.where((n) => n.unread).length;

  // Ubicación GPS en tiempo real
  LatLng userLocation = const LatLng(-8.1116, -79.0288);
  bool hasLiveGps = false;
  bool isLocating = false;
  int selectedStationIndex = 0;

  List<PecoxStation> get stations {
    final p1 = LatLng(
      userLocation.latitude + 0.00045,
      userLocation.longitude + 0.00045,
    );
    final p2 = LatLng(
      userLocation.latitude + 0.0032,
      userLocation.longitude - 0.0024,
    );
    final d1 = Geolocator.distanceBetween(
      userLocation.latitude,
      userLocation.longitude,
      p1.latitude,
      p1.longitude,
    ).round();
    final d2 = Geolocator.distanceBetween(
      userLocation.latitude,
      userLocation.longitude,
      p2.latitude,
      p2.longitude,
    ).round();

    return [
      PecoxStation(
        id: 'EST_PECOX_01',
        name: 'Estación PECOX · Nodo Principal',
        zone: hasLiveGps
            ? 'Ubicación detectada por GPS (${p1.latitude.toStringAsFixed(4)}, ${p1.longitude.toStringAsFixed(4)})'
            : 'Red Inteligente PECOX · Campus / Recinto Central',
        distance: 'A $d1 m de tu ubicación',
        schedule: 'Lunes a domingo · 08:00 a 20:00',
        point: p1,
        isActive: true,
      ),
      PecoxStation(
        id: 'EST_PECOX_02',
        name: 'Estación PECOX · Nodo Norte',
        zone: 'Sector Norte · Red Inteligente PECOX',
        distance: 'A $d2 m de tu ubicación',
        schedule: 'En mantenimiento preventivo',
        point: p2,
        isActive: false,
      ),
    ];
  }

  PecoxStation get selectedStation {
    final list = stations;
    final idx = selectedStationIndex.clamp(0, list.length - 1);
    return list[idx];
  }

  void selectStation(int index) {
    selectedStationIndex = index;
    notifyListeners();
  }

  /// Detecta la ubicación GPS real del dispositivo (Móvil o Navegador Web).
  Future<bool> detectRealTimeLocation() async {
    if (isLocating) return hasLiveGps;
    isLocating = true;
    notifyListeners();

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        isLocating = false;
        notifyListeners();
        return false;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        isLocating = false;
        notifyListeners();
        return false;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );
      userLocation = LatLng(pos.latitude, pos.longitude);
      hasLiveGps = true;
      isLocating = false;
      notifyListeners();
      return true;
    } catch (_) {
      isLocating = false;
      notifyListeners();
      return false;
    }
  }

  /// Reclama un ticket QR contra FastAPI + Supabase (`claim_qr_ticket` ACID)
  /// con respaldo local si el servidor no responde.
  Future<bool> claimTicketWithBackend(String rawCode) async {
    final normalized = rawCode.trim().toUpperCase();
    if (normalized.isEmpty ||
        normalized == 'ERROR' ||
        normalized == 'INVALIDO') {
      return false;
    }

    final serverRes = await _apiService.claimTicketOnServer(
      normalized,
      userId: currentUserId,
    );
    if (serverRes != null) {
      if (serverRes['success'] == true) {
        final earned = ((serverRes['points_awarded'] as num?) ?? 50).toInt();
        _claimedCodes.add(normalized);
        lastClaimedCode = (serverRes['short_code'] as String?) ?? normalized;
        lastEarnedPoints = earned;
        pointsBalance =
            ((serverRes['new_balance'] as num?) ?? (pointsBalance + earned))
                .toInt();
        streakDays =
            ((serverRes['streak_days'] as num?) ?? (streakDays + 1)).toInt();
        bottlesCount =
            ((serverRes['bottles_count'] as num?) ?? (bottlesCount + 1))
                .toInt();
        kgRecycled += 1;
        notifications = [
          PecoxNotificationItem(
            icon: Icons.recycling_rounded,
            title: '¡Depósito PET 500 ml validado!',
            body:
                'Ticket $lastClaimedCode acreditó +$earned pts en Estación PECOX · Nodo Principal.',
            time: 'Ahora mismo',
            unread: true,
          ),
          ...notifications,
        ];
        notifyListeners();
        return true;
      }
      return false;
    }

    return claimTicket(normalized);
  }

  /// Reclama un ticket QR o código manual aplicando la Regla de Honestidad.
  bool claimTicket([String? rawCode]) {
    final normalized = (rawCode == null || rawCode.trim().isEmpty)
        ? 'PCX-${DateTime.now().millisecondsSinceEpoch.toString().substring(9)}'
        : rawCode.trim().toUpperCase();

    if (normalized == 'ERROR' ||
        normalized == 'INVALIDO' ||
        _claimedCodes.contains(normalized)) {
      return false;
    }

    _claimedCodes.add(normalized);
    lastClaimedCode = normalized;
    lastEarnedPoints = 50;
    pointsBalance += lastEarnedPoints;
    streakDays += 1;
    bottlesCount += 1;
    kgRecycled += 1;
    notifications = [
      PecoxNotificationItem(
        icon: Icons.recycling_rounded,
        title: '¡Depósito PET 500 ml validado!',
        body:
            'Ticket $normalized acreditó +$lastEarnedPoints pts en Estación PECOX · Nodo Principal.',
        time: 'Ahora mismo',
        unread: true,
      ),
      ...notifications,
    ];
    notifyListeners();
    return true;
  }

  void selectReward({required String title, required int cost}) {
    selectedRewardTitle = title;
    selectedRewardCost = cost;
    notifyListeners();
  }

  bool confirmSelectedRedemption() {
    if (pointsBalance < selectedRewardCost) return false;
    pointsBalance -= selectedRewardCost;
    final code = 'PCX-$_couponCounter';
    _couponCounter++;
    lastRedemptionCode = code;
    redemptions.insert(
      0,
      PecoxRedemptionItem(
        title: selectedRewardTitle,
        code: code,
        points: selectedRewardCost,
        dateText: 'Disponible hasta 30/12/2026',
        tabIndex: 0,
      ),
    );
    notifications = [
      PecoxNotificationItem(
        icon: Icons.confirmation_number_rounded,
        title: 'Cupón generado: $code',
        body: 'Canjeaste $selectedRewardTitle por $selectedRewardCost pts.',
        time: 'Ahora mismo',
        unread: true,
      ),
      ...notifications,
    ];
    notifyListeners();
    return true;
  }

  void markAllNotificationsRead() {
    notifications =
        notifications.map((n) => n.copyWith(unread: false)).toList();
    notifyListeners();
  }

  void updateDocType(String docType) {
    userDocType = docType;
    notifyListeners();
  }

  void updateProfile({
    required String name,
    required String email,
    required String dni,
  }) {
    if (name.trim().isNotEmpty) userName = name.trim();
    if (email.trim().isNotEmpty) userEmail = email.trim();
    if (dni.trim().isNotEmpty) userDni = dni.trim();
    notifyListeners();
  }

  // Sesión y Control de Acceso Basado en Roles (RBAC) para el SGC
  String? teamAccessToken;
  String teamUserName = 'Rosa Huamán';
  String teamUserEmail = 'rosa@pecox.app';
  String teamUserRole = 'colaborador'; // 'ciudadano' | 'colaborador' | 'revisor' | 'admin_ti'
  String teamUserArea = 'mantenimiento';
  bool rosaIsReviewer = false;

  bool get canViewInternalSgc =>
      isAuthenticated &&
      (currentRole == 'colaborador' ||
          currentRole == 'revisor' ||
          currentRole == 'admin_ti');

  bool get canApprovePublication =>
      isAuthenticated &&
      (currentRole == 'revisor' || currentRole == 'admin_ti');

  bool get canManagePermissions =>
      isAuthenticated && currentRole == 'admin_ti';

  String get roleDisplayBadge {
    switch (currentRole) {
      case 'admin_ti':
        return 'ADMIN TI';
      case 'revisor':
        return 'REVISOR(A)';
      case 'colaborador':
        return 'COLABORADOR(A)';
      default:
        return 'CIUDADANO';
    }
  }

  /// Autenticación unificada (Ciudadano + Equipo SGC) contra FastAPI `/auth/login`.
  Future<bool> authenticateUser({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanPass = password.trim();
    lastAttemptedEmail = cleanEmail;
    if (cleanEmail.isEmpty || cleanPass.isEmpty) {
      return false;
    }

    final serverAuth = testAuthOverride != null
        ? await testAuthOverride!(cleanEmail, cleanPass)
        : await _apiService.loginOnServer(
            email: cleanEmail,
            password: cleanPass,
          );

    if (serverAuth != null) {
      if (serverAuth['_unauthorized'] == true) {
        return false;
      }
      teamAccessToken = serverAuth['access_token'] as String?;
      final user = serverAuth['user'] as Map<String, dynamic>?;
      if (user != null) {
        final fullName = (user['full_name'] as String?) ?? 'Usuario PECOX';
        final role = (user['role'] as String?) ?? 'ciudadano';
        final area = (user['area'] as String?) ?? 'ninguna';
        final dni = (user['dni'] as String?) ?? '12345678';

        isAuthenticated = true;
        currentUserId =
            (user['id'] as String?) ?? '00000000-0000-0000-0000-000000000001';
        currentRole = role;
        userName = fullName;
        userEmail = (user['email'] as String?) ?? cleanEmail;
        userDni = dni.length >= 4
            ? '••••${dni.substring(dni.length - 4)}'
            : dni;
        pointsBalance = ((user['points_balance'] as num?) ?? 0).toInt();
        streakDays = ((user['streak_days'] as num?) ?? 0).toInt();
        bottlesCount = ((user['bottles_count'] as num?) ?? 0).toInt();

        if (role != 'ciudadano') {
          teamUserName = fullName;
          teamUserEmail = userEmail;
          teamUserRole = role;
          teamUserArea = area;
        }
        notifyListeners();
        return true;
      }
    }

    // Solo cuentas registradas localmente en la misma sesión offline (cero claves internas en cliente)
    final acc = _localRegisteredUsers[cleanEmail];
    if (acc == null || acc['pass'] != cleanPass) {
      return false;
    }

    isAuthenticated = true;
    currentUserId = acc['id'] as String;
    currentRole = acc['role'] as String;
    userName = acc['name'] as String;
    userEmail = cleanEmail;
    userDni = acc['dni'] as String;
    pointsBalance = acc['points'] as int;
    streakDays = acc['streak'] as int;
    bottlesCount = acc['bottles'] as int;
    notifyListeners();
    return true;
  }

  void setPendingRegistration({
    required String fullName,
    String docType = 'DNI',
    required String dni,
    required String email,
  }) {
    pendingRegName = fullName.trim();
    pendingRegDocType = docType;
    pendingRegDni = dni.trim();
    pendingRegEmail = email.trim().toLowerCase();
  }

  /// Registra una cuenta ciudadana nueva contra FastAPI + Supabase y activa sesión.
  /// Retorna `null` si fue exitoso o el mensaje de error en español.
  Future<String?> registerCitizenAccount({required String password}) async {
    final cleanPass = password.trim();
    final serverRes = await _apiService.registerOnServer(
      fullName: pendingRegName,
      email: pendingRegEmail,
      docType: pendingRegDocType,
      dni: pendingRegDni,
      password: cleanPass,
    );

    final suffixLen = pendingRegDni.length >= 4 ? 4 : pendingRegDni.length;
    final maskedDoc =
        '••••${pendingRegDni.substring(pendingRegDni.length - suffixLen)}';

    if (serverRes != null) {
      if (serverRes['_conflict'] == true) {
        return 'Este correo o documento ya se encuentra registrado.';
      }
      if (serverRes['_error'] != null) {
        return 'No se pudo completar el registro. Verifica tus datos.';
      }
      teamAccessToken = serverRes['access_token'] as String?;
      final user = serverRes['user'] as Map<String, dynamic>?;
      if (user != null) {
        isAuthenticated = true;
        currentUserId =
            (user['id'] as String?) ?? DateTime.now().toIso8601String();
        currentRole = 'ciudadano';
        userName = (user['full_name'] as String?) ?? pendingRegName;
        userEmail = (user['email'] as String?) ?? pendingRegEmail;
        userDocType = pendingRegDocType;
        userDni = maskedDoc;
        pointsBalance = 0;
        streakDays = 0;
        bottlesCount = 0;
        kgRecycled = 0;
        co2Saved = 0;
        notifyListeners();
        return null;
      }
    }

    // Respaldo local si FastAPI no está activo
    if (_localRegisteredUsers.containsKey(pendingRegEmail) ||
        pendingRegEmail == 'luis@pecox.app') {
      return 'Este correo ya se encuentra registrado.';
    }
    final localId = 'local-${DateTime.now().millisecondsSinceEpoch}';
    _localRegisteredUsers[pendingRegEmail] = {
      'id': localId,
      'pass': cleanPass,
      'name': pendingRegName,
      'dni': maskedDoc,
      'role': 'ciudadano',
      'area': 'ninguna',
      'points': 0,
      'streak': 0,
      'bottles': 0,
    };
    isAuthenticated = true;
    currentUserId = localId;
    currentRole = 'ciudadano';
    userName = pendingRegName;
    userEmail = pendingRegEmail;
    userDocType = pendingRegDocType;
    userDni = maskedDoc;
    pointsBalance = 0;
    streakDays = 0;
    bottlesCount = 0;
    kgRecycled = 0;
    co2Saved = 0;
    notifyListeners();
    return null;
  }

  /// Restablece la contraseña ciudadana verificando identidad por Correo + Documento.
  /// Retorna `null` si tuvo éxito o un mensaje de error en español.
  Future<String?> resetCitizenPassword({
    required String email,
    required String docType,
    required String dni,
    required String newPassword,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanDni = dni.trim().toUpperCase();
    final cleanPass = newPassword.trim();

    final serverRes = await _apiService.resetPasswordOnServer(
      email: cleanEmail,
      docType: docType,
      dni: cleanDni,
      newPassword: cleanPass,
    );

    if (serverRes != null) {
      if (serverRes['_forbidden'] == true) {
        return 'Las cuentas del equipo interno solo pueden ser gestionadas por TI.';
      }
      if (serverRes['_invalid'] == true) {
        return 'El correo y el documento ingresados no coinciden con ninguna cuenta registrada.';
      }
      if (serverRes['success'] == true) {
        lastResetEmail = cleanEmail;
        notifyListeners();
        return null;
      }
    }

    // Respaldo local si el usuario fue registrado offline en esta sesión
    final localAcc = _localRegisteredUsers[cleanEmail];
    if (localAcc != null) {
      localAcc['pass'] = cleanPass;
      lastResetEmail = cleanEmail;
      notifyListeners();
      return null;
    }

    return 'No se pudo verificar la cuenta. Revisa tu correo, tu documento y que el servidor esté activo.';
  }

  Future<bool> loginTeamMember({
    required String email,
    required String password,
  }) async {
    return authenticateUser(email: email, password: password);
  }

  void logout() {
    isAuthenticated = false;
    teamAccessToken = null;
    currentRole = 'ciudadano';
    userName = 'Luis Gamboa';
    userEmail = 'luis@pecox.app';
    userDni = '••••5678';
    pointsBalance = 200;
    streakDays = 4;
    bottlesCount = 24;
    notifyListeners();
  }

  Future<void> setRosaReviewerRole(bool isReviewer) async {
    rosaIsReviewer = isReviewer;
    final newRole = isReviewer ? 'revisor' : 'colaborador';
    await _apiService.updateUserRoleOnServer(
      email: 'rosa@pecox.app',
      newRole: newRole,
      token: teamAccessToken,
    );
    if (teamUserEmail == 'rosa@pecox.app') {
      teamUserRole = newRole;
    }
    if (userEmail == 'rosa@pecox.app') {
      currentRole = newRole;
    }
    notifyListeners();
  }

  // Clasificador de Residuos con IA (Hugging Face prithivMLmods/Trash-Net + Filtro Óptico)
  final PecoxApiService _apiService = PecoxApiService();
  bool isClassifyingWaste = false;
  PecoxAiClassificationResult lastAiResult = const PecoxAiClassificationResult(
    imageQuality: 'OPTIMA',
    brightnessScore: 88.2,
    sharpnessScore: 92.5,
    rawLabel: 'plastic',
    detectedMaterial: 'Plástico PET (Tipo 1)',
    confidence: 0.964,
    isPet500ml: true,
    acceptedByStation: true,
    recommendation:
        'Envase PET aceptado por la estación PECOX. Vacía todo el líquido y entrégalo limpio para que el sensor HX711 valide su peso (12g – 28g).',
  );

  /// Evalúa calidad óptica (brillo + nitidez anti-opacidad) y clasifica el material
  /// conectando con FastAPI (`/api/v1/ai/classify` -> `prithivMLmods/Trash-Net`).
  /// Devuelve `true` si la calidad es óptima (ir a Pantalla 18) o `false` si
  /// la imagen está opaca/con poca luz (ir a Pantalla 17).
  Future<bool> classifyWasteImage({
    Uint8List? imageBytes,
    String? filenameHint,
    String? presetScenario,
  }) async {
    isClassifyingWaste = true;
    notifyListeners();

    final b64 = imageBytes != null ? base64Encode(imageBytes) : null;
    final serverData = await _apiService.classifyWasteOnServer(
      imageBase64: b64,
      filenameHint: filenameHint,
      presetScenario: presetScenario,
    );

    if (serverData != null) {
      lastAiResult = PecoxAiClassificationResult(
        imageBytes: imageBytes,
        imageQuality: (serverData['image_quality'] as String?) ?? 'OPTIMA',
        brightnessScore:
            ((serverData['brightness_score'] as num?) ?? 88.0).toDouble(),
        sharpnessScore:
            ((serverData['sharpness_score'] as num?) ?? 91.0).toDouble(),
        rawLabel: (serverData['raw_label'] as String?) ?? 'plastic',
        detectedMaterial: (serverData['detected_material'] as String?) ??
            'Plástico PET (Tipo 1)',
        confidence: ((serverData['confidence'] as num?) ?? 0.964).toDouble(),
        isPet500ml: (serverData['is_pet_500ml'] as bool?) ?? true,
        acceptedByStation:
            (serverData['accepted_by_station'] as bool?) ?? true,
        recommendation: (serverData['recommendation'] as String?) ?? '',
        modelUsed: (serverData['model_used'] as String?) ??
            'HuggingFace · prithivMLmods/Trash-Net (SigLIP-2)',
      );
      isClassifyingWaste = false;
      notifyListeners();
      return lastAiResult.imageQuality == 'OPTIMA' &&
          lastAiResult.rawLabel != 'no_apto';
    }

    // Si FastAPI no está disponible, NUNCA asumir que es PET: mostrar diagnóstico honesto
    await Future.delayed(const Duration(milliseconds: 350));
    if (presetScenario == 'pet') {
      lastAiResult = PecoxAiClassificationResult(
        imageBytes: imageBytes,
        imageQuality: 'OPTIMA',
        brightnessScore: 88.2,
        sharpnessScore: 92.5,
        rawLabel: 'plastic',
        detectedMaterial: 'Plástico PET (Tipo 1)',
        confidence: 0.964,
        isPet500ml: true,
        acceptedByStation: true,
        recommendation:
            'Envase PET aceptado por la estación PECOX. Vacía todo el líquido y entrégalo limpio para que el sensor HX711 valide su peso (12g – 28g).',
      );
      isClassifyingWaste = false;
      notifyListeners();
      return true;
    }

    if (presetScenario == 'glass') {
      lastAiResult = PecoxAiClassificationResult(
        imageBytes: imageBytes,
        imageQuality: 'OPTIMA',
        brightnessScore: 84.5,
        sharpnessScore: 89.0,
        rawLabel: 'glass',
        detectedMaterial: 'Envase de Vidrio',
        confidence: 0.942,
        isPet500ml: false,
        acceptedByStation: false,
        recommendation:
            'Material reciclable identificado, pero la estación inteligente PECOX recibe exclusivamente botellas plásticas PET de 500 ml.',
      );
      isClassifyingWaste = false;
      notifyListeners();
      return true;
    }

    lastAiResult = PecoxAiClassificationResult(
      imageBytes: imageBytes,
      imageQuality: presetScenario == 'opaque' ? 'OPACA_O_BAJA_LUZ' : 'OPTIMA',
      brightnessScore: presetScenario == 'opaque' ? 16.4 : 80.0,
      sharpnessScore: presetScenario == 'opaque' ? 14.2 : 82.0,
      rawLabel: 'no_apto',
      detectedMaterial: presetScenario == 'opaque'
          ? 'Imagen opaca o con poca iluminación'
          : 'Servidor IA desconectado · No se pudo validar',
      confidence: 0.0,
      isPet500ml: false,
      acceptedByStation: false,
      recommendation: presetScenario == 'opaque'
          ? 'El filtro óptico detectó baja iluminación o lente opaco. Limpia el lente, busca mejor luz y centra un solo envase.'
          : 'Asegúrate de tener encendido el servidor FastAPI (puerto 8000) para analizar fotografías reales con el modelo ML.',
    );
    isClassifyingWaste = false;
    notifyListeners();
    return false;
  }
}

class PecoxScope extends InheritedNotifier<PecoxController> {
  const PecoxScope({
    super.key,
    required PecoxController controller,
    required super.child,
  }) : super(notifier: controller);

  static PecoxController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<PecoxScope>();
    return scope?.notifier ?? PecoxController.instance;
  }
}
