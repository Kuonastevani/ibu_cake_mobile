class ProductModel {
  final int id;
  final String name;
  final double price;
  final int stock;
  final String? imageUrl;
  final bool isActive;
  final DateTime? updatedAt;

  const ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    this.imageUrl,
    this.isActive = true,
    this.updatedAt,
  });

  bool get isAvailable => stock > 0 && isActive;

  ProductModel copyWith({
    int? id,
    String? name,
    double? price,
    int? stock,
    String? imageUrl,
    bool? isActive,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      imageUrl: imageUrl ?? this.imageUrl,
      isActive: isActive ?? this.isActive,
      updatedAt: DateTime.now(),
    );
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
        id: json['id'] ?? 0,
        name: json['name'] ?? '',
        price: (json['price'] as num?)?.toDouble() ?? 0.0,
        stock: json['stock'] ?? 0,
        imageUrl: (() {
          final raw =
              (json['image_url'] ?? json['imageUrl'])?.toString().trim();
          return (raw == null || raw.isEmpty || raw.startsWith('blob:'))
              ? null
              : raw;
        })(),
        isActive: (json['is_active'] ?? 1) == 1 || json['is_active'] == true,
        updatedAt: json['updated_at'] != null
            ? DateTime.tryParse(json['updated_at'].toString())
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'stock': stock,
        'image_url': imageUrl,
        'is_active': isActive,
      };
}

class StockMovementModel {
  final int id;
  final int productId;
  final String productName;
  final String userName;
  final String movementType; // initial, restock, adjustment, sale
  final int quantityChange;
  final int stockBefore;
  final int stockAfter;
  final String note;
  final DateTime createdAt;

  const StockMovementModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.userName,
    required this.movementType,
    required this.quantityChange,
    required this.stockBefore,
    required this.stockAfter,
    required this.note,
    required this.createdAt,
  });

  factory StockMovementModel.fromJson(Map<String, dynamic> json) =>
      StockMovementModel(
        id: json['id'] ?? 0,
        productId: json['product_id'] ?? 0,
        productName: json['product_name'] ?? '',
        userName: json['user_name'] ?? '',
        movementType: json['movement_type'] ?? 'adjustment',
        quantityChange: json['quantity_change'] ?? 0,
        stockBefore: json['stock_before'] ?? 0,
        stockAfter: json['stock_after'] ?? 0,
        note: json['note'] ?? '',
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
            DateTime.now(),
      );
}
