import '../../models/app_user.dart';

import '../../repositories/user_repository.dart';

import 'password_service.dart';

class UserService {
  UserService._();

  static final UserService instance =
      UserService._();

  final UserRepository _repository =
      UserRepository.instance;

  Future<List<AppUser>> getAllUsers() {
    return _repository.getAllUsers();
  }

  Future<void> createUser({
    required String fullName,
    required String username,
    required String password,
    required String role,
  }) async {
    if (fullName.trim().isEmpty) {
      throw Exception(
        'Full name is required.',
      );
    }

    if (username.trim().isEmpty) {
      throw Exception(
        'Username is required.',
      );
    }

    if (password.isEmpty) {
      throw Exception(
        'Password is required.',
      );
    }

    final existing =
        await _repository.getUserByUsername(
      username.trim(),
    );

    if (existing != null) {
      throw Exception(
        'Username already exists.',
      );
    }

    final now = DateTime.now();

    final user = AppUser(
      userCode:
          await _repository.generateUserCode(),
      fullName: fullName.trim(),
      username: username.trim(),
      passwordHash:
          PasswordService.hash(password),
      role: role,
      isActive: true,
      lastLogin: null,
      createdAt: now,
      updatedAt: now,
    );

    await _repository.createUser(user);
  }

  Future<void> setUserActive(
    int userId,
    bool active,
  ) {
    return _repository.setUserActive(
      userId,
      active,
    );
  }
}