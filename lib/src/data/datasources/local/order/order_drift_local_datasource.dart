import 'package:vendas_app/src/data/datasources/local/database/app_database.dart';
import 'package:vendas_app/src/models/order_model.dart';
import 'order_local_datasource.dart';

class OrderDriftLocalDatasource implements OrderLocalDatasource {
  final AppDatabase _database;

  OrderDriftLocalDatasource(this._database);

  @override
  Future<List<OrderModel>> getAll() => _database.getAllOrders();

  @override
  Future<void> add(OrderModel order) => _database.saveOrder(order);

  @override
  Future<void> update(OrderModel order) => _database.saveOrder(order);

  @override
  Future<void> delete(String id) => _database.deleteOrder(id);
}
