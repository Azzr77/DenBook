import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../core/database/database_helper.dart';

class SettingsRepository {
  SettingsRepository._();

  static final SettingsRepository instance = SettingsRepository._();

  Future<void> setValue(
    String key,
    String value, {
    DatabaseExecutor? executor,
  }) async {
    final db = executor ?? await DatabaseHelper.instance.database;

    await db.insert(
      'settings',
      {
        'settingKey': key,
        'settingValue': value,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getValue(String key) async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      'settings',
      where: 'settingKey = ?',
      whereArgs: [key],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return result.first['settingValue'] as String?;
  }

  Future<bool> getBool(
    String key, {
    bool defaultValue = false,
  }) async {
    final value = await getValue(key);

    if (value == null) {
      return defaultValue;
    }

    return value == 'true';
  }

  Future<void> setBool(
    String key,
    bool value, {
    DatabaseExecutor? executor,
  }) async {
    await setValue(
      key,
      value.toString(),
      executor: executor,
    );
  }

  Future<void> remove(
    String key, {
    DatabaseExecutor? executor,
  }) async {
    final db = executor ?? await DatabaseHelper.instance.database;

    await db.delete(
      'settings',
      where: 'settingKey = ?',
      whereArgs: [key],
    );
  }
}