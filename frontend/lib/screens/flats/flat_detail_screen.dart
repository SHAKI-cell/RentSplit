// screens/flats/flat_detail_screen.dart
// Detailed hub for a single flat – summary, members, stats, recent bills.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../config/app_colors.dart';
import '../../config/constants.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/expense_controller.dart';
import '../../controllers/flat_controller.dart';
import '../../models/flat_model.dart';
import '../../utils/extensions.dart';
import '../../widgets/custom_app_bar.dart';

class FlatDetailScreen extends StatefulWidget {
  const FlatDetailScreen({Key? key}) : super(key: key);

  @override
  State<FlatDetailScreen> createState() => _FlatDetailScreenState();
}

class _FlatDetailScreenState extends State<FlatDetailScreen> {
  final _flatCtrl = Get.find<FlatController>();
  final _expCtrl = Get.find<ExpenseController>();
  final _authCtrl = Get.find<AuthController>();
  late final FlatModel flat;

  @override
  void initState() {
    super.initState();
    flat = Get.arguments as FlatModel;
    _loadData();
  }

  Future<void> _loadData() async {
    final currentMonth = DateFormat('yyyy-MM').format(DateTime.now());
    _flatCtrl.loadMembers(flatId: flat.id);
    _expCtrl.loadExpenses(flatId: flat.id);
    _expCtrl.loadSettlements(flatId: flat.id, month: currentMonth);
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
      key: const Key('flat_detail_screen'),
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(title: flat.name),
      body: Obx(() {
        final isLoading =
            _flatCtrl.isLoading.value && _expCtrl.isLoading.value;

        if (isLoading &&
            _flatCtrl.currentMembers.isEmpty &&
            _expCtrl.expenses.isEmpty) {
          return const Center(
              child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation(AppColors.primary)));
        }

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _loadData,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              _buildSummaryCard(),
              _buildMembersSection(),
              _buildStatsSection(),
              _buildRecentBillsSection(),
              const SizedBox(height: 8),
              _buildActionButtons(),
            ],
          ),
        );
      }),
    );
  }

  // ── Gradient Summary Card ─────────────────────────────────────────────────

  Widget _buildSummaryCard() {
    DateTime? created;
    try {
      created = DateTime.parse(flat.createdAt ?? '');
    } catch (_) {}

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Container(
        key: const Key('summary_card'),
        padding: const EdgeInsets.all(20),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.home_rounded, color: Colors.white, size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    flat.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.people_outline,
                          color: Colors.white, size: 14),
                      const SizedBox(width: 4),
                      Obx(() => Text(
                            '${_flatCtrl.currentMembers.isNotEmpty ? _flatCtrl.currentMembers.length : flat.membersCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          )),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Join code pill
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.vpn_key_outlined,
                          color: Colors.white70, size: 14),
                      const SizedBox(width: 6),
                      Text(
                        flat.code,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  key: const Key('copy_code_btn'),
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: flat.code));
                    Get.snackbar('Copied', 'Join code copied to clipboard',
                        snackPosition: SnackPosition.BOTTOM,
                        duration: const Duration(seconds: 2));
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.copy_rounded,
                        color: Colors.white, size: 16),
                  ),
                ),
              ],
            ),
            if (created != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.calendar_today_outlined,
                      color: Colors.white54, size: 12),
                  const SizedBox(width: 6),
                  Text(
                    'Created ${DateFormat('d MMM yyyy').format(created)}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ── Members Section ───────────────────────────────────────────────────────

  Widget _buildMembersSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Members',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 84,
            child: Obx(() {
              final members = _flatCtrl.currentMembers;
              return ListView.builder(
                key: const Key('members_list'),
                scrollDirection: Axis.horizontal,
                itemCount: members.length + 1, // +1 for the add button
                itemBuilder: (ctx, i) {
                  if (i == members.length) {
                    return _buildAddMemberButton();
                  }
                  return _buildMemberAvatar(members[i]);
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberAvatar(FlatMember member) {
    final initial = member.name.isNotEmpty ? member.name[0].toUpperCase() : '?';
    return Padding(
      padding: const EdgeInsets.only(right: 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.primary,
            child: Text(
              initial,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: 56,
            child: Text(
              member.name.split(' ').first,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textMedium,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddMemberButton() {
    return Padding(
      padding: const EdgeInsets.only(right: 14),
      child: GestureDetector(
        key: const Key('add_member_btn'),
        onTap: () => Get.toNamed('/members', arguments: flat),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.primary.withValues(alpha: 0.12),
              child: const Icon(Icons.add, color: AppColors.primary, size: 22),
            ),
            const SizedBox(height: 6),
            const SizedBox(
              width: 56,
              child: Text(
                'View all',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Stats Section ─────────────────────────────────────────────────────────

  Widget _buildStatsSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'This Month',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 12),
          Obx(() {
            final total = _expCtrl.expenses
                .fold<double>(0, (sum, e) => sum + e.amount);
            final memberCount = _flatCtrl.currentMembers.isNotEmpty
                ? _flatCtrl.currentMembers.length
                : flat.membersCount;
            final yourShare = memberCount > 0 ? total / memberCount : 0.0;

            return Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    key: 'stat_total',
                    icon: Icons.receipt_long_outlined,
                    label: 'Total Expenses',
                    value: total.toRupeesCompact(),
                    iconColor: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildStatCard(
                    key: 'stat_share',
                    icon: Icons.person_outline,
                    label: 'Your Share',
                    value: yourShare.toRupeesCompact(),
                    iconColor: AppColors.warning,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildStatCard(
                    key: 'stat_members',
                    icon: Icons.people_outline,
                    label: 'Members',
                    value: '$memberCount',
                    iconColor: AppColors.info,
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String key,
    required IconData icon,
    required String label,
    required String value,
    required Color iconColor,
  }) {
    return Container(
      key: Key(key),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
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
      child: Column(
        children: [
          Icon(icon, size: 22, color: iconColor),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: AppColors.textLight),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ── Recent Bills Section ──────────────────────────────────────────────────

  Widget _buildRecentBillsSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Bills',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              Obx(() {
                if (_expCtrl.expenses.isEmpty) {
                  return const SizedBox.shrink();
                }
                return GestureDetector(
                  key: const Key('view_all_bills_btn'),
                  onTap: () =>
                      Get.toNamed('/expenses', arguments: flat),
                  child: const Text(
                    'View All',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 12),
          Obx(() {
            if (_expCtrl.isLoading.value && _expCtrl.expenses.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: CircularProgressIndicator(
                      valueColor:
                          AlwaysStoppedAnimation(AppColors.primary)),
                ),
              );
            }

            if (_expCtrl.expenses.isEmpty) {
              return Container(
                key: const Key('no_bills_placeholder'),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 32),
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
                child: Column(
                  children: [
                    Icon(Icons.receipt_long_outlined,
                        size: 40,
                        color: AppColors.primary.withValues(alpha: 0.35)),
                    const SizedBox(height: 10),
                    const Text('No expenses yet',
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDark)),
                    const SizedBox(height: 4),
                    const Text('Add a bill to get started',
                        style:
                            TextStyle(fontSize: 12, color: AppColors.textLight)),
                  ],
                ),
              );
            }

            final recentExpenses = _expCtrl.expenses.take(5).toList();
            final memberCount = _flatCtrl.currentMembers.isNotEmpty
                ? _flatCtrl.currentMembers.length
                : flat.membersCount;

            return Column(
              children: recentExpenses.map((expense) {
                return _buildBillCard(expense, memberCount);
              }).toList(),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildBillCard(dynamic expense, int memberCount) {
    final emoji = _categoryEmoji(expense.category);
    final catColor = AppColors.categoryColors[expense.category] ??
        AppColors.categoryColors['other']!;
    final iconColor = AppColors.categoryIconColors[expense.category] ??
        AppColors.categoryIconColors['other']!;

    DateTime? parsedDate;
    try {
      parsedDate = DateTime.parse(expense.createdAt ?? '');
    } catch (_) {}

    final perPerson =
        memberCount > 0 ? expense.amount / memberCount : expense.amount;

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
                    child:
                        Text(emoji, style: const TextStyle(fontSize: 22))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense.category.toString().capitalized,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark),
                    ),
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

  // ── Bottom Action Buttons ─────────────────────────────────────────────────

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: _buildActionButton(
              key: 'action_add_expense',
              icon: Icons.add_circle_outline,
              label: '+ Add Expense',
              onTap: () => Get.toNamed('/add-expense', arguments: flat),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _buildActionButton(
              key: 'action_settlement',
              icon: Icons.bar_chart_rounded,
              label: 'Settlement',
              onTap: () => Get.toNamed('/settlement', arguments: flat),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _buildActionButton(
              key: 'action_members',
              icon: Icons.people_outline,
              label: 'Members',
              onTap: () => Get.toNamed('/members', arguments: flat),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String key,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: Key(key),
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 3)),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
