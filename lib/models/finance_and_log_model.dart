import 'transaction_model.dart';

class ExpenseModel {
  final int id;
  final int sessionId;
  final int userId;
  final String userName;
  final String category; // Bahan Baku, Kemasan, Operasional, Lainnya
  final String title;
  final double amount;
  final PaymentMethod paymentMethod;
  final String? receiptImageUrl;
  final DateTime expenseDate;

  const ExpenseModel({
    required this.id,
    required this.sessionId,
    required this.userId,
    required this.userName,
    required this.category,
    required this.title,
    required this.amount,
    required this.paymentMethod,
    this.receiptImageUrl,
    required this.expenseDate,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) => ExpenseModel(
        id: json['id'] ?? 0,
        sessionId: json['session_id'] ?? 0,
        userId: json['user_id'] ?? 0,
        userName: json['user_name'] ?? 'Kasir',
        category: json['category'] ?? 'Lainnya',
        title: json['title'] ?? '',
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        paymentMethod: PaymentMethodExt.fromApi(json['payment_method']),
        receiptImageUrl: json['receipt_image_url'],
        expenseDate: DateTime.tryParse(json['expense_date']?.toString() ?? '') ??
            DateTime.now(),
      );
}

class FinancialMovementModel {
  final int id;
  final String accountType; // tunai | transfer
  final String movementType; // in | out | transfer_in | transfer_out
  final String sourceType;
  final double amount;
  final String description;
  final String createdByName;
  final DateTime createdAt;

  const FinancialMovementModel({
    required this.id,
    required this.accountType,
    required this.movementType,
    required this.sourceType,
    required this.amount,
    required this.description,
    required this.createdByName,
    required this.createdAt,
  });

  factory FinancialMovementModel.fromJson(Map<String, dynamic> json) =>
      FinancialMovementModel(
        id: json['id'] ?? 0,
        accountType: json['account_type'] ?? 'tunai',
        movementType: json['movement_type'] ?? 'in',
        sourceType: json['source_type'] ?? 'manual',
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        description: json['description'] ?? '',
        createdByName: json['created_by_name'] ?? 'Owner',
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
            DateTime.now(),
      );
}

class ActivityLogModel {
  final int id;
  final String userName;
  final String role;
  final String actionType;
  final String entityType;
  final String description;
  final DateTime createdAt;

  const ActivityLogModel({
    required this.id,
    required this.userName,
    required this.role,
    required this.actionType,
    required this.entityType,
    required this.description,
    required this.createdAt,
  });

  factory ActivityLogModel.fromJson(Map<String, dynamic> json) =>
      ActivityLogModel(
        id: json['id'] ?? 0,
        userName: json['user_name'] ?? '',
        role: json['role'] ?? 'kasir',
        actionType: json['action_type'] ?? '',
        entityType: json['entity_type'] ?? '',
        description: json['description'] ?? '',
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
            DateTime.now(),
      );
}
