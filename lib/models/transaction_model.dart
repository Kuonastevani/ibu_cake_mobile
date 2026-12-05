import 'product_model.dart';

enum PaymentMethod { tunai, qrisTransfer }

extension PaymentMethodExt on PaymentMethod {
  String get label => this == PaymentMethod.tunai ? 'Tunai' : 'QRIS / Transfer';
  String get apiValue =>
      this == PaymentMethod.tunai ? 'tunai' : 'qris_transfer';

  static PaymentMethod fromApi(String? value) =>
      value == 'qris_transfer' || value == 'transfer'
          ? PaymentMethod.qrisTransfer
          : PaymentMethod.tunai;
}

class CartItem {
  final ProductModel product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  double get subtotal => product.price * quantity;
}

class TransactionItemModel {
  final int productId;
  final String productName;
  final double unitPrice;
  final int quantity;
  final double subtotal;

  const TransactionItemModel({
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
    required this.subtotal,
  });

  factory TransactionItemModel.fromJson(Map<String, dynamic> json) =>
      TransactionItemModel(
        productId: json['product_id'] ?? 0,
        productName: json['product_name_snapshot'] ?? json['product_name'] ?? '',
        unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0,
        quantity: json['quantity'] ?? 0,
        subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'product_id': productId,
        'product_name_snapshot': productName,
        'unit_price': unitPrice,
        'quantity': quantity,
        'subtotal': subtotal,
      };
}

class TransactionModel {
  final int id;
  final String invoiceNumber;
  final int sessionId;
  final int cashierId;
  final String cashierName;
  final double subtotal;
  final double totalAmount;
  final PaymentMethod paymentMethod;
  final double cashReceived;
  final double changeAmount;
  final String status;
  final DateTime createdAt;
  final List<TransactionItemModel> items;

  const TransactionModel({
    required this.id,
    required this.invoiceNumber,
    required this.sessionId,
    required this.cashierId,
    required this.cashierName,
    required this.subtotal,
    required this.totalAmount,
    required this.paymentMethod,
    required this.cashReceived,
    required this.changeAmount,
    this.status = 'completed',
    required this.createdAt,
    required this.items,
  });

  String get itemsSummary =>
      items.map((e) => '${e.quantity}x ${e.productName}').join(', ');

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      TransactionModel(
        id: json['id'] ?? 0,
        invoiceNumber: json['invoice_number'] ?? '',
        sessionId: json['session_id'] ?? 0,
        cashierId: json['cashier_id'] ?? 0,
        cashierName: json['cashier_name'] ?? 'Kasir',
        subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
        totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0,
        paymentMethod: PaymentMethodExt.fromApi(json['payment_method']),
        cashReceived: (json['cash_received'] as num?)?.toDouble() ?? 0,
        changeAmount: (json['change_amount'] as num?)?.toDouble() ?? 0,
        status: json['status'] ?? 'completed',
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
            DateTime.now(),
        items: (json['items'] as List<dynamic>? ?? [])
            .map((e) => TransactionItemModel.fromJson(e))
            .toList(),
      );
}
