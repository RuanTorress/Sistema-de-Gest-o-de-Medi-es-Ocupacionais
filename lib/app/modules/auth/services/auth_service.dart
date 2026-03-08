// lib/app/modules/auth/services/auth_service.dart

import 'package:englabor_app/app/data/mock_data.dart';

class AuthService {
  /// Simula login usando MockData
  Future<Map<String, dynamic>> login(String identifier, String password) async {
    final result = await MockData.login(identifier, password);

    if (result == null) {
      throw Exception("Usuário ou senha inválidos");
    }

    return result;
  }
}
