import '../database/database_helper.dart';
import '../../models/app_user.dart';
import '../../models/business.dart';
import '../../repositories/business_repository.dart';
import '../../repositories/settings_repository.dart';
import '../../repositories/user_repository.dart';
import '../constants/user_roles.dart';
import 'password_service.dart';
import '../constants/app_constants.dart';

class SetupService {
  SetupService._();

  static final SetupService instance = SetupService._();

  Future<void> completeSetup({
    required Business business,
    required String adminName,
    required String username,
    required String password,
  }) async {
    final db = await DatabaseHelper.instance.database;

    await db.transaction((txn) async {
      // Save Business
      await BusinessRepository.instance.saveBusiness(
        business,
        executor: txn,
      );

      final now = DateTime.now();

      // Create Administrator
      final admin = AppUser(
        userCode: AppConstants.defaultAdminCode,
        fullName: adminName,
        username: username,
        passwordHash: PasswordService.hash(password),
        role: UserRoles.admin,
        isActive: true,
        lastLogin: null,
        createdAt: now,
        updatedAt: now,
      );

      await UserRepository.instance.createUser(
        admin,
        executor: txn,
      );

      // Save application setting
      await SettingsRepository.instance.setBool(
        AppConstants.setupCompleteKey,
        true,
        executor: txn,
      );
    });
  }
}