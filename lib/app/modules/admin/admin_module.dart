import 'package:englabor_app/app/modules/admin/pages/admin_page.dart';
import 'package:englabor_app/app/modules/admin/pages/user_page.dart';
import 'package:englabor_app/app/modules/admin/services/user_service.dart';
import 'package:englabor_app/app/modules/admin/stores/user_store.dart';
import 'package:flutter_modular/flutter_modular.dart';

class AdminModule extends Module {
  @override
  List<Bind> get binds => [
        Bind.lazySingleton((i) => UsersService()),
        Bind.singleton((i) => UsersStore(i<UsersService>())),
      ];

  @override
  List<ModularRoute> get routes => [
        ChildRoute(Modular.initialRoute, child: (_, __) => const AdminPage()),
        ChildRoute('/usuarios/', child: (_, __) => const UsersPage()),
      ];
}
