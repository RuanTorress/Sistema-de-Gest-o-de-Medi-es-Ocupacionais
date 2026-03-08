import 'dart:typed_data';

import 'package:englabor_app/app/data/mock_data.dart';

class FuncionariosService {
  Future<List<Map<String, dynamic>>> fetchByEmpresa(int empresaId) async {
    return MockData.fetchFuncionariosByEmpresa(empresaId);
  }

  Future<Map<String, dynamic>> createRaw(
    int empresaId,
    String nome,
    String matricula,
    String setor,
    String ghe,
    String cargo,
  ) async {
    return MockData.createFuncionarioRaw(
      empresaId,
      nome,
      matricula,
      setor,
      ghe,
      cargo,
    );
  }

  Future<void> deleteRaw(int id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    MockData.funcionarios.removeWhere((f) => f["id"] == id);
  }

  Future<Map<String, dynamic>> updateRaw(
    int id,
    int empresaId,
    String nome,
    String matricula,
    String setor,
    String ghe,
    String cargo,
  ) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final index = MockData.funcionarios.indexWhere((f) => f["id"] == id);

    final updated = {
      "id": id,
      "empresa_id": empresaId,
      "nome": nome,
      "matricula": matricula,
      "setor": setor,
      "ghe": ghe,
      "cargo": cargo,
    };

    if (index != -1) {
      MockData.funcionarios[index] = updated;
    }

    return Map<String, dynamic>.from(updated);
  }

  /// Simula importação de Excel
  Future<Map<String, dynamic>> importByEmpresa(
      int empresaId, Uint8List bytes, String filename) async {
    await Future.delayed(const Duration(milliseconds: 800));

    final novos = [
      {
        "empresa_id": empresaId,
        "nome": "Carlos Pereira",
        "matricula": "F003",
        "setor": "Logística",
        "ghe": "GHE03",
        "cargo": "Auxiliar"
      },
      {
        "empresa_id": empresaId,
        "nome": "Ana Oliveira",
        "matricula": "F004",
        "setor": "Produção",
        "ghe": "GHE01",
        "cargo": "Operadora"
      }
    ];

    int added = 0;
    for (final n in novos) {
      await MockData.createFuncionarioRaw(
        n["empresa_id"] as int,
        n["nome"].toString(),
        n["matricula"].toString(),
        n["setor"].toString(),
        n["ghe"].toString(),
        n["cargo"].toString(),
      );
      added++;
    }

    return {"importados": added, "arquivo": filename};
  }
}
