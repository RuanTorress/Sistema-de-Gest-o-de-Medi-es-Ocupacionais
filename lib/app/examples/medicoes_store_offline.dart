
import 'dart:async';
import 'package:mobx/mobx.dart';
import 'package:flutter_modular/flutter_modular.dart';
import '../data/repository/medicoes_repository.dart';

part 'medicoes_store_offline.g.dart';

class MedicoesStoreOffline = _MedicoesStoreOffline with _$MedicoesStoreOffline;

abstract class _MedicoesStoreOffline with Store {
  final MedicoesRepository _repo = Modular.get<MedicoesRepository>();

  @observable
  ObservableList<Map<String, dynamic>> items = ObservableList.of([]);

  StreamSubscription? _sub;

  void observe() {
    _sub?.cancel();
    _sub = _repo.watchAll().listen((rows) {
      items = ObservableList.of(rows.map((r) => {
        'id': r.id,
        'version': r.version,
        'payload': r.payloadJson,
        'updated_at': r.updatedAt.toIso8601String(),
        'deleted_at': r.deletedAt?.toIso8601String(),
      }).toList());
    });
  }

  Future<void> save(Map<String, dynamic> json) => _repo.createOrUpdate(json);
  Future<void> remove(String id) => _repo.delete(id);

  void dispose() => _sub?.cancel();
}
