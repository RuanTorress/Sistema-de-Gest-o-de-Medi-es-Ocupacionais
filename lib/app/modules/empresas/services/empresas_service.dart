// lib/app/modules/empresas/services/empresas_service.dart

import 'package:englabor_app/app/data/mock_data.dart';

class EmpresasService {
  Future<List<Map<String, dynamic>>> fetchRaw() async {
    return MockData.fetchEmpresas();
  }

  Future<Map<String, dynamic>> createRaw(String nome, String cnpj) async {
    return MockData.createEmpresa(nome, cnpj);
  }

  Future<void> deleteRaw(int id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    MockData.empresas.removeWhere((e) => e["id"] == id);
  }
}
