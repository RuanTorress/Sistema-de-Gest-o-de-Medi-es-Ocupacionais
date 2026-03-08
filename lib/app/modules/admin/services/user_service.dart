// lib/app/modules/admin/services/users_service.dart

import 'package:englabor_app/app/data/mock_data.dart';
import 'package:englabor_app/app/models/user.dart';

class UsersService {
  Future<UsersResult> list({
    int page = 1,
    int limit = 20,
    String? q,
    String? role,
    String sortBy = 'created_at',
    String sortDir = 'desc',
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final raw = MockData.cloneList(MockData.users);

    List<Map<String, dynamic>> filtered = List.from(raw);

    if (q != null && q.isNotEmpty) {
      filtered = filtered
          .where((u) =>
              u["nome"].toString().toLowerCase().contains(q.toLowerCase()) ||
              u["email"].toString().toLowerCase().contains(q.toLowerCase()) ||
              u["cpf"].toString().contains(q))
          .toList();
    }

    if (role != null && role.isNotEmpty) {
      filtered = filtered.where((u) => u["role"] == role).toList();
    }

    final start = (page - 1) * limit;
    final end = start + limit;

    final itemsRaw =
        filtered.sublist(start, end > filtered.length ? filtered.length : end);

    final items = itemsRaw.map((m) => User.fromJson(m)).toList();

    return UsersResult(
      items: items,
      page: page,
      limit: limit,
      total: filtered.length,
    );
  }

  Future<User> getById(int id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final raw = MockData.users.firstWhere((u) => u["id"] == id);
    return User.fromJson(raw);
  }

  Future<User> create({
    required String nome,
    required String cpf,
    required String email,
    String? telefone,
    required String password,
    String role = 'user',
  }) async {
    final user = User(
      id: 0,
      nome: nome,
      cpf: cpf,
      email: email,
      telefone: telefone,
      role: role,
    );

    final created = await MockData.createUserFromModel(user);
    return User.fromJson(created);
  }

  Future<User> update(
    int id, {
    required String nome,
    required String cpf,
    required String email,
    String? telefone,
    required String role,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final index = MockData.users.indexWhere((u) => u["id"] == id);

    final updated = {
      "id": id,
      "nome": nome,
      "cpf": cpf,
      "email": email,
      "telefone": telefone ?? '',
      "role": role,
    };

    if (index != -1) {
      MockData.users[index] = updated;
    }

    return User.fromJson(updated);
  }

  Future<void> resetPassword(int id, {String newPassword = '123mudar'}) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = MockData.users.indexWhere((u) => u["id"] == id);
    if (index != -1) MockData.users[index]["password"] = newPassword;
  }

  Future<void> delete(int id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    MockData.users.removeWhere((u) => u["id"] == id);
  }
}

class UsersResult {
  final List<User> items;
  final int page;
  final int limit;
  final int total;

  UsersResult({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
  });
}
