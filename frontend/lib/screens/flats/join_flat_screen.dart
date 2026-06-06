// screens/flats/join_flat_screen.dart
// Enter a joining code to join an existing flat.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../controllers/flat_controller.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_app_bar.dart';

class JoinFlatScreen extends StatefulWidget {
  const JoinFlatScreen({Key? key}) : super(key: key);

  @override
  State<JoinFlatScreen> createState() => _JoinFlatScreenState();
}

class _JoinFlatScreenState extends State<JoinFlatScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeCtrl = TextEditingController();
  final _flat = Get.find<FlatController>();

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final success =
        await _flat.joinFlat(code: _codeCtrl.text.trim().toUpperCase());
    if (success) {
      Get.snackbar('Joined! 🎉', 'You are now part of the flat',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.success,
          colorText: Colors.white);
      Get.back();
    } else {
      Get.snackbar('Error', _flat.errorMessage.value,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.error,
          colorText: Colors.white);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(title: 'Join a Flat'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            Center(
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Center(
                  child: Text('🔑', style: TextStyle(fontSize: 44)),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Center(
              child: Text(
                'Enter Joining Code',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Center(
              child: Text(
                'Ask your flatmate for the 6-character code',
                style: TextStyle(color: AppColors.textLight, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 36),
            Form(
              key: _formKey,
              child: TextFormField(
                key: const Key('join_code_field'),
                controller: _codeCtrl,
                textCapitalization: TextCapitalization.characters,
                textAlign: TextAlign.center,
                maxLength: 8,
                validator: AppValidators.validateJoinCode,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 6,
                  color: AppColors.primary,
                ),
                decoration: InputDecoration(
                  hintText: 'ABC123',
                  hintStyle: TextStyle(
                    color: AppColors.textHint,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 6,
                  ),
                  counterText: '',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppColors.divider)),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppColors.divider)),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                          color: AppColors.primary, width: 2)),
                ),
              ),
            ),
            const SizedBox(height: 28),
            Obx(() => _flat.isLoading.value
                ? const Center(
                    child: CircularProgressIndicator(
                        valueColor:
                            AlwaysStoppedAnimation(AppColors.primary)))
                : SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      key: const Key('join_flat_btn'),
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        elevation: 4,
                        shadowColor: AppColors.primary.withValues(alpha: 0.4),
                      ),
                      child: const Text('Join Flat',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}

