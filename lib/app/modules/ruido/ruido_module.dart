// lib/app/modules/ruido/ruido_module.dart
import 'package:flutter_modular/flutter_modular.dart';
import 'pages/ruido_page.dart';

class RuidoModule extends Module {
  @override
  List<Bind> get binds => [];

  @override
  List<ModularRoute> get routes => [
        ChildRoute('/', child: (_, __) => const RuidoPage()),
      ];
}
