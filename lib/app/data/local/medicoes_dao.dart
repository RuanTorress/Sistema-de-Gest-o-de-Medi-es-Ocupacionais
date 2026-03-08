// lib/app/data/local/medicoes_dao.dart
import 'dart:convert';
import 'package:drift/drift.dart';
import 'db.dart';

part 'medicoes_dao.g.dart';

@DriftAccessor(tables: [Medicoes, OutboxOps, KvStore])
class MedicoesDao extends DatabaseAccessor<AppDatabase>
    with _$MedicoesDaoMixin {
  MedicoesDao(AppDatabase db) : super(db);

  // Lista somente não-deletados, ordenados por atualização
  Stream<List<MedicaoRow>> watchAll() {
    final q = (select(medicoes)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
    return q;
  }

  // Upsert local com opção de marcar como sujo (dirty)
  Future<void> upsertLocal(MedicoesCompanion data,
      {bool markDirty = false}) async {
    final toWrite = markDirty
        ? data.copyWith(
            dirty: const Value(true),
            dirtyOp: const Value('upsert'),
            localUpdatedAt: Value(DateTime.now()),
          )
        : data;
    await into(medicoes).insertOnConflictUpdate(toWrite);
  }

  Future<void> markDeletedLocal(String id) async {
    await (update(medicoes)..where((t) => t.id.equals(id))).write(
      MedicoesCompanion(
        deletedAt: Value(DateTime.now()),
        dirty: const Value(true),
        dirtyOp: const Value('delete'),
        localUpdatedAt: Value(DateTime.now()),
      ),
    );
  }

  // Helpers
  Future<MedicaoRow?> findById(String id) =>
      (select(medicoes)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> saveKV(String k, String v) async {
    await into(kvStore).insertOnConflictUpdate(KvStoreCompanion.insert(k: k, v: v));
  }

  Future<String?> getKV(String k) async {
    final r =
        await (select(kvStore)..where((t) => t.k.equals(k))).getSingleOrNull();
    return r?.v;
  }

  // Serialização do payload local (garante client_id/versão)
  static String mergePayloadJson(String id, int version, String originalJson) {
    final Map<String, dynamic> base =
        (originalJson.isNotEmpty) ? (jsonDecode(originalJson) as Map).cast<String, dynamic>() : {};
    base['client_id'] = id;
    base['version'] = version;
    return jsonEncode(base);
  }
}