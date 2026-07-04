import '../../models/app_user.dart';
import '../../repositories/user_repository.dart';
import 'session_service.dart';

class AuthenticationService {
  AuthenticationService._();

  static final AuthenticationService instance =
      AuthenticationService._();

  Future<AppUser?> login({
    required String username,
    required String password,
  }) async {
    final user = await UserRepository.instance.authenticate(
      username: username,
      password: password,
    );

    if (user == null) {
      return null;
    }

    SessionService.instance.login(user);

    return user;
  }

  void logout() {
    SessionService.instance.logout();
  }
}