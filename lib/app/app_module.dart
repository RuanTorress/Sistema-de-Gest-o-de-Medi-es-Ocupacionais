// lib/app/app_module.dart
import 'package:englabor_app/app/modules/funcionarios/funcionarios_module.dart';
import 'package:flutter_modular/flutter_modular.dart';

// módulos …
import 'modules/auth/auth_module.dart';
import 'modules/home/home_module.dart';
import 'modules/empresas/empresas_module.dart';
import 'modules/medicoes/medicoes_module.dart';
import 'modules/equipamentos/equipamentos_module.dart';
import 'modules/admin/admin_module.dart';
import 'modules/ruido/ruido_module.dart';
import 'modules/quimica/quimica_module.dart';
import 'modules/medicos/medicos_module.dart';

// serviços/stores globais
import 'modules/auth/services/auth_service.dart';
import 'modules/auth/stores/auth_store.dart';

// ⬇️ offline/sync
import 'data/local/db.dart';
import 'data/local/medicoes_dao.dart';
import 'data/repository/medicoes_repository.dart';
import 'sync/sync_engine.dart';

class AppModule extends Module {
  @override
  final List<Bind> binds = [
    // Auth
    Bind.singleton((i) => AuthService()),
    Bind.singleton((i) => AuthStore(i<AuthService>())),

    // DB + DAO + Repo + Sync
    Bind.singleton<AppDatabase>((i) => AppDatabase.open()),
    Bind.lazySingleton<MedicoesDao>((i) => MedicoesDao(i<AppDatabase>())),
    Bind.lazySingleton<MedicoesRepository>(
      (i) => MedicoesRepository(i<MedicoesDao>(), i<AppDatabase>()),
    ),
    Bind.singleton<SyncEngine>((i) => SyncEngine(i<MedicoesRepository>())),
  ];

  @override
  final List<ModularRoute> routes = [
    ModuleRoute('/', module: AuthModule()),
    ModuleRoute('/home', module: HomeModule()),
    ModuleRoute('/empresas', module: EmpresasModule()),
    ModuleRoute('/funcionarios', module: FuncionariosModule()),
    ModuleRoute('/equipamentos', module: EquipamentosModule()),
    ModuleRoute('/medicoes', module: MedicoesModule()),
    ModuleRoute('/admin', module: AdminModule()),
    ModuleRoute('/ruido', module: RuidoModule()),
    ModuleRoute('/quimica', module: QuimicaModule()),
    ModuleRoute('/medicos', module: MedicosModule()),
  ];
}
