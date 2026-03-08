// lib/app/modules/quimica/quimica_module.dart
import 'package:flutter_modular/flutter_modular.dart';
import 'pages/quimica_page.dart';

class QuimicaModule extends Module {
  @override
  List<Bind> get binds => [];

  @override
  List<ModularRoute> get routes => [
        ChildRoute('/', child: (_, __) => const QuimicaPage()),
      ];
}
