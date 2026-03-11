import 'package:flutter_riverpod/legacy.dart';

final authProvider = StateNotifierProvider<AuthController, bool>((ref) {
  return AuthController();
});

class AuthController extends StateNotifier<bool> {
  AuthController() : super(false);

  final String defaultEmail = "harsh@gmail.com";
  final String defaultPassword = "12345";

  bool login(String email, String password) {
    if (email == defaultEmail && password == defaultPassword) {
      state = true;
      return true;
    }
    return false;
  }

  void logout() {
    state = false;
  }
}