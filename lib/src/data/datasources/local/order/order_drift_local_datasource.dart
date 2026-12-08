import 'package:drift/drift.dart';
import 'package:vendas_app/src/data/database/app_database.dart';
import 'package:vendas_app/src/models/client_model.dart';
import 'package:vendas_app/src/models/order_model.dart';
import 'package:vendas_app/src/models/product_model.dart';
import 'order_local_datasource.dart';

class OrderDriftLocalDatasource implements OrderLocalDatasource {
  final AppDatabase _database;

  OrderDriftLocalDatasource(this._database);

  @override
  Future<List<OrderModel>> getAll() async {
    final orderRows = await _database.select(_database.orders).get();
    final itemRows =
        await (_database.select(_database.orderItems)
              ..orderBy([(table) => OrderingTerm(expression: table.id)]))
            .get();

    final itemsByOrder = <String, List<OrderItem>>{};
    for (final row in itemRows) {
      itemsByOrder.putIfAbsent(row.orderId, () => []).add(
        OrderItem(
          product: ProductModel(
            id: row.productId,
            name: row.productName,
            price: row.productPrice,
            imageUrl: row.productImageUrl,
            category: row.productCategory,
            isFavorite: row.productIsFavorite,
          ),
          quantity: row.quantity,
        ),
      );
    }

    return orderRows
        .map(
          (row) => OrderModel(
            id: row.id,
            client: ClientModel(
              id: row.clientId,
              name: row.clientName,
              email: row.clientEmail,
              phone: row.clientPhone,
            ),
            items: itemsByOrder[row.id] ?? const [],
            date: row.date,
          ),
        )
        .toList();
  }

  @override
  Future<void> add(OrderModel order) async {
    await _database.transaction(() async {
      await _database
          .into(_database.orders)
          .insert(_orderCompanion(order));
      for (final item in order.items) {
        await _database
            .into(_database.orderItems)
            .insert(_orderItemCompanion(order.id, item));
      }
    });
  }

  @override
  Future<void> update(OrderModel order) async {
    await _database.transaction(() async {
      await (_database.update(
        _database.orders,
      )..where((table) => table.id.equals(order.id))).write(
        OrdersCompanion(
          clientId: Value(order.client.id),
          clientName: Value(order.client.name),
          clientEmail: Value(order.client.email),
          clientPhone: Value(order.client.phone),
          date: Value(order.date),
        ),
      );

      await (_database.delete(
        _database.orderItems,
      )..where((table) => table.orderId.equals(order.id))).go();

      for (final item in order.items) {
        await _database
            .into(_database.orderItems)
            .insert(_orderItemCompanion(order.id, item));
      }
    });
  }

  @override
  Future<void> delete(String id) async {
    await _database.transaction(() async {
      await (_database.delete(
        _database.orderItems,
      )..where((table) => table.orderId.equals(id))).go();
      await (_database.delete(
        _database.orders,
      )..where((table) => table.id.equals(id))).go();
    });
  }

  OrdersCompanion _orderCompanion(OrderModel order) {
    return OrdersCompanion.insert(
      id: order.id,
      clientId: order.client.id,
      clientName: order.client.name,
      clientEmail: order.client.email,
      clientPhone: order.client.phone,
      date: order.date,
    );
  }

  OrderItemsCompanion _orderItemCompanion(String orderId, OrderItem item) {
    return OrderItemsCompanion.insert(
      orderId: orderId,
      productId: item.product.id,
      productName: item.product.name,
      productPrice: item.product.price,
      productImageUrl: item.product.imageUrl,
      productCategory: item.product.category,
      productIsFavorite: item.product.isFavorite,
      quantity: item.quantity,
    );
  }
}
