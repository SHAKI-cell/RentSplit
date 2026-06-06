// screens/flats/members_screen.dart
// Shows all members of a flat with their balances and invite functionality.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../config/app_colors.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/expense_controller.dart';
import '../../controllers/flat_controller.dart';
import '../../models/flat_model.dart';
import '../../utils/extensions.dart';
import '../../widgets/custom_app_bar.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({Key? key}) : super(key: key);

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  final _flatCtrl = Get.find<FlatController>();
  final _expCtrl = Get.find<ExpenseController>();
  final _authCtrl = Get.find<AuthController>();
  late final FlatModel flat;

  @override
  void initState() {
    super.initState();
    flat = Get.arguments as FlatModel;
    _load();
  }

  void _load() {
    final currentMonth = DateFormat('yyyy-MM').format(DateTime.now());
    _flatCtrl.loadMembers(flatId: flat.id);
    _expCtrl.loadSettlements(flatId: flat.id, month: currentMonth);
  }

  void _copyCode() {
    Clipboard.setData(ClipboardData(text: flat.code));
    Get.snackbar('Copied', 'Code copied!',
        snackPosition: SnackPosition.BOTTOM);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(title: 'Members – ${flat.name}'),
      body: Obx(() {
        if (_flatCtrl.isLoading.value) {
          return const Center(
              child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation(AppColors.primary)));
        }

        final members = _flatCtrl.currentMembers;

        if (members.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.group_outlined,
                    size: 64,
                    color: AppColors.primary.withValues(alpha: 0.35)),
                const SizedBox(height: 14),
                const Text('No members found',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark)),
                const SizedBox(height: 6),
                const Text('Invite people using the flat code below',
                    style: TextStyle(color: AppColors.textLight),
                    textAlign: TextAlign.center),
              ],
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildHeaderCard(members.length),
            const SizedBox(height: 16),
            ...members.map((m) => _buildMemberCard(m)),
            const SizedBox(height: 24),
            _buildInviteSection(),
          ],
        );
      }),
    );
  }

  // ── Header card ───────────────────────────────────────────────────────────

  Widget _buildHeaderCard(int count) {
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Row(
        children: [
          Expanded(
            child: Text(
              'MEMBERS ($count)',
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                  letterSpacing: 0.5),
            ),
          ),
          GestureDetector(
            onTap: _copyCode,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    flat.code,
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.copy_rounded,
                      color: AppColors.primary, size: 14),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Member card ───────────────────────────────────────────────────────────

  Widget _buildMemberCard(FlatMember member) {
    final currentUserId = _authCtrl.currentUser.value?.id;
    final isCurrentUser = member.id == currentUserId;

    // Find settlement for this member
    final settlements = _expCtrl.settlements;
    final settlement = settlements.firstWhereOrNull(
      (s) => s.userId == member.id,
    );

    final balance = settlement?.balance ?? 0.0;
    final isCreditor = balance > 0;
    final isDebtor = balance < 0;
    final balanceColor = isCreditor
        ? AppColors.success
        : (isDebtor ? AppColors.error : AppColors.textLight);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        key: Key('member_${member.id}'),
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
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                radius: 22,
                child: Text(
                  member.name.isNotEmpty
                      ? member.name[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 16),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            member.name,
                            style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isCurrentUser) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              '(You)',
                              style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      member.email,
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.textLight),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: balanceColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isCreditor
                          ? '+${balance.toRupeesCompact()}'
                          : isDebtor
                              ? balance.toRupeesCompact()
                              : 'Settled',
                      style: TextStyle(
                          color: balanceColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                  if (!isCurrentUser) ...[
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () {
                        Get.snackbar('Coming soon',
                            'Remove member feature coming soon',
                            snackPosition: SnackPosition.BOTTOM);
                      },
                      child: const Icon(Icons.remove_circle_outline,
                          color: AppColors.error, size: 20),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Invite section ────────────────────────────────────────────────────────

  Widget _buildInviteSection() {
    return Container(
      padding: const EdgeInsets.all(20),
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
          const Text(
            'INVITE NEW MEMBER',
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textMedium,
                letterSpacing: 0.5),
          ),
          const SizedBox(height: 14),
          Text(
            flat.code,
            style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
                letterSpacing: 4),
          ),
          const SizedBox(height: 6),
          const Text(
            'Share this code with your flatmate',
            style: TextStyle(fontSize: 12, color: AppColors.textLight),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton.icon(
                    key: const Key('copy_code_btn'),
                    onPressed: _copyCode,
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text('Copy Code'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      textStyle: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: OutlinedButton.icon(
                    key: const Key('share_btn'),
                    onPressed: () {
                      Get.snackbar(
                          'Coming soon', 'Share feature coming soon',
                          snackPosition: SnackPosition.BOTTOM);
                    },
                    icon: const Icon(Icons.share_outlined, size: 18),
                    label: const Text('Share'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      textStyle: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
