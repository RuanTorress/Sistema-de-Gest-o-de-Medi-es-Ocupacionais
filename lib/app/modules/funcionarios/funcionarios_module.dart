import 'package:flutter_modular/flutter_modular.dart';
import 'stores/funcionarios_store.dart';
import 'services/funcionarios_service.dart';
import 'pages/funcionarios_page.dart';
import 'pages/funcionarios_overview_page.dart';

class FuncionariosModule extends Module {
  @override
  List<Bind> get binds => [
        Bind.singleton((i) => FuncionariosService()),
        Bind.singleton((i) => FuncionariosStore(i<FuncionariosService>())),
      ];

  @override
  List<ModularRoute> get routes => [
        // visão geral de todos os funcionários
        ChildRoute(
          Modular.initialRoute,
          child: (_, __) => const FuncionariosOverviewPage(),
        ),
        // funcionários de uma empresa específica
        ChildRoute(
          '/:empresaId',
          child: (_, args) {
            final id = int.parse(args.params['empresaId']);
            return FuncionariosPage(empresaId: id);
          },
        ),
      ];
}
