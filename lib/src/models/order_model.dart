import 'package:uuid/uuid.dart';
import 'client_model.dart';
import 'product_model.dart';

class OrderItem {
  final ProductModel product;
  final int quantity;

  OrderItem({
    required this.product,
    required this.quantity,
  });

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      product: ProductModel.fromMap(
        Map<String, dynamic>.from(map['product'] as Map),
      ),
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'product': product.toMap(),
      'quantity': quantity,
    };
  }

  double get total => product.price * quantity;
}

class OrderModel {
  final String id;
  final ClientModel client;
  final List<OrderItem> items;
  final DateTime date;

  OrderModel({
    String? id,
    required this.client,
    required this.items,
    DateTime? date,
  }) : id = id ?? const Uuid().v4(),
       date = date ?? DateTime.now();

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    final items = (map['items'] as List<dynamic>? ?? const [])
        .map((item) => OrderItem.fromMap(Map<String, dynamic>.from(item as Map)))
        .toList();

    return OrderModel(
      id: map['id'] as String?,
      client: ClientModel.fromMap(
        Map<String, dynamic>.from(map['client'] as Map),
      ),
      items: items,
      date: DateTime.tryParse(map['date'] as String? ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'client': client.toMap(),
      'items': items.map((item) => item.toMap()).toList(),
      'date': date.toIso8601String(),
    };
  }

  double get totalAmount {
    return items.fold(0.0, (sum, item) => sum + item.total);
  }

  OrderModel copyWith({
    String? id,
    ClientModel? client,
    List<OrderItem>? items,
    DateTime? date,
  }) {
    return OrderModel(
      id: id ?? this.id,
      client: client ?? this.client,
      items: items ?? this.items,
      date: date ?? this.date,
    );
  }
}
