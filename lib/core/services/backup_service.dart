import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../database/database_helper.dart';

class BackupService {
  BackupService._();

  static final BackupService instance = BackupService._();

  /// Backup database
  Future<bool> backupDatabase() async {
    try {
      final dbPath = await DatabaseHelper.instance.databasePath;

      final savePath = await FilePicker.platform.saveFile(
        dialogTitle: 'Save DenBook Backup',
        fileName: 'DenBook_Backup_${_timestamp()}.db',
        type: FileType.custom,
        allowedExtensions: ['db'],
      );

      if (savePath == null) {
        return false;
      }

      final source = File(dbPath);

      if (!await source.exists()) {
        throw Exception('Database file not found.');
      }

      await source.copy(savePath);

      return true;
    } catch (_) {
      rethrow;
    }
  }

  /// Restore database
  Future<bool> restoreDatabase() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        dialogTitle: 'Select DenBook Backup',
        type: FileType.custom,
        allowedExtensions: ['db'],
      );

      if (result == null) {
        return false;
      }

      final backupPath = result.files.single.path;

      if (backupPath == null) {
        return false;
      }

      final backupFile = File(backupPath);

      if (!await backupFile.exists()) {
        throw Exception('Backup file not found.');
      }

      // Validate SQLite file
      final tempDb = await databaseFactory.openDatabase(backupPath);

      try {
        final tables = await tempDb.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='table'",
        );

        final names = tables
            .map((e) => e['name'].toString())
            .toSet();

        const requiredTables = {
          'business',
          'users',
          'customers',
          'debts',
          'payments',
          'settings',
        };

        final valid = requiredTables.every(names.contains);

        if (!valid) {
          throw Exception(
            'The selected file is not a valid DenBook backup.',
          );
        }
      } finally {
        await tempDb.close();
      }

      await DatabaseHelper.instance.closeDatabase();

      final dbPath = await DatabaseHelper.instance.databasePath;

      final currentDb = File(dbPath);

      if (await currentDb.exists()) {
        await currentDb.delete();
      }

      await backupFile.copy(dbPath);

      // Re-open database
      await DatabaseHelper.instance.database;

      return true;
    } catch (_) {
      rethrow;
    }
  }

  String _timestamp() {
    final now = DateTime.now();

    return '${now.year}'
        '-${now.month.toString().padLeft(2, '0')}'
        '-${now.day.toString().padLeft(2, '0')}'
        '_${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}';
  }
}