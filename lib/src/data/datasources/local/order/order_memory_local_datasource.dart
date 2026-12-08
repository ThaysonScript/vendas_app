import 'package:vendas_app/src/models/client_model.dart';
import 'package:vendas_app/src/models/order_model.dart';
import 'package:vendas_app/src/models/product_model.dart';
import 'order_local_datasource.dart';

class OrderMemoryLocalDatasource implements OrderLocalDatasource {
  final List<OrderModel> _items = [];

  OrderMemoryLocalDatasource({bool seedDemoData = false}) {
    if (seedDemoData) {
      _items.add(_buildDemoOrder());
    }
  }

  /// Pedido inicial usado para demonstrar a tela de detalhes:
  /// dois produtos, sendo que um deles possui quantidade maior que um.
  OrderModel _buildDemoOrder() {
    final client = ClientModel(
      id: 'demo-client-0001',
      name: 'João Silva',
      email: 'joao.silva@example.com',
      phone: '(11) 98888-8888',
    );

    final notebook = ProductModel(
      id: 'demo-product-0001',
      name: 'Notebook Pro 15',
      price: 8500.0,
      imageUrl: '',
      category: 'Informática',
    );
    final mouse = ProductModel(
      id: 'demo-product-0002',
      name: 'Mouse Sem Fio',
      price: 250.0,
      imageUrl: '',
      category: 'Informática',
    );

    return OrderModel(
      id: 'demo-order-0001',
      client: client,
      date: DateTime.now().subtract(const Duration(days: 1)),
      items: [
        OrderItem(product: notebook, quantity: 1),
        OrderItem(product: mouse, quantity: 2),
      ],
    );
  }

  @override
  Future<List<OrderModel>> getAll() async {
    return _items;
  }

  @override
  Future<void> add(OrderModel order) async {
    _items.add(order);
  }

  @override
  Future<void> update(OrderModel order) async {
    final index = _items.indexWhere((o) => o.id == order.id);
    if (index != -1) {
      _items[index] = order;
    }
  }

  @override
  Future<void> delete(String id) async {
    _items.removeWhere((o) => o.id == id);
  }
}
