// screens/flats/create_flat_screen.dart
// Create a new flat and display the generated joining code.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../controllers/flat_controller.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_app_bar.dart';

class CreateFlatScreen extends StatefulWidget {
  const CreateFlatScreen({Key? key}) : super(key: key);

  @override
  State<CreateFlatScreen> createState() => _CreateFlatScreenState();
}

class _CreateFlatScreenState extends State<CreateFlatScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _flat = Get.find<FlatController>();
  String? _createdCode;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final success = await _flat.createFlat(name: _nameCtrl.text.trim());
    if (success) {
      // The newest flat is the one just created
      final created = _flat.flats.first;
      setState(() {
        _createdCode = created.code;
      });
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
      appBar: const CustomAppBar(title: 'Create a Flat'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: _createdCode != null
            ? _buildSuccessView()
            : _buildFormView(),
      ),
    );
  }

  Widget _buildFormView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Row(
            children: [
              Text('🏠', style: TextStyle(fontSize: 36)),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Create your flat',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700)),
                    SizedBox(height: 4),
                    Text('A unique joining code will be generated',
                        style:
                            TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Form(
          key: _formKey,
          child: TextFormField(
            key: const Key('flat_name_field'),
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.words,
            validator: AppValidators.validateFlatName,
            decoration: InputDecoration(
              labelText: 'Flat Name (e.g. "4BHK Sector 62")',
              prefixIcon: const Icon(Icons.home_outlined,
                  color: AppColors.primary, size: 20),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.divider)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.divider)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.primary, width: 2)),
              labelStyle: const TextStyle(color: AppColors.textLight),
            ),
          ),
        ),
        const SizedBox(height: 28),
        Obx(() => _flat.isLoading.value
            ? const Center(
                child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation(AppColors.primary)))
            : SizedBox(
                height: 52,
                child: ElevatedButton(
                  key: const Key('create_flat_btn'),
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 4,
                    shadowColor: AppColors.primary.withValues(alpha: 0.4),
                  ),
                  child: const Text('Create Flat',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              )),
      ],
    );
  }

  Widget _buildSuccessView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        const Center(
            child: Text('🎉', style: TextStyle(fontSize: 64))),
        const SizedBox(height: 16),
        const Center(
          child: Text(
            'Flat Created!',
            style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark),
          ),
        ),
        const SizedBox(height: 8),
        const Center(
          child: Text(
            'Share this code with your flatmates',
            style: TextStyle(color: AppColors.textLight, fontSize: 13),
          ),
        ),
        const SizedBox(height: 32),

        // Code display
        Container(
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 2),
            boxShadow: [
              BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 6)),
            ],
          ),
          child: Column(
            children: [
              const Text('Joining Code',
                  style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textLight,
                      fontWeight: FontWeight.w500)),
              const SizedBox(height: 10),
              Text(
                _createdCode!,
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                  letterSpacing: 8,
                ),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                key: const Key('copy_code_btn'),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: _createdCode!));
                  Get.snackbar('Copied!', 'Code copied to clipboard',
                      snackPosition: SnackPosition.BOTTOM);
                },
                icon: const Icon(Icons.copy, size: 16),
                label: const Text('Copy Code'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        SizedBox(
          height: 52,
          child: ElevatedButton(
            key: const Key('go_to_expenses_btn'),
            onPressed: () => Get.back(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            child: const Text('Go to Home',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    );
  }
}

