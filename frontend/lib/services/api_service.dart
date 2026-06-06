// services/api_service.dart
// Singleton Dio HTTP client with JWT interceptor and comprehensive error handling.

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/constants.dart';

class ApiService {
  late final Dio _dio;

  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  ApiService._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.apiBaseUrl,
        connectTimeout: AppConstants.apiTimeout,
        receiveTimeout: AppConstants.apiTimeout,
        headers: {'Content-Type': 'application/json'},
      ),
    );

    // ── JWT interceptor ──────────────────────────────────────────────────
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString(AppConstants.prefToken);
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (DioException e, handler) {
          // Surface 401s without retry (let controllers handle logout)
          handler.next(e);
        },
      ),
    );
  }

  // ── Helpers ─────────────────────────────────────────────────────────────

  String _handleError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      if (data is Map && data.containsKey('error')) {
        return data['error'] as String;
      }
      return 'Server error (${e.response!.statusCode})';
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'Request timed out. Please check your connection.';
    }
    if (e.error is SocketException) {
      return 'No internet connection.';
    }
    return e.message ?? 'Unknown error occurred.';
  }

  Map<String, dynamic> _ok(dynamic data) => {'success': true, 'data': data};
  Map<String, dynamic> _err(String message) =>
      {'success': false, 'error': message};

  // ── Auth ─────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> signup({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final res = await _dio.post(
        AppConstants.endpointSignup,
        data: {'email': email, 'password': password, 'name': name},
      );
      return _ok(res.data);
    } on DioException catch (e) {
      return _err(_handleError(e));
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _dio.post(
        AppConstants.endpointLogin,
        data: {'email': email, 'password': password},
      );
      return _ok(res.data);
    } on DioException catch (e) {
      return _err(_handleError(e));
    }
  }

  Future<Map<String, dynamic>> getProfile() async {
    try {
      final res = await _dio.get(AppConstants.endpointProfile);
      return _ok(res.data);
    } on DioException catch (e) {
      return _err(_handleError(e));
    }
  }

  // ── Flats ────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> createFlat({required String name}) async {
    try {
      final res = await _dio.post(
        AppConstants.endpointCreateFlat,
        data: {'name': name},
      );
      return _ok(res.data);
    } on DioException catch (e) {
      return _err(_handleError(e));
    }
  }

  Future<Map<String, dynamic>> joinFlat({required String code}) async {
    try {
      final res = await _dio.post(
        AppConstants.endpointJoinFlat,
        data: {'code': code},
      );
      return _ok(res.data);
    } on DioException catch (e) {
      return _err(_handleError(e));
    }
  }

  Future<Map<String, dynamic>> listFlats() async {
    try {
      final res = await _dio.get(AppConstants.endpointListFlats);
      return _ok(res.data);
    } on DioException catch (e) {
      return _err(_handleError(e));
    }
  }

  Future<Map<String, dynamic>> flatMembers({required String flatId}) async {
    try {
      final res =
          await _dio.get(AppConstants.endpointFlatMembers(flatId));
      return _ok(res.data);
    } on DioException catch (e) {
      return _err(_handleError(e));
    }
  }

  // ── Expenses ─────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> addExpense({
    required String flatId,
    required String category,
    required double amount,
    String description = '',
    String billPhotoUrl = '',
    String splitType = 'equal',
  }) async {
    try {
      final res = await _dio.post(
        AppConstants.endpointAddExpense,
        data: {
          'flat_id': flatId,
          'category': category,
          'amount': amount,
          'description': description,
          'bill_photo_url': billPhotoUrl,
          'split_type': splitType,
        },
      );
      return _ok(res.data);
    } on DioException catch (e) {
      return _err(_handleError(e));
    }
  }

  Future<Map<String, dynamic>> listExpenses({required String flatId}) async {
    try {
      final res =
          await _dio.get(AppConstants.endpointListExpenses(flatId));
      return _ok(res.data);
    } on DioException catch (e) {
      return _err(_handleError(e));
    }
  }

  Future<Map<String, dynamic>> monthlySettlements({
    required String flatId,
    required String month,
  }) async {
    try {
      final res = await _dio
          .get(AppConstants.endpointMonthly(flatId, month));
      return _ok(res.data);
    } on DioException catch (e) {
      return _err(_handleError(e));
    }
  }

  // ── Bill Upload ──────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> uploadBill({required String filePath}) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath),
      });
      final res = await _dio.post(
        AppConstants.endpointUploadBill,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      return _ok(res.data);
    } on DioException catch (e) {
      return _err(_handleError(e));
    }
  }
}

