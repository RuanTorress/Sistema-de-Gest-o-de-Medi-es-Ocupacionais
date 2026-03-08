// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$UsersStore on _UsersStoreBase, Store {
  Computed<int>? _$totalPagesComputed;

  @override
  int get totalPages =>
      (_$totalPagesComputed ??= Computed<int>(() => super.totalPages,
              name: '_UsersStoreBase.totalPages'))
          .value;

  late final _$usersAtom =
      Atom(name: '_UsersStoreBase.users', context: context);

  @override
  ObservableList<User> get users {
    _$usersAtom.reportRead();
    return super.users;
  }

  @override
  set users(ObservableList<User> value) {
    _$usersAtom.reportWrite(value, super.users, () {
      super.users = value;
    });
  }

  late final _$loadingAtom =
      Atom(name: '_UsersStoreBase.loading', context: context);

  @override
  bool get loading {
    _$loadingAtom.reportRead();
    return super.loading;
  }

  @override
  set loading(bool value) {
    _$loadingAtom.reportWrite(value, super.loading, () {
      super.loading = value;
    });
  }

  late final _$errorMessageAtom =
      Atom(name: '_UsersStoreBase.errorMessage', context: context);

  @override
  String? get errorMessage {
    _$errorMessageAtom.reportRead();
    return super.errorMessage;
  }

  @override
  set errorMessage(String? value) {
    _$errorMessageAtom.reportWrite(value, super.errorMessage, () {
      super.errorMessage = value;
    });
  }

  late final _$searchAtom =
      Atom(name: '_UsersStoreBase.search', context: context);

  @override
  String get search {
    _$searchAtom.reportRead();
    return super.search;
  }

  @override
  set search(String value) {
    _$searchAtom.reportWrite(value, super.search, () {
      super.search = value;
    });
  }

  late final _$roleFilterAtom =
      Atom(name: '_UsersStoreBase.roleFilter', context: context);

  @override
  String get roleFilter {
    _$roleFilterAtom.reportRead();
    return super.roleFilter;
  }

  @override
  set roleFilter(String value) {
    _$roleFilterAtom.reportWrite(value, super.roleFilter, () {
      super.roleFilter = value;
    });
  }

  late final _$pageAtom = Atom(name: '_UsersStoreBase.page', context: context);

  @override
  int get page {
    _$pageAtom.reportRead();
    return super.page;
  }

  @override
  set page(int value) {
    _$pageAtom.reportWrite(value, super.page, () {
      super.page = value;
    });
  }

  late final _$limitAtom =
      Atom(name: '_UsersStoreBase.limit', context: context);

  @override
  int get limit {
    _$limitAtom.reportRead();
    return super.limit;
  }

  @override
  set limit(int value) {
    _$limitAtom.reportWrite(value, super.limit, () {
      super.limit = value;
    });
  }

  late final _$totalAtom =
      Atom(name: '_UsersStoreBase.total', context: context);

  @override
  int get total {
    _$totalAtom.reportRead();
    return super.total;
  }

  @override
  set total(int value) {
    _$totalAtom.reportWrite(value, super.total, () {
      super.total = value;
    });
  }

  late final _$sortByAtom =
      Atom(name: '_UsersStoreBase.sortBy', context: context);

  @override
  String get sortBy {
    _$sortByAtom.reportRead();
    return super.sortBy;
  }

  @override
  set sortBy(String value) {
    _$sortByAtom.reportWrite(value, super.sortBy, () {
      super.sortBy = value;
    });
  }

  late final _$sortDirAtom =
      Atom(name: '_UsersStoreBase.sortDir', context: context);

  @override
  String get sortDir {
    _$sortDirAtom.reportRead();
    return super.sortDir;
  }

  @override
  set sortDir(String value) {
    _$sortDirAtom.reportWrite(value, super.sortDir, () {
      super.sortDir = value;
    });
  }

  late final _$fetchAsyncAction =
      AsyncAction('_UsersStoreBase.fetch', context: context);

  @override
  Future<void> fetch() {
    return _$fetchAsyncAction.run(() => super.fetch());
  }

  late final _$createAsyncAction =
      AsyncAction('_UsersStoreBase.create', context: context);

  @override
  Future<bool> create(
      {required String nome,
      required String cpf,
      required String email,
      String? telefone,
      required String password,
      String role = 'user'}) {
    return _$createAsyncAction.run(() => super.create(
        nome: nome,
        cpf: cpf,
        email: email,
        telefone: telefone,
        password: password,
        role: role));
  }

  late final _$updateAsyncAction =
      AsyncAction('_UsersStoreBase.update', context: context);

  @override
  Future<bool> update(int id,
      {required String nome,
      required String cpf,
      required String email,
      String? telefone,
      required String role}) {
    return _$updateAsyncAction.run(() => super.update(id,
        nome: nome, cpf: cpf, email: email, telefone: telefone, role: role));
  }

  late final _$resetPasswordAsyncAction =
      AsyncAction('_UsersStoreBase.resetPassword', context: context);

  @override
  Future<bool> resetPassword(int id, {String newPassword = '123mudar'}) {
    return _$resetPasswordAsyncAction
        .run(() => super.resetPassword(id, newPassword: newPassword));
  }

  late final _$changePasswordAsyncAction =
      AsyncAction('_UsersStoreBase.changePassword', context: context);

  @override
  Future<bool> changePassword(int id, String _old, String _new) {
    return _$changePasswordAsyncAction
        .run(() => super.changePassword(id, _old, _new));
  }

  late final _$removeAsyncAction =
      AsyncAction('_UsersStoreBase.remove', context: context);

  @override
  Future<bool> remove(int id) {
    return _$removeAsyncAction.run(() => super.remove(id));
  }

  late final _$_UsersStoreBaseActionController =
      ActionController(name: '_UsersStoreBase', context: context);

  @override
  void setSearch(String value) {
    final _$actionInfo = _$_UsersStoreBaseActionController.startAction(
        name: '_UsersStoreBase.setSearch');
    try {
      return super.setSearch(value);
    } finally {
      _$_UsersStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setRoleFilter(String value) {
    final _$actionInfo = _$_UsersStoreBaseActionController.startAction(
        name: '_UsersStoreBase.setRoleFilter');
    try {
      return super.setRoleFilter(value);
    } finally {
      _$_UsersStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setPage(int value) {
    final _$actionInfo = _$_UsersStoreBaseActionController.startAction(
        name: '_UsersStoreBase.setPage');
    try {
      return super.setPage(value);
    } finally {
      _$_UsersStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setLimit(int value) {
    final _$actionInfo = _$_UsersStoreBaseActionController.startAction(
        name: '_UsersStoreBase.setLimit');
    try {
      return super.setLimit(value);
    } finally {
      _$_UsersStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setSort(String by, String dir) {
    final _$actionInfo = _$_UsersStoreBaseActionController.startAction(
        name: '_UsersStoreBase.setSort');
    try {
      return super.setSort(by, dir);
    } finally {
      _$_UsersStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
users: ${users},
loading: ${loading},
errorMessage: ${errorMessage},
search: ${search},
roleFilter: ${roleFilter},
page: ${page},
limit: ${limit},
total: ${total},
sortBy: ${sortBy},
sortDir: ${sortDir},
totalPages: ${totalPages}
    ''';
  }
}
