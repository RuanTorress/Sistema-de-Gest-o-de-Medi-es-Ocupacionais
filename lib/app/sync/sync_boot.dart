// lib/app/sync/sync_boot.dart
import 'package:flutter/widgets.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'sync_engine.dart';

/// Liga o SyncEngine sem alterar a sua UI.
/// Chame SyncBoot.ensureStarted() no build() da Home.
class SyncBoot {
  static bool _started = false;

  static void ensureStarted() {
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Modular.get<SyncEngine>().start();
    });
  }
}