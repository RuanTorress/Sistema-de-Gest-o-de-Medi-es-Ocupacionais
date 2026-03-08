// lib/app/modules/equipamentos/services/equipamentos_service.dart

import 'dart:typed_data';

import 'package:englabor_app/app/data/mock_data.dart';

class EquipamentosService {
  Future<List<Map<String, dynamic>>> list() async {
    return MockData.listEquipamentos();
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> dto) async {
    return MockData.createEquipamento(dto);
  }

  Future<Map<String, dynamic>> update(int id, Map<String, dynamic> dto) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final index = MockData.equipamentos.indexWhere((e) => e["id"] == id);

    final updated = {"id": id, ...dto};

    if (index != -1) {
      MockData.equipamentos[index] = updated;
    }

    return Map<String, dynamic>.from(updated);
  }

  Future<void> delete(int id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    MockData.equipamentos.removeWhere((e) => e["id"] == id);
  }

  /// Simula importação de Excel
  Future<Map<String, dynamic>> importFromExcel(
      Uint8List bytes, String filename) async {
    await Future.delayed(const Duration(milliseconds: 800));
    // Apenas simula a criação de alguns equipamentos novos usando o helper
    final novosDados = [
      {"nome": "Óculos de Proteção", "codigo": "EPI003", "categoria": "EPI"},
      {"nome": "Botina de Segurança", "codigo": "EPI004", "categoria": "EPI"},
    ];

    int imported = 0;
    for (final dto in novosDados) {
      await MockData.createEquipamento(dto);
      imported++;
    }

    return {"importados": imported, "arquivo": filename};
  }
}
