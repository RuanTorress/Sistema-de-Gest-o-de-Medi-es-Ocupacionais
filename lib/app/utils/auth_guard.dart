
import 'package:flutter_modular/flutter_modular.dart';
import '../modules/auth/stores/auth_store.dart';

class AuthGuard extends RouteGuard {
  AuthGuard() : super(redirectTo: '/login');

  @override
  Future<bool> canActivate(String path, ModularRoute route) async {
    final auth = Modular.get<AuthStore>();
    return auth.user != null && (auth.token?.isNotEmpty ?? false);
  }
}
