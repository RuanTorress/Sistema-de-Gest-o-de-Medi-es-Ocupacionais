// lib/app/data/repository/medicoes_repository.dart
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value, InsertMode;
import 'package:uuid/uuid.dart';

import '../../utils/env.dart';
import '../local/db.dart';
import '../local/medicoes_dao.dart';

class MedicoesRepository {
  final MedicoesDao dao;
  final AppDatabase db;

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: Env.API_URL,
      headers: {'x-api-key': Env.API_TOKEN}, // <- backend espera x-api-key
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );

  MedicoesRepository(this.dao, this.db);

  // UI consome do local
  Stream<List<MedicaoRow>> watchAll() => dao.watchAll();

  // Cria/Atualiza local + enqueue outbox
  Future<void> createOrUpdate(Map<String, dynamic> json) async {
    final String id =
        (json['client_id'] as String?) ?? (json['id'] as String?) ?? const Uuid().v4();
    final int version = (json['version'] as int?) ?? 0;

    final DateTime? dataMedicao = _parseDate(json['data_medicao']);

    final String funcionarioId = '${json['funcionario_id']}';
    final String equipamentoId = '${json['equipamento_id']}';

    final String payload = MedicoesDao.mergePayloadJson(
      id,
      version,
      jsonEncode(json),
    );

    await db.transaction(() async {
      // Upsert local
      await dao.upsertLocal(
        MedicoesCompanion.insert(
          id: id, // String (obrigatório)
          version: Value(version), // ok Value
          funcionarioId: funcionarioId, // String
          equipamentoId: equipamentoId, // String
          dataMedicao: Value(dataMedicao), // nullable
          payloadJson: payload, // String
          updatedAt: DateTime.now(),
          deletedAt: const Value.absent(),
        ),
        markDirty: true,
      );

      // Enfileira outbox
      await db.into(db.outboxOps).insert(
            OutboxOpsCompanion.insert(
              opId: const Uuid().v4(),
              entity: 'medicoes',
              entityId: id,
              opType: 'upsert',
              payload: jsonEncode({
                'client_id': id,
                'version': version,
                // Envia somente campos conhecidos; se vierem a mais, passam no payloadJson
                'funcionario_id': int.tryParse(funcionarioId),
                'equipamento_id': int.tryParse(equipamentoId),
                'data_medicao': dataMedicao?.toIso8601String(),
                // campos opcionais como 'avaliador_id', 'status', etc podem ser adicionados aqui
              }),
            ),
            mode: InsertMode.insertOrIgnore,
          );
    });
  }

  Future<void> delete(String id) async {
    await db.transaction(() async {
      await dao.markDeletedLocal(id);

      await db.into(db.outboxOps).insert(
            OutboxOpsCompanion.insert(
              opId: const Uuid().v4(),
              entity: 'medicoes',
              entityId: id,
              opType: 'delete',
              payload: jsonEncode({'client_id': id}),
            ),
            mode: InsertMode.insertOrIgnore,
          );
    });
  }

  // === SYNC ===
  Future<void> syncOnce() async {
    await _push();
    await _pull();
  }

  Future<void> _push() async {
    final pending = await (db.select(db.outboxOps)).get();
    if (pending.isEmpty) return;

    for (final op in pending) {
      try {
        final payload = jsonDecode(op.payload) as Map<String, dynamic>;

        final res = await _dio.post(
          '/api/v1/sync/push',
          data: {
            'ops': [
              {
                'op_id': op.opId,
                'entity': op.entity,
                'type': op.opType,
                'payload': payload,
              }
            ]
          },
        );

        // sucesso
        if (res.data is Map && res.data['result'] is List) {
          final List result = res.data['result'];
          if (result.isNotEmpty) {
            final server = result.first as Map<String, dynamic>;

            // Atualiza local pós-push
            await db.transaction(() async {
              await (db.delete(db.outboxOps)
                    ..where((t) => t.opId.equals(op.opId)))
                  .go();

              final String clientId =
                  (server['client_id'] as String?) ?? op.entityId;

              await (db.update(db.medicoes)
                    ..where((t) => t.id.equals(clientId)))
                  .write(
                MedicoesCompanion(
                  version: Value((server['version'] ?? 0) as int),
                  updatedAt:
                      Value(_parseDate(server['updated_at']) ?? DateTime.now()),
                  deletedAt: Value(_parseDate(server['deleted_at'])),
                  dirty: const Value(false),
                  dirtyOp: const Value(null),
                ),
              );
            });
          }
        }
      } on DioException catch (e) {
        // conflito: atualiza local com servidor (server-wins)
        if (e.response?.statusCode == 409 &&
            e.response?.data is Map &&
            e.response!.data['server'] != null) {
          final server = e.response!.data['server'] as Map<String, dynamic>;
          final String clientId =
              (server['client_id'] as String?) ?? op.entityId;

          await db.transaction(() async {
            await db.into(db.medicoes).insertOnConflictUpdate(
                  MedicoesCompanion.insert(
                    id: clientId,
                    version: Value((server['version'] ?? 0) as int),
                    funcionarioId: '${server['funcionario_id']}',
                    equipamentoId: '${server['equipamento_id']}',
                    dataMedicao: Value(_parseDate(server['data_medicao'])),
                    payloadJson: jsonEncode(server),
                    updatedAt:
                        _parseDate(server['updated_at']) ?? DateTime.now(),
                    deletedAt: Value(_parseDate(server['deleted_at'])),
                  ),
                );
            // remove a op em conflito (substituímos pelo estado do servidor)
            await (db.delete(db.outboxOps)..where((t) => t.opId.equals(op.opId)))
                .go();
          });
        } else {
          // marca tentativa/erro (retentativas automáticas via timer)
          await (db.update(db.outboxOps)..where((t) => t.opId.equals(op.opId)))
              .write(
            OutboxOpsCompanion(
              attempts: Value(op.attempts + 1),
              lastError: Value(e.message ?? 'error'),
            ),
          );
        }
      }
    }
  }

  Future<void> _pull() async {
    final last = await dao.getKV('last_sync_at');
    final res = await _dio.get('/api/v1/sync/pull', queryParameters: {'since': last});

    if (!(res.data is Map) || res.data['medicoes'] is! List) return;

    final items = (res.data['medicoes'] as List).cast<Map<String, dynamic>>();

    await db.transaction(() async {
      for (final it in items) {
        final String clientId =
            (it['client_id'] as String?) ?? const Uuid().v4();

        await db.into(db.medicoes).insertOnConflictUpdate(
              MedicoesCompanion.insert(
                id: clientId,
                version: Value((it['version'] ?? 0) as int),
                funcionarioId: '${it['funcionario_id']}',
                equipamentoId: '${it['equipamento_id']}',
                dataMedicao: Value(_parseDate(it['data_medicao'])),
                payloadJson: jsonEncode(it),
                updatedAt: _parseDate(it['updated_at']) ?? DateTime.now(),
                deletedAt: Value(_parseDate(it['deleted_at'])),
              ),
            );
      }
      await dao.saveKV('last_sync_at', DateTime.now().toUtc().toIso8601String());
    });
  }

  // Utils
  DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    final s = v.toString();
    try {
      return DateTime.parse(s);
    } catch (_) {
      return null;
    }
  }
}