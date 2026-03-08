// lib/app/data/local/db.dart
import 'package:drift/drift.dart';
import 'package:drift_sqflite/drift_sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'db.g.dart';

@DataClassName('MedicaoRow')
class Medicoes extends Table {
  TextColumn get id => text()();                        // UUID local (client_id)
  IntColumn  get version => integer().withDefault(const Constant(0))();
  TextColumn get funcionarioId => text()();
  TextColumn get equipamentoId => text()();
  DateTimeColumn get dataMedicao => dateTime().nullable()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  BoolColumn get dirty => boolean().withDefault(const Constant(false))();
  TextColumn get dirtyOp => text().nullable()();        // 'upsert' | 'delete'
  DateTimeColumn get localCreatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get localUpdatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('OutboxOpRow')
class OutboxOps extends Table {
  TextColumn get opId => text()();                      // UUID v4
  TextColumn get entity => text()();                    // 'medicoes'
  TextColumn get entityId => text()();                  // id local (client_id)
  TextColumn get opType => text()();                    // 'upsert' | 'delete'
  TextColumn get payload => text()();                   // JSON
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {opId};
}

@DataClassName('KvRow')
class KvStore extends Table {
  TextColumn get k => text()();
  TextColumn get v => text()();
  @override
  Set<Column<Object>> get primaryKey => {k};
}

@DriftDatabase(tables: [Medicoes, OutboxOps, KvStore])
class AppDatabase extends _$AppDatabase {
  AppDatabase._(QueryExecutor e) : super(e);

  // Síncrono: o await acontece dentro do LazyDatabase
  static AppDatabase open() {
    return AppDatabase._(
      LazyDatabase(() async {
        final dir = await getApplicationDocumentsDirectory();
        final filePath = p.join(dir.path, 'englabor.db');
        return SqfliteQueryExecutor(path: filePath);
      }),
    );
  }

  @override
  int get schemaVersion => 1;
}