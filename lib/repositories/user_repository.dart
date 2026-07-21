import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../core/database/database_helper.dart';
import '../core/services/password_service.dart';
import '../models/app_user.dart';

class UserRepository {
  UserRepository._();

  static final UserRepository instance =
      UserRepository._();

  Future<String> generateUserCode() async {
    final db =
        await DatabaseHelper.instance.database;

    final result = await db.rawQuery(
      '''
      SELECT MAX(id) AS maxId
      FROM users
      ''',
    );

    final nextId =
        ((result.first['maxId'] as int?) ?? 0) + 1;

    return 'USR${nextId.toString().padLeft(4, '0')}';
  }

  Future<int> createUser(
    AppUser user, {
    DatabaseExecutor? executor,
  }) async {
    final db =
        executor ??
            await DatabaseHelper.instance.database;

    return db.insert(
      'users',
      user.toMap(),
      conflictAlgorithm:
          ConflictAlgorithm.abort,
    );
  }

  Future<AppUser?> getUserByUsername(
    String username,
  ) async {
    final db =
        await DatabaseHelper.instance.database;

    final result = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return AppUser.fromMap(
      result.first,
    );
  }

  Future<AppUser?> authenticate({
    required String username,
    required String password,
  }) async {
    final user =
        await getUserByUsername(
      username,
    );

    if (user == null) {
      return null;
    }

    if (!user.isActive) {
      return null;
    }

    final valid =
        PasswordService.verify(
      password: password,
      passwordHash:
          user.passwordHash,
    );

    if (!valid) {
      return null;
    }

    await updateLastLogin(
      user.id!,
    );

    return user;
  }

  Future<void> updateLastLogin(
    int userId, {
    DatabaseExecutor? executor,
  }) async {
    final db =
        executor ??
            await DatabaseHelper.instance.database;

    await db.update(
      'users',
      {
        'lastLogin':
            DateTime.now()
                .toIso8601String(),
        'updatedAt':
            DateTime.now()
                .toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<List<AppUser>>
      getAllUsers() async {
    final db =
        await DatabaseHelper.instance.database;

    final result = await db.query(
      'users',
      orderBy: 'fullName ASC',
    );

    return result
        .map(
          (e) => AppUser.fromMap(e),
        )
        .toList();
  }

  Future<void> setUserActive(
    int userId,
    bool active, {
    DatabaseExecutor? executor,
  }) async {
    final db =
        executor ??
            await DatabaseHelper.instance.database;

    await db.update(
      'users',
      {
        'isActive':
            active ? 1 : 0,
        'updatedAt':
            DateTime.now()
                .toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
  }
  Future<int> updateUser(AppUser user) async {
  final db = await DatabaseHelper.instance.database;

  return db.update(
    'users',
    user.toMap(),
    where: 'id = ?',
    whereArgs: [user.id],
  );
}
}