// config/constants.dart
// All API URLs, endpoint paths, error messages, and category constants.

class AppConstants {
  // ── API ──────────────────────────────────────────────────────────────────
  /// Switch to production URL before release:
  /// static const String apiBaseUrl = 'https://rentsplit-api.onrender.com/api';

  // ✅ Physical Android/iOS device on same Wi-Fi as PC:
  static const String apiBaseUrl = 'http://192.168.1.8:5000/api';

  // Android Emulator (uncomment if using emulator instead of real device):
  // static const String apiBaseUrl = 'http://10.0.2.2:5000/api';

  // Windows / Web / Desktop only:
  // static const String apiBaseUrl = 'http://localhost:5000/api';

  static const Duration apiTimeout = Duration(seconds: 15);

  // ── Auth ─────────────────────────────────────────────────────────────────
  static const String endpointSignup = '/auth/signup';
  static const String endpointLogin = '/auth/login';
  static const String endpointProfile = '/auth/profile';

  // ── Flats ────────────────────────────────────────────────────────────────
  static const String endpointCreateFlat = '/flats/create';
  static const String endpointJoinFlat = '/flats/join';
  static const String endpointListFlats = '/flats/list';
  static String endpointFlatMembers(String flatId) => '/flats/$flatId/members';

  // ── Expenses ─────────────────────────────────────────────────────────────
  static const String endpointAddExpense = '/expenses/add';
  static String endpointListExpenses(String flatId) =>
      '/expenses/list/$flatId';
  static String endpointMonthly(String flatId, String month) =>
      '/expenses/monthly/$flatId/$month';

  // ── Bills ────────────────────────────────────────────────────────────────
  static const String endpointUploadBill = '/bills/upload';

  // ── Shared Prefs keys ────────────────────────────────────────────────────
  static const String prefToken = 'jwt_token';
  static const String prefUserId = 'user_id';
  static const String prefUserName = 'user_name';
  static const String prefUserEmail = 'user_email';

  // ── Expense categories ───────────────────────────────────────────────────
  static const List<Map<String, String>> categories = [
    {'value': 'electricity', 'label': 'Electricity', 'emoji': '⚡'},
    {'value': 'internet', 'label': 'Internet', 'emoji': '🌐'},
    {'value': 'groceries', 'label': 'Groceries', 'emoji': '🛒'},
    {'value': 'gas', 'label': 'Gas', 'emoji': '🔥'},
    {'value': 'maintenance', 'label': 'Maintenance', 'emoji': '🔧'},
    {'value': 'water', 'label': 'Water', 'emoji': '💧'},
    {'value': 'other', 'label': 'Other', 'emoji': '📋'},
  ];

  // ── Misc ─────────────────────────────────────────────────────────────────
  static const String appName = 'RentSplit Proof';
  static const int splashDurationMs = 2500;
}

