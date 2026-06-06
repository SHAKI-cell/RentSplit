// controllers/auth_controller.dart
// GetX controller for authentication state and operations.

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/constants.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class AuthController extends GetxController {
  final _api = ApiService();

  // ── Reactive state ───────────────────────────────────────────────────────
  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  final RxBool isLoggedIn = false.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadUserFromPrefs();
  }

  // ── Private helpers ──────────────────────────────────────────────────────

  Future<void> _loadUserFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.prefToken);
    final userId = prefs.getString(AppConstants.prefUserId);
    final name = prefs.getString(AppConstants.prefUserName);
    final email = prefs.getString(AppConstants.prefUserEmail);

    if (token != null && userId != null) {
      currentUser.value =
          UserModel(id: userId, email: email ?? '', name: name ?? '');
      isLoggedIn.value = true;
    }
  }

  Future<void> _saveUserToPrefs(String token, UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefToken, token);
    await prefs.setString(AppConstants.prefUserId, user.id);
    await prefs.setString(AppConstants.prefUserName, user.name);
    await prefs.setString(AppConstants.prefUserEmail, user.email);
  }

  Future<void> _clearPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // ── Public actions ───────────────────────────────────────────────────────

  Future<void> signup({
    required String email,
    required String password,
    required String name,
  }) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final result =
          await _api.signup(email: email, password: password, name: name);
      if (result['success'] == true) {
        final data = result['data'] as Map<String, dynamic>;
        final token = data['access_token'] as String;
        final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
        await _saveUserToPrefs(token, user);
        currentUser.value = user;
        isLoggedIn.value = true;
        Get.offAllNamed('/home');
      } else {
        errorMessage.value = result['error'] ?? 'Signup failed';
        Get.snackbar('Error', errorMessage.value,
            snackPosition: SnackPosition.BOTTOM);
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final result = await _api.login(email: email, password: password);
      if (result['success'] == true) {
        final data = result['data'] as Map<String, dynamic>;
        final token = data['access_token'] as String;
        final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
        await _saveUserToPrefs(token, user);
        currentUser.value = user;
        isLoggedIn.value = true;
        Get.offAllNamed('/home');
      } else {
        errorMessage.value = result['error'] ?? 'Login failed';
        Get.snackbar('Error', errorMessage.value,
            snackPosition: SnackPosition.BOTTOM);
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _clearPrefs();
    currentUser.value = null;
    isLoggedIn.value = false;
    Get.offAllNamed('/login');
  }
}

