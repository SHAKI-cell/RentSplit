// screens/expenses/add_expense_screen.dart
// Category dropdown, amount input, description, optional photo picker.

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../config/app_colors.dart';
import '../../config/constants.dart';
import '../../controllers/expense_controller.dart';
import '../../models/flat_model.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_app_bar.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({Key? key}) : super(key: key);

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _expCtrl = Get.find<ExpenseController>();
  final _imagePicker = ImagePicker();

  late final FlatModel flat;
  String _selectedCategory = 'other';

  @override
  void initState() {
    super.initState();
    flat = Get.arguments as FlatModel;
    _expCtrl.clearBillUrl();
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            const Text('Attach Bill Photo',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark)),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined,
                  color: AppColors.primary),
              title: const Text('Camera'),
              onTap: () async {
                Navigator.pop(context);
                final img = await _imagePicker.pickImage(
                    source: ImageSource.camera, imageQuality: 80);
                if (img != null) {
                  await _expCtrl.uploadBill(filePath: img.path);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined,
                  color: AppColors.primary),
              title: const Text('Gallery'),
              onTap: () async {
                Navigator.pop(context);
                final img = await _imagePicker.pickImage(
                    source: ImageSource.gallery, imageQuality: 80);
                if (img != null) {
                  await _expCtrl.uploadBill(filePath: img.path);
                }
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      final success = await _expCtrl.addExpense(
        flatId: flat.id,
        category: _selectedCategory,
        amount: double.parse(_amountCtrl.text.trim()),
        description: _descCtrl.text.trim(),
      );
      if (success) Get.back();
    } catch (e) {
      Get.snackbar('Error', 'Something went wrong: $e',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(title: 'Add Bill'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Category selector
              const Text('Category',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMedium)),
              const SizedBox(height: 10),
              _buildCategoryGrid(),
              const SizedBox(height: 20),

              // Amount
              const Text('Amount (₹)',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMedium)),
              const SizedBox(height: 8),
              TextFormField(
                key: const Key('expense_amount_field'),
                controller: _amountCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: AppValidators.validateAmount,
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark),
                decoration: InputDecoration(
                  hintText: '0.00',
                  prefixText: '₹  ',
                  prefixStyle: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textLight),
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
                      borderSide: const BorderSide(
                          color: AppColors.primary, width: 2)),
                ),
              ),
              const SizedBox(height: 20),

              // Split info chip
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.people_outline,
                        color: AppColors.primary, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Will be split equally among ${flat.membersCount} members',
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Description
              const Text('Description (optional)',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMedium)),
              const SizedBox(height: 8),
              TextFormField(
                key: const Key('expense_description_field'),
                controller: _descCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'e.g. July electricity bill',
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
                      borderSide: const BorderSide(
                          color: AppColors.primary, width: 2)),
                  hintStyle:
                      const TextStyle(color: AppColors.textHint, fontSize: 14),
                ),
              ),
              const SizedBox(height: 20),

              // Bill photo
              const Text('Bill Photo (optional)',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMedium)),
              const SizedBox(height: 8),
              Obx(() => InkWell(
                    key: const Key('pick_image_btn'),
                    onTap: _pickImage,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: _expCtrl.uploadedBillUrl.value.isNotEmpty
                                ? AppColors.success
                                : AppColors.divider),
                      ),
                      child: _expCtrl.isUploading.value
                          ? const Center(
                              child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation(
                                      AppColors.primary)))
                          : _expCtrl.uploadedBillUrl.value.isNotEmpty
                              ? const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.check_circle,
                                        color: AppColors.success),
                                    SizedBox(width: 8),
                                    Text('Bill uploaded',
                                        style: TextStyle(
                                            color: AppColors.success,
                                            fontWeight: FontWeight.w600)),
                                  ],
                                )
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_a_photo_outlined,
                                        color: AppColors.textLight),
                                    SizedBox(width: 8),
                                    Text('Attach Bill Photo',
                                        style: TextStyle(
                                            color: AppColors.textLight,
                                            fontWeight: FontWeight.w500)),
                                  ],
                                ),
                    ),
                  )),
              const SizedBox(height: 32),

              // Submit
              Obx(() => _expCtrl.isLoading.value
                  ? const Center(
                      child: CircularProgressIndicator(
                          valueColor:
                              AlwaysStoppedAnimation(AppColors.primary)))
                  : SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        key: const Key('add_expense_submit_btn'),
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          elevation: 4,
                          shadowColor: AppColors.primary.withValues(alpha: 0.4),
                        ),
                        child: const Text('Add & Split Bill',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600)),
                      ),
                    )),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryGrid() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: AppConstants.categories.map((cat) {
        final isSelected = _selectedCategory == cat['value'];
        final catColor = AppColors.categoryColors[cat['value']] ??
            const Color(0xFFF3F4F6);
        final iconColor = AppColors.categoryIconColors[cat['value']] ??
            AppColors.textLight;
        return GestureDetector(
          key: Key('category_${cat['value']}'),
          onTap: () => setState(() => _selectedCategory = cat['value']!),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : catColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected
                    ? AppColors.primary
                    : Colors.transparent,
                width: 2,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3))
                    ]
                  : [],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(cat['emoji']!, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 6),
                Text(
                  cat['label']!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : iconColor,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

