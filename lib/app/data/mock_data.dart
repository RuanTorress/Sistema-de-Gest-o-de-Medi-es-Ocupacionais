import 'dart:typed_data';

import 'package:englabor_app/app/models/user.dart';

class MockData {
  // Empresas
  static final List<Map<String, dynamic>> empresas = [
    {
      "id": 1,
      "nome": "Empresa Teste LTDA",
      "cnpj": "12.345.678/0001-90",
      "endereco": "Rua das Flores, 123",
      "cidade": "São Paulo",
    },
    {
      "id": 2,
      "nome": "Tech Solutions",
      "cnpj": "98.765.432/0001-10",
      "endereco": "Avenida Central, 456",
      "cidade": "Curitiba",
    }
  ];

  // Equipamentos
  static final List<Map<String, dynamic>> equipamentos = [
    {
      "id": 1,
      "nome": "Capacete de Segurança",
      "codigo": "EPI001",
      "categoria": "EPI",
      "descricao": "Capacete com proteção contra impactos",
    },
    {
      "id": 2,
      "nome": "Luva de Proteção",
      "codigo": "EPI002",
      "categoria": "EPI",
      "descricao": "Luva resistente a cortes leves",
    }
  ];

  // Funcionários
  static final List<Map<String, dynamic>> funcionarios = [
    {
      "id": 1,
      "empresa_id": 1,
      "nome": "João Silva",
      "matricula": "F001",
      "setor": "Produção",
      "ghe": "GHE01",
      "cargo": "Operador"
    },
    {
      "id": 2,
      "empresa_id": 1,
      "nome": "Maria Souza",
      "matricula": "F002",
      "setor": "Administrativo",
      "ghe": "GHE02",
      "cargo": "Assistente"
    }
  ];

  // Medições
  static final List<Map<String, dynamic>> medicoes = [];

  // Usuários / autenticação (mantemos senha em claro apenas para mocks)
  static final List<Map<String, dynamic>> users = [
    {
      "id": 1,
      "nome": "Administrador",
      "email": "admin@email.com",
      "cpf": "00000000000",
      "password": "123456",
      "role": "admin",
      "telefone": "",
    },
    {
      "id": 2,
      "nome": "Usuário Teste",
      "email": "user@email.com",
      "cpf": "11111111111",
      "password": "123456",
      "role": "user",
      "telefone": "",
    }
  ];

  static int _empresaAutoId = empresas.length + 1;
  static int _equipAutoId = equipamentos.length + 1;
  static int _funcAutoId = funcionarios.length + 1;
  static int _medicaoAutoId = 1;
  static int _userAutoId = users.length + 1;

  // Helpers
  static List<Map<String, dynamic>> cloneList(
      List<Map<String, dynamic>> source) {
    return source.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  // Empresas
  static Future<List<Map<String, dynamic>>> fetchEmpresas() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return cloneList(empresas);
  }

  static Future<Map<String, dynamic>> createEmpresa(
      String nome, String cnpj) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final obj = {"id": _empresaAutoId++, "nome": nome, "cnpj": cnpj};
    empresas.add(obj);
    return Map<String, dynamic>.from(obj);
  }

  // Equipamentos
  static Future<List<Map<String, dynamic>>> listEquipamentos() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return cloneList(equipamentos);
  }

  static Future<Map<String, dynamic>> createEquipamento(
      Map<String, dynamic> dto) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final obj = {"id": _equipAutoId++, ...dto};
    equipamentos.add(obj);
    return Map<String, dynamic>.from(obj);
  }

  // Funcionários
  static Future<List<Map<String, dynamic>>> fetchFuncionariosByEmpresa(
      int empresaId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return funcionarios.where((f) => f["empresa_id"] == empresaId).toList();
  }

  static Future<Map<String, dynamic>> createFuncionarioRaw(
      int empresaId,
      String nome,
      String matricula,
      String setor,
      String ghe,
      String cargo) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final obj = {
      "id": _funcAutoId++,
      "empresa_id": empresaId,
      "nome": nome,
      "matricula": matricula,
      "setor": setor,
      "ghe": ghe,
      "cargo": cargo,
    };
    funcionarios.add(obj);
    return Map<String, dynamic>.from(obj);
  }

  // Medições
  static Future<Map<String, dynamic>> createMedicao(
      Map<String, dynamic> dto) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final obj = {"id": _medicaoAutoId++, ...dto};
    medicoes.add(obj);
    return Map<String, dynamic>.from(obj);
  }

  static Future<List<Map<String, dynamic>>> listMedicoesByFuncionario(
      int funcionarioId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return medicoes.where((m) => m["funcionario_id"] == funcionarioId).toList();
  }

  // Usuários
  static Future<Map<String, dynamic>?> login(
      String identifier, String password) async {
    await Future.delayed(const Duration(milliseconds: 300));

    try {
      final user = users.firstWhere((u) =>
          (u["email"] == identifier || u["cpf"] == identifier) &&
          u["password"] == password);

      return {
        "token": "mock-token-123456",
        "user": {
          "id": user["id"],
          "nome": user["nome"],
          "email": user["email"],
          "cpf": user["cpf"],
          "role": user["role"],
          "telefone": user["telefone"],
        }
      };
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, dynamic>> createUserFromModel(User user) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final obj = {
      "id": _userAutoId++,
      "nome": user.nome,
      "cpf": user.cpf,
      "email": user.email,
      "telefone": user.telefone ?? '',
      "role": user.role ?? 'user',
      "password": '123456',
    };

    users.add(obj);

    return Map<String, dynamic>.from(obj);
  }
}
