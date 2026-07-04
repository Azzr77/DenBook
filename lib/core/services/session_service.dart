import '../../models/app_user.dart';

import '../constants/user_roles.dart';

class SessionService {
  SessionService._();

  static final SessionService instance = SessionService._();

  AppUser? _currentUser;

  AppUser? get currentUser => _currentUser;

  bool get isLoggedIn => _currentUser != null;

  bool get isAdmin => _currentUser?.role == UserRoles.admin;

  bool get isDataEntry => _currentUser?.role == UserRoles.dataEntry;

  void login(AppUser user) {
    _currentUser = user;
  }

  void logout() {
    _currentUser = null;
  }
}