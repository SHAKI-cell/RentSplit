// screens/reports/settlement_screen.dart
// Monthly settlement table: who paid, who owes, and net balance.

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../config/app_colors.dart';
import '../../controllers/expense_controller.dart';
import '../../models/flat_model.dart';
import '../../models/settlement_model.dart';
import '../../utils/extensions.dart';
import '../../widgets/custom_app_bar.dart';

class SettlementScreen extends StatefulWidget {
  const SettlementScreen({Key? key}) : super(key: key);

  @override
  State<SettlementScreen> createState() => _SettlementScreenState();
}

class _SettlementScreenState extends State<SettlementScreen> {
  final _expCtrl = Get.find<ExpenseController>();
  late final FlatModel flat;
  late String _selectedMonth;

  // Available months: current + 5 previous
  late final List<String> _months;

  @override
  void initState() {
    super.initState();
    flat = Get.arguments as FlatModel;

    final now = DateTime.now();
    _months = List.generate(6, (i) {
      final d = DateTime(now.year, now.month - i, 1);
      return DateFormat('yyyy-MM').format(d);
    });
    _selectedMonth = _months.first;
    _load();
  }

  void _load() {
    _expCtrl.loadSettlements(flatId: flat.id, month: _selectedMonth);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(title: 'Settlement – ${flat.name}'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Month selector
          _buildMonthSelector(),
          Expanded(
            child: Obx(() {
              if (_expCtrl.isLoading.value) {
                return const Center(
                    child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation(AppColors.primary)));
              }

              if (_expCtrl.settlements.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.account_balance_wallet_outlined,
                          size: 64,
                          color: AppColors.primary.withValues(alpha: 0.35)),
                      const SizedBox(height: 14),
                      Text('No expenses in ${_selectedMonth.toMonthLabel()}',
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDark)),
                      const SizedBox(height: 6),
                      const Text('Add bills for this month to see settlements',
                          style: TextStyle(color: AppColors.textLight),
                          textAlign: TextAlign.center),
                    ],
                  ),
                );
              }

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildOverviewCard(),
                  const SizedBox(height: 16),
                  const Text('Per-Person Breakdown',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMedium)),
                  const SizedBox(height: 10),
                  ..._expCtrl.settlements
                      .map((s) => _SettlementCard(settlement: s))
                      .toList(),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthSelector() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const Icon(Icons.calendar_month_outlined,
              color: AppColors.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                key: const Key('month_selector'),
                value: _selectedMonth,
                isExpanded: true,
                style: const TextStyle(
                    color: AppColors.textDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w600),
                items: _months
                    .map((m) => DropdownMenuItem(
                          value: m,
                          child: Text(m.toMonthLabel()),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    setState(() => _selectedMonth = v);
                    _load();
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCard() {
    final settlements = _expCtrl.settlements;
    final totalBills = settlements.fold<double>(0, (s, e) => s + e.totalPaid);
    final creditors = settlements.where((s) => s.isCreditor).toList();
    final debtors = settlements.where((s) => s.isDebtor).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 14,
              offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_selectedMonth.toMonthLabel(),
              style: const TextStyle(
                  color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 4),
          Text('Total: ${totalBills.toRupees()}',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _overviewPill(
                  '${creditors.length} owed money',
                  Icons.arrow_upward,
                  AppColors.success,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _overviewPill(
                  '${debtors.length} owe money',
                  Icons.arrow_downward,
                  AppColors.error,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _overviewPill(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 6),
          Flexible(
              child: Text(label,
                  style: const TextStyle(color: Colors.white, fontSize: 12))),
        ],
      ),
    );
  }
}

class _SettlementCard extends StatelessWidget {
  final SettlementModel settlement;
  const _SettlementCard({required this.settlement});

  @override
  Widget build(BuildContext context) {
    final isCreditor = settlement.isCreditor;
    final isDebtor = settlement.isDebtor;
    final balanceColor =
        isCreditor ? AppColors.success : (isDebtor ? AppColors.error : AppColors.textLight);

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
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                    radius: 20,
                    child: Text(
                      settlement.name.isNotEmpty
                          ? settlement.name[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      settlement.name,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: balanceColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isCreditor
                          ? '+${settlement.balance.toRupeesCompact()}'
                          : isDebtor
                              ? settlement.balance.toRupeesCompact()
                              : 'Settled',
                      style: TextStyle(
                          color: balanceColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(color: AppColors.divider, height: 1),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                      child: _statItem('Paid',
                          settlement.totalPaid.toRupeesCompact(), AppColors.success)),
                  Expanded(
                      child: _statItem('Owes',
                          settlement.totalOwes.toRupeesCompact(), AppColors.error)),
                  Expanded(
                      child: _statItem(
                          'Net',
                          isCreditor
                              ? '+${settlement.balance.toRupeesCompact()}'
                              : settlement.balance.toRupeesCompact(),
                          balanceColor)),
                ],
              ),
              if (isCreditor || isDebtor) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: balanceColor.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                          isCreditor
                              ? Icons.arrow_circle_up_outlined
                              : Icons.arrow_circle_down_outlined,
                          color: balanceColor,
                          size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isCreditor
                              ? 'Others owe ${settlement.name} ${settlement.balance.abs().toRupeesCompact()}'
                              : '${settlement.name} owes ${settlement.balance.abs().toRupeesCompact()} to others',
                          style: TextStyle(
                              color: balanceColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _statItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
        const SizedBox(height: 4),
        Text(value,
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.w700, color: color)),
      ],
    );
  }
}

