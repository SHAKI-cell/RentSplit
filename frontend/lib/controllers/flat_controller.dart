// controllers/flat_controller.dart
// GetX controller for flat (group) management.

import 'package:get/get.dart';

import '../models/flat_model.dart';
import '../services/api_service.dart';

class FlatController extends GetxController {
  final _api = ApiService();

  // ── Reactive state ───────────────────────────────────────────────────────
  final RxList<FlatModel> flats = <FlatModel>[].obs;
  final Rx<FlatModel?> selectedFlat = Rx<FlatModel?>(null);
  final RxList<FlatMember> currentMembers = <FlatMember>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  // ── Actions ──────────────────────────────────────────────────────────────

  Future<void> loadFlats() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final result = await _api.listFlats();
      if (result['success'] == true) {
        final data = result['data'] as Map<String, dynamic>;
        final flatList = (data['flats'] as List)
            .map((f) => FlatModel.fromJson(f as Map<String, dynamic>))
            .toList();
        flats.value = flatList;
      } else {
        errorMessage.value = result['error'] ?? 'Failed to load flats';
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> createFlat({required String name}) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final result = await _api.createFlat(name: name);
      if (result['success'] == true) {
        await loadFlats();
        return true;
      } else {
        errorMessage.value = result['error'] ?? 'Failed to create flat';
        return false;
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> joinFlat({required String code}) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final result = await _api.joinFlat(code: code);
      if (result['success'] == true) {
        await loadFlats();
        return true;
      } else {
        errorMessage.value = result['error'] ?? 'Failed to join flat';
        return false;
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMembers({required String flatId}) async {
    isLoading.value = true;
    try {
      final result = await _api.flatMembers(flatId: flatId);
      if (result['success'] == true) {
        final data = result['data'] as Map<String, dynamic>;
        currentMembers.value = (data['members'] as List)
            .map((m) => FlatMember.fromJson(m as Map<String, dynamic>))
            .toList();
      }
    } finally {
      isLoading.value = false;
    }
  }

  void selectFlat(FlatModel flat) {
    selectedFlat.value = flat;
  }
}

