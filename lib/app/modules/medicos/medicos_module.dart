import 'package:flutter_modular/flutter_modular.dart';
import 'pages/medicos_page.dart';

class MedicosModule extends Module {
  @override
  List<Bind> get binds => [];

  @override
  List<ModularRoute> get routes => [
        ChildRoute(Modular.initialRoute, child: (_, __) => const MedicosPage()),
      ];
}
