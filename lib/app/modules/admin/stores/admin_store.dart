import 'package:mobx/mobx.dart';
part 'admin_store.g.dart';

class AdminStore = _AdminStoreBase with _$AdminStore;

abstract class _AdminStoreBase with Store {
  // aqui você pode colocar flags, contadores, etc.
}