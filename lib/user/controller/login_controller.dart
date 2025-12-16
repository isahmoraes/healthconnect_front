import 'package:healthconnect_front/user/service/login_service.dart';

class LoginController {
  final LoginService service = LoginService();

  Future<bool> login(String email, String password) async {
    if (email.isEmpty || password.isEmpty) return false;

    try {
      final success = await service.login(email: email, password: password);
      return true;
    } catch (e) {
      print("Erro no login: $e");
      return false;
    }
  }
}
