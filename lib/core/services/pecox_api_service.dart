import 'dart:convert';
import 'package:http/http.dart' as http;

/// Cliente HTTP de PECOX conectado a Python FastAPI (`/api/v1`).
/// Si el servidor FastAPI no está disponible en local, `PecoxController`
/// mantiene fallback inmediato en memoria para que la demo nunca falle.
class PecoxApiService {
  PecoxApiService({
    this.baseUrl = const String.fromEnvironment(
      'PECOX_API_URL',
      defaultValue: 'http://localhost:8000/api/v1',
    ),
  });

  final String baseUrl;

  Future<Map<String, dynamic>?> claimTicketOnServer(
    String code, {
    String? userId,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/tickets/claim'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'token_or_code': code,
              'user_id': ?userId,
            }),
          )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> redeemRewardOnServer(
    String rewardId, {
    String? userId,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/rewards/redeem'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'reward_id': rewardId,
              'user_id': ?userId,
            }),
          )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> loginOnServer({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/login'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      if (response.statusCode == 401 || response.statusCode == 403) {
        return const {'_unauthorized': true};
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> registerOnServer({
    required String fullName,
    required String email,
    String docType = 'DNI',
    required String dni,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/register'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'full_name': fullName,
              'email': email,
              'doc_type': docType,
              'dni': dni,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      if (response.statusCode == 409) {
        return const {'_conflict': true};
      }
      if (response.statusCode >= 400) {
        return {'_error': response.body};
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> resetPasswordOnServer({
    required String email,
    String docType = 'DNI',
    required String dni,
    required String newPassword,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/reset-password'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email,
              'doc_type': docType,
              'dni': dni,
              'new_password': newPassword,
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      if (response.statusCode == 403) {
        return const {'_forbidden': true};
      }
      if (response.statusCode >= 400) {
        return const {'_invalid': true};
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> updateUserRoleOnServer({
    required String email,
    required String newRole,
    required String? token,
  }) async {
    try {
      final response = await http
          .patch(
            Uri.parse('$baseUrl/sgc/users/$email/role'),
            headers: {
              'Content-Type': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
            },
            body: jsonEncode({'new_role': newRole}),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> classifyWasteOnServer({
    String? imageBase64,
    String? filenameHint,
    String? presetScenario,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/ai/classify'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'image_base64': imageBase64,
              'filename_hint': filenameHint,
              'preset_scenario': presetScenario,
            }),
          )
          .timeout(const Duration(seconds: 25));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
