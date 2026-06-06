// models/settlement_model.dart

class SettlementModel {
  final String userId;
  final String name;
  final double totalPaid;
  final double totalOwes;
  final double balance;

  const SettlementModel({
    required this.userId,
    required this.name,
    required this.totalPaid,
    required this.totalOwes,
    required this.balance,
  });

  factory SettlementModel.fromJson(String userId, Map<String, dynamic> json) =>
      SettlementModel(
        userId: userId,
        name: json['name'] as String,
        totalPaid: (json['total_paid'] as num).toDouble(),
        totalOwes: (json['total_owes'] as num).toDouble(),
        balance: (json['balance'] as num).toDouble(),
      );

  /// Whether this person is owed money (they paid more than their share).
  bool get isCreditor => balance > 0;

  /// Whether this person owes money (they paid less than their share).
  bool get isDebtor => balance < 0;
}

