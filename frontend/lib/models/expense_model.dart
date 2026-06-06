// models/expense_model.dart

class ExpenseModel {
  final String id;
  final String flatId;
  final String category;
  final double amount;
  final String? description;
  final String? billPhotoUrl;
  final String splitType;
  final String month;
  final String? createdBy;
  final String? createdById;
  final String? createdAt;

  const ExpenseModel({
    required this.id,
    required this.flatId,
    required this.category,
    required this.amount,
    this.description,
    this.billPhotoUrl,
    required this.splitType,
    required this.month,
    this.createdBy,
    this.createdById,
    this.createdAt,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) => ExpenseModel(
        id: json['id'] as String,
        flatId: json['flat_id'] as String? ?? '',
        category: json['category'] as String? ?? 'other',
        amount: (json['amount'] as num).toDouble(),
        description: json['description'] as String?,
        billPhotoUrl: json['bill_photo_url'] as String?,
        splitType: json['split_type'] as String? ?? 'equal',
        month: json['month'] as String? ?? '',
        createdBy: json['created_by'] as String?,
        createdById: json['created_by_id'] as String?,
        createdAt: json['created_at'] as String?,
      );
}

