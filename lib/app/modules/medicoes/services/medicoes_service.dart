import '../../../utils/api_exception.dart';
import 'package:englabor_app/app/data/mock_data.dart';

class MedicoesService {
  Future<Map<String, dynamic>> create(Map<String, dynamic> dto) async {
    await Future.delayed(const Duration(milliseconds: 300));

    if (!dto.containsKey("funcionario_id")) {
      throw ApiException(
        "Funcionário é obrigatório",
        [FieldError("funcionario_id", "Informe o funcionário")],
      );
    }

    return MockData.createMedicao(dto);
  }

  Future<Map<String, dynamic>> update(int id, Map<String, dynamic> dto) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final index = MockData.medicoes.indexWhere((m) => m["id"] == id);

    if (index == -1) {
      throw ApiException("Medição não encontrada");
    }

    final updated = {"id": id, ...dto};

    MockData.medicoes[index] = updated;

    return Map<String, dynamic>.from(updated);
  }

  Future<List<Map<String, dynamic>>> listByFuncionario(int funcId) async {
    return MockData.listMedicoesByFuncionario(funcId);
  }
}
