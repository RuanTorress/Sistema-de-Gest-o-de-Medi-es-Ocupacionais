// lib/app/modules/admin/stores/users_store.dart
import 'package:englabor_app/app/models/user.dart';
import 'package:englabor_app/app/modules/admin/services/user_service.dart';
import 'package:englabor_app/app/utils/api_exception.dart';
import 'package:mobx/mobx.dart';

part 'user_store.g.dart';

class UsersStore = _UsersStoreBase with _$UsersStore;

abstract class _UsersStoreBase with Store {
  final UsersService _service;
  _UsersStoreBase(this._service);

  @observable
  ObservableList<User> users = ObservableList<User>();

  @observable
  bool loading = false;

  @observable
  String? errorMessage;

  @observable
  String search = '';

  @observable
  String roleFilter = '';

  @observable
  int page = 1;

  @observable
  int limit = 20;

  @observable
  int total = 0;

  @observable
  String sortBy = 'created_at';

  @observable
  String sortDir = 'desc';

  @computed
  int get totalPages => (total / limit).ceil();

  @action
  void setSearch(String value) => search = value;

  @action
  void setRoleFilter(String value) => roleFilter = value;

  @action
  void setPage(int value) => page = value;

  @action
  void setLimit(int value) => limit = value;

  @action
  void setSort(String by, String dir) {
    sortBy = by;
    sortDir = dir;
  }

  @action
  Future<void> fetch() async {
    loading = true;
    errorMessage = null;
    try {
      final result = await _service.list(
        page: page,
        limit: limit,
        q: search.isEmpty ? null : search,
        role: roleFilter.isEmpty ? null : roleFilter,
        sortBy: sortBy,
        sortDir: sortDir,
      );
      users
        ..clear()
        ..addAll(result.items);
      total = result.total;
    } catch (e) {
      errorMessage = e is ApiException ? e.message : e.toString();
    } finally {
      loading = false;
    }
  }

  @action
  Future<bool> create({
    required String nome,
    required String cpf,
    required String email,
    String? telefone,
    required String password,
    String role = 'user',
  }) async {
    loading = true;
    errorMessage = null;
    try {
      final created = await _service.create(
        nome: nome,
        cpf: cpf,
        email: email,
        telefone: telefone,
        password: password,
        role: role,
      );
      users.insert(0, created);
      total += 1;
      return true;
    } catch (e) {
      errorMessage = e is ApiException ? e.message : e.toString();
      return false;
    } finally {
      loading = false;
    }
  }

  @action
  Future<bool> update(
    int id, {
    required String nome,
    required String cpf,
    required String email,
    String? telefone,
    required String role,
  }) async {
    loading = true;
    errorMessage = null;
    try {
      final updated = await _service.update(
        id,
        nome: nome,
        cpf: cpf,
        email: email,
        telefone: telefone,
        role: role,
      );
      final idx = users.indexWhere((u) => u.id == id);
      if (idx >= 0) {
        users[idx] = updated;
      }
      return true;
    } catch (e) {
      errorMessage = e is ApiException ? e.message : e.toString();
      return false;
    } finally {
      loading = false;
    }
  }

// NOVO: resetar senha para "123mudar"
  @action
  Future<bool> resetPassword(int id, {String newPassword = '123mudar'}) async {
    loading = true;
    errorMessage = null;
    try {
      await _service.resetPassword(id, newPassword: newPassword);
      return true;
    } catch (e) {
      errorMessage = e is ApiException ? e.message : e.toString();
      return false;
    } finally {
      loading = false;
    }
  }

  @action
  Future<bool> changePassword(int id, String _old, String _new) async {
    return resetPassword(id); // reseta para "123mudar"
  }

  @action
  Future<bool> remove(int id) async {
    loading = true;
    errorMessage = null;
    try {
      await _service.delete(id);
      users.removeWhere((u) => u.id == id);
      total = total > 0 ? total - 1 : 0;
      return true;
    } catch (e) {
      errorMessage = e is ApiException ? e.message : e.toString();
      return false;
    } finally {
      loading = false;
    }
  }
}
