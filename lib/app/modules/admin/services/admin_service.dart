import 'package:englabor_app/app/models/user.dart';
import 'package:englabor_app/app/data/mock_data.dart';

class AdminService {
  Future<Map<String, dynamic>> createUser(User user) async {
    final created = await MockData.createUserFromModel(user);
    return created;
  }
}
