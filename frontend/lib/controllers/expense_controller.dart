// controllers/expense_controller.dart
// GetX controller for expense and settlement management.

import 'package:get/get.dart';

import '../models/expense_model.dart';
import '../models/settlement_model.dart';
import '../services/api_service.dart';

class ExpenseController extends GetxController {
  final _api = ApiService();

  // ── Reactive state ───────────────────────────────────────────────────────
  final RxList<ExpenseModel> expenses = <ExpenseModel>[].obs;
  final RxList<SettlementModel> settlements = <SettlementModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isUploading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString uploadedBillUrl = ''.obs;

  // ── Actions ──────────────────────────────────────────────────────────────

  Future<void> loadExpenses({required String flatId}) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final result = await _api.listExpenses(flatId: flatId);
      if (result['success'] == true) {
        final data = result['data'] as Map<String, dynamic>;
        expenses.value = (data['expenses'] as List)
            .map((e) => ExpenseModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        errorMessage.value = result['error'] ?? 'Failed to load expenses';
      }
    } catch (e) {
      errorMessage.value = 'Failed to load expenses: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> addExpense({
    required String flatId,
    required String category,
    required double amount,
    String description = '',
    String splitType = 'equal',
  }) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final result = await _api.addExpense(
        flatId: flatId,
        category: category,
        amount: amount,
        description: description,
        billPhotoUrl: uploadedBillUrl.value,
        splitType: splitType,
      );
      if (result['success'] == true) {
        uploadedBillUrl.value = '';
        Get.snackbar('Success', 'Expense added and split equally!',
            snackPosition: SnackPosition.BOTTOM);
        // Reload expenses in background — don't block navigation
        loadExpenses(flatId: flatId);
        return true;
      } else {
        errorMessage.value = result['error'] ?? 'Failed to add expense';
        Get.snackbar('Error', errorMessage.value,
            snackPosition: SnackPosition.BOTTOM);
        return false;
      }
    } catch (e) {
      errorMessage.value = 'Something went wrong: $e';
      Get.snackbar('Error', errorMessage.value,
          snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadSettlements({
    required String flatId,
    required String month,
  }) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final result =
          await _api.monthlySettlements(flatId: flatId, month: month);
      if (result['success'] == true) {
        final data = result['data'] as Map<String, dynamic>;
        final rawSettlements =
            data['settlements'] as Map<String, dynamic>;
        settlements.value = rawSettlements.entries
            .map((e) => SettlementModel.fromJson(
                e.key, e.value as Map<String, dynamic>))
            .toList();
      } else {
        errorMessage.value = result['error'] ?? 'Failed to load settlements';
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> uploadBill({required String filePath}) async {
    isUploading.value = true;
    try {
      final result = await _api.uploadBill(filePath: filePath);
      if (result['success'] == true) {
        final data = result['data'] as Map<String, dynamic>;
        uploadedBillUrl.value = data['bill_photo_url'] as String? ?? '';
        Get.snackbar('Uploaded', 'Bill photo uploaded successfully',
            snackPosition: SnackPosition.BOTTOM);
      } else {
        Get.snackbar('Upload failed', result['error'] ?? 'Unknown error',
            snackPosition: SnackPosition.BOTTOM);
      }
    } finally {
      isUploading.value = false;
    }
  }

  void clearBillUrl() => uploadedBillUrl.value = '';
}

