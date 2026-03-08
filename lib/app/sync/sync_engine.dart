// lib/app/sync/sync_engine.dart
import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../data/repository/medicoes_repository.dart';

class SyncEngine {
  final MedicoesRepository repo;
  Timer? _timer;
  StreamSubscription<ConnectivityResult>? _connSub;
  bool _started = false;

  // Ajuste o intervalo aqui
  final Duration interval;

  SyncEngine(this.repo, {this.interval = const Duration(minutes: 2)});

  void start() {
    if (_started) return;
    _started = true;

    // 1ª rodada
    _kick();

    // Listener de rede
    _connSub = Connectivity().onConnectivityChanged.listen((status) {
      if (status != ConnectivityResult.none) {
        _kick();
      }
    });

    // Timer periódico
    _timer = Timer.periodic(interval, (_) => _kick());
  }

  Future<void> syncNow() => _kick();

  void stop() {
    _timer?.cancel();
    _timer = null;
    _connSub?.cancel();
    _connSub = null;
    _started = false;
  }

  Future<void> _kick() async {
    try {
      await repo.syncOnce();
    } catch (_) {
      // silencioso: próxima rodada tenta de novo
    }
  }
}