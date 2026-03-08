// lib/app/modules/auth/stores/auth_store.dart
import 'dart:convert';
import 'package:mobx/mobx.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../../../models/user.dart';
import '../services/auth_service.dart';

part 'auth_store.g.dart';

class AuthStore = _AuthStoreBase with _$AuthStore;

abstract class _AuthStoreBase with Store {
  final AuthService _service;
  _AuthStoreBase(this._service) {
    _initConnectivity();
    _loadPrefs();
  }

  // ------------ STATE ------------
  @observable
  String identifier = '';

  @observable
  String password = '';

  @observable
  bool rememberMe = true;

  @observable
  bool loading = false;

  @observable
  String? errorMessage;

  @observable
  String? token;

  @observable
  User? user;

  @observable
  bool isOnline = true;

  // ------------ PERSISTÊNCIA ------------
  static const _kRememberKey   = 'auth.remember';
  static const _kIdentifierKey = 'auth.identifier';
  static const _kPasswordKey   = 'auth.password';
  static const _kTokenKey      = 'auth.token';
  static const _kUserKey       = 'auth.user';

  SharedPreferences? _prefs;

  Future<void> _loadPrefs() async {
    _prefs = await SharedPreferences.getInstance();
    rememberMe = _prefs!.getBool(_kRememberKey) ?? true;
    identifier = _prefs!.getString(_kIdentifierKey) ?? '';
    password   = rememberMe ? (_prefs!.getString(_kPasswordKey) ?? '') : '';

    final t = _prefs!.getString(_kTokenKey);
    final u = _prefs!.getString(_kUserKey);
    if (t != null && t.isNotEmpty) token = t;
    if (u != null && u.isNotEmpty) {
      try {
        user = User.fromJson(jsonDecode(u) as Map<String, dynamic>);
      } catch (_) {}
    }
  }

  Future<void> _persist() async {
    if (_prefs == null) _prefs = await SharedPreferences.getInstance();
    await _prefs!.setBool(_kRememberKey, rememberMe);
    await _prefs!.setString(_kIdentifierKey, identifier);
    if (rememberMe) {
      await _prefs!.setString(_kPasswordKey, password);
    } else {
      await _prefs!.remove(_kPasswordKey);
    }
    if (token != null && token!.isNotEmpty) {
      await _prefs!.setString(_kTokenKey, token!);
    } else {
      await _prefs!.remove(_kTokenKey);
    }
    if (user != null) {
      await _prefs!.setString(_kUserKey, jsonEncode(user!.toJson()));
    } else {
      await _prefs!.remove(_kUserKey);
    }
  }

  // ------------ CONECTIVIDADE ------------
  final Connectivity _connectivity = Connectivity();

  void _initConnectivity() {
    _connectivity.checkConnectivity().then((c) {
      isOnline = c != ConnectivityResult.none;
    });
    _connectivity.onConnectivityChanged.listen((c) {
      isOnline = c != ConnectivityResult.none;
    });
  }

  // ------------ SETTERS (para compatibilidade com a sua UI) ------------
  @action
  void setRememberMe(bool v) {
    rememberMe = v;
    // já persiste a preferência de lembrar ou não
    _persist();
  }

  @action
  void setIdentifier(String v) {
    identifier = v;
  }

  @action
  void setPassword(String v) {
    password = v;
  }

  // ------------ AÇÕES ------------
  /// Login online (com fallback offline se já houver sessão válida).
  /// Funciona tanto `login()` (usa campos do store) quanto `login(idf, pwd)`.
  @action
  Future<bool> login([String? idf, String? pwd]) async {
    errorMessage = null;

    // Usa parâmetros se vierem, senão usa o estado atual do store
    final useIdentifier = (idf ?? identifier).trim();
    final usePassword   = (pwd ?? password);

    // Se estiver offline e já logado antes com as mesmas credenciais,
    // permite entrar para modo offline.
    final conn = await _connectivity.checkConnectivity();
    final offline = conn == ConnectivityResult.none;
    if (offline) {
      final canReuseSession = token != null &&
          token!.isNotEmpty &&
          identifier.trim() == useIdentifier.trim() &&
          (!rememberMe || password.isEmpty || password == usePassword);
      if (canReuseSession) {
        return true;
      } else {
        errorMessage =
            'Sem conexão. Faça login online pelo menos uma vez neste dispositivo.';
        return false;
      }
    }

    // Online: chama a API
    loading = true;
    try {
      final res = await _service.login(useIdentifier, usePassword);
      token = res['token'] as String;
      user  = User.fromJson((res['user'] as Map<String, dynamic>));

      // atualiza campos do store e persiste
      identifier = useIdentifier;
      password   = usePassword;
      await _persist();

      loading = false;
      return true;
    } catch (e) {
      loading = false;
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    }
  }

  @action
  Future<void> logout() async {
    user = null;
    token = null;
    if (!rememberMe) {
      password = '';
    }
    await _persist();
  }
}