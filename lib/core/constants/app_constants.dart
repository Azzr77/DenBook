class AppConstants {
  AppConstants._();

  /// Application
  static const String appName = 'DenBook';
  static const String appVersion = '1.0.0';

  /// Business setup
  static const String setupCompleteKey = 'setup_complete';

  /// Default administrator
  static const String defaultAdminCode = 'ADMIN001';

  /// Receipt / Report footer
  static const String poweredBy = 'Powered by Azztek Office Solutions';
  static const String supportPhone = '0100 970 852';

  /// Currency
  static const String defaultCurrency = 'KES';

  /// Transaction types
  static const String debtTransaction = 'DEBT';
  static const String paymentTransaction = 'PAYMENT';

  /// Date formats (for future use)
  static const String dateFormat = 'dd/MM/yyyy';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';

  /// Database
  static const String databaseName = 'denbook.db';
}