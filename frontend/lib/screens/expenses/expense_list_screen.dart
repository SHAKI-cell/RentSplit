// screens/expenses/expense_list_screen.dart
// Scrollable list of all expenses for a flat with settlement nav.

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../config/app_colors.dart';
import '../../config/constants.dart';
import '../../controllers/expense_controller.dart';
import '../../models/expense_model.dart';
import '../../models/flat_model.dart';
import '../../utils/extensions.dart';
import '../../widgets/custom_app_bar.dart';

class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({Key? key}) : super(key: key);

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  final _expCtrl = Get.find<ExpenseController>();
  late final FlatModel flat;

  @override
  void initState() {
    super.initState();
    flat = Get.arguments as FlatModel;
    _expCtrl.loadExpenses(flatId: flat.id);
  }

  String _categoryEmoji(String category) {
    final cat = AppConstants.categories.firstWhere(
        (c) => c['value'] == category,
        orElse: () => {'emoji': '📋'});
    return cat['emoji'] ?? '📋';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: flat.name,
        actions: [
          IconButton(
            key: const Key('settlement_nav_btn'),
            icon: const Icon(Icons.bar_chart_rounded, color: Colors.white),
            tooltip: 'Monthly Settlement',
            onPressed: () => Get.toNamed('/settlement', arguments: flat),
          ),
        ],
      ),
      body: Obx(() {
        if (_expCtrl.isLoading.value) {
          return const Center(
              child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation(AppColors.primary)));
        }

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => _expCtrl.loadExpenses(flatId: flat.id),
          child: CustomScrollView(
            slivers: [
              // Summary card
              SliverToBoxAdapter(child: _buildSummaryCard()),
              const SliverToBoxAdapter(child: SizedBox(height: 8)),

              if (_expCtrl.expenses.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.receipt_long_outlined,
                            size: 64,
                            color: AppColors.primary.withValues(alpha: 0.35)),
                        const SizedBox(height: 14),
                        const Text('No expenses yet',
                            style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark)),
                        const SizedBox(height: 6),
                        const Text('Tap + to add a shared bill',
                            style: TextStyle(color: AppColors.textLight)),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) => _ExpenseCard(
                        expense: _expCtrl.expenses[i],
                        emoji: _categoryEmoji(
                            _expCtrl.expenses[i].category),
                        membersCount: flat.membersCount,
                      ),
                      childCount: _expCtrl.expenses.length,
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_expense_fab'),
        onPressed: () => Get.toNamed('/add-expense', arguments: flat),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Bill',
            style: TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildSummaryCard() {
    final total = _expCtrl.expenses.fold<double>(0, (s, e) => s + e.amount);
    final myShare = flat.membersCount > 0 ? total / flat.membersCount : 0.0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 16,
                offset: const Offset(0, 6)),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total Bills',
                      style: TextStyle(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(total.toRupees(),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            Container(
                width: 1, height: 40, color: Colors.white24),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Your Share',
                      style: TextStyle(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(myShare.toRupees(),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpenseCard extends StatelessWidget {
  final ExpenseModel expense;
  final String emoji;
  final int membersCount;

  const _ExpenseCard({
    required this.expense,
    required this.emoji,
    required this.membersCount,
  });

  @override
  Widget build(BuildContext context) {
    final catColor = AppColors.categoryColors[expense.category] ??
        AppColors.categoryColors['other']!;
    final iconColor = AppColors.categoryIconColors[expense.category] ??
        AppColors.categoryIconColors['other']!;

    DateTime? parsedDate;
    try {
      parsedDate = DateTime.parse(expense.createdAt ?? '');
    } catch (_) {}

    final perPerson =
        membersCount > 0 ? expense.amount / membersCount : expense.amount;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: AppColors.shadow,
                blurRadius: 8,
                offset: const Offset(0, 3)),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                    color: catColor,
                    borderRadius: BorderRadius.circular(12)),
                child: Center(
                    child: Text(emoji,
                        style: const TextStyle(fontSize: 22))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense.category.capitalized,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark),
                    ),
                    if (expense.description?.isNotEmpty == true) ...[
                      const SizedBox(height: 2),
                      Text(expense.description!,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textLight),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ],
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.person_outline,
                            size: 11, color: iconColor),
                        const SizedBox(width: 3),
                        Text(expense.createdBy ?? 'Unknown',
                            style: TextStyle(
                                fontSize: 11, color: iconColor)),
                        const SizedBox(width: 8),
                        if (parsedDate != null)
                          Text(
                            DateFormat('d MMM').format(parsedDate),
                            style: const TextStyle(
                                fontSize: 11, color: AppColors.textHint),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    expense.amount.toRupeesCompact(),
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${perPerson.toRupeesCompact()}/person',
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textLight),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

