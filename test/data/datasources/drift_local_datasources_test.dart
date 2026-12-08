import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendas_app/src/data/datasources/local/category/category_drift_local_datasource.dart';
import 'package:vendas_app/src/data/datasources/local/client/client_drift_local_datasource.dart';
import 'package:vendas_app/src/data/datasources/local/database/app_database.dart';
import 'package:vendas_app/src/data/datasources/local/order/order_drift_local_datasource.dart';
import 'package:vendas_app/src/data/datasources/local/product/product_drift_local_datasource.dart';
import 'package:vendas_app/src/models/category_model.dart';
import 'package:vendas_app/src/models/client_model.dart';
import 'package:vendas_app/src/models/order_model.dart';
import 'package:vendas_app/src/models/product_model.dart';

void main() {
  late AppDatabase database;
  late ClientDriftLocalDatasource clientDatasource;
  late CategoryDriftLocalDatasource categoryDatasource;
  late ProductDriftLocalDatasource productDatasource;
  late OrderDriftLocalDatasource orderDatasource;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    clientDatasource = ClientDriftLocalDatasource(database);
    categoryDatasource = CategoryDriftLocalDatasource(database);
    productDatasource = ProductDriftLocalDatasource(database);
    orderDatasource = OrderDriftLocalDatasource(database);
  });

  tearDown(() => database.close());

  group('Persistência SQLite com Drift', () {
    test('deve executar o CRUD de clientes', () async {
      final client = ClientModel(
        name: 'Cliente Teste',
        email: 'cliente@teste.com',
        phone: '11999999999',
      );

      await clientDatasource.add(client);
      var clients = await clientDatasource.getAll();
      expect(clients.single.name, 'Cliente Teste');

      await clientDatasource.update(
        client.copyWith(name: 'Cliente Atualizado'),
      );
      clients = await clientDatasource.getAll();
      expect(clients.single.name, 'Cliente Atualizado');

      await clientDatasource.delete(client.id);
      clients = await clientDatasource.getAll();
      expect(clients, isEmpty);
    });

    test('deve executar o CRUD de categorias', () async {
      final category = CategoryModel(name: 'Categoria Teste');

      await categoryDatasource.add(category);
      var categories = await categoryDatasource.getAll();
      expect(categories.single.name, 'Categoria Teste');

      await categoryDatasource.update(
        category.copyWith(name: 'Categoria Atualizada'),
      );
      categories = await categoryDatasource.getAll();
      expect(categories.single.name, 'Categoria Atualizada');

      await categoryDatasource.delete(category.id);
      categories = await categoryDatasource.getAll();
      expect(categories, isEmpty);
    });

    test('deve executar o CRUD de produtos', () async {
      final product = ProductModel(
        name: 'Produto Teste',
        price: 99.90,
        imageUrl: 'https://example.com/produto.png',
        category: 'Categoria Teste',
      );

      await productDatasource.add(product);
      var products = await productDatasource.getAll();
      expect(products.single.name, 'Produto Teste');
      expect(products.single.price, 99.90);

      await productDatasource.update(
        product.copyWith(name: 'Produto Atualizado', isFavorite: true),
      );
      products = await productDatasource.getAll();
      expect(products.single.name, 'Produto Atualizado');
      expect(products.single.isFavorite, isTrue);

      await productDatasource.delete(product.id);
      products = await productDatasource.getAll();
      expect(products, isEmpty);
    });

    test('deve armazenar o pedido com cliente, data, produtos e total', () async {
      final client = ClientModel(
        name: 'Cliente do Pedido',
        email: 'pedido@teste.com',
        phone: '21988888888',
      );
      final notebook = ProductModel(
        name: 'Notebook',
        price: 2500,
        imageUrl: 'https://example.com/notebook.png',
      );
      final mouse = ProductModel(
        name: 'Mouse',
        price: 50,
        imageUrl: 'https://example.com/mouse.png',
      );
      final order = OrderModel(
        client: client,
        date: DateTime(2026, 12, 8, 14, 30),
        items: [
          OrderItem(product: notebook, quantity: 2),
          OrderItem(product: mouse, quantity: 3),
        ],
      );

      await orderDatasource.add(order);

      final orders = await orderDatasource.getAll();
      final restored = orders.single;

      expect(restored.client.name, 'Cliente do Pedido');
      expect(restored.client.email, 'pedido@teste.com');
      expect(restored.date, DateTime(2026, 12, 8, 14, 30));
      expect(restored.items.length, 2);
      expect(restored.items.first.product.name, 'Notebook');
      expect(restored.items.first.quantity, 2);
      expect(restored.totalAmount, 5150);

      await orderDatasource.delete(order.id);
      expect(await orderDatasource.getAll(), isEmpty);
    });

    test('deve manter os dados do pedido mesmo após excluir o produto', () async {
      final client = ClientModel(name: 'Cliente', email: '', phone: '');
      final product = ProductModel(
        name: 'Produto Excluído',
        price: 30,
        imageUrl: '',
      );
      final order = OrderModel(
        client: client,
        items: [OrderItem(product: product, quantity: 4)],
      );

      await productDatasource.add(product);
      await orderDatasource.add(order);
      await productDatasource.delete(product.id);

      final restored = (await orderDatasource.getAll()).single;
      expect(restored.items.single.product.name, 'Produto Excluído');
      expect(restored.items.single.quantity, 4);
      expect(restored.totalAmount, 120);
    });

    test('mantém cadastros, alterações e exclusões após reabrir o banco', () async {
      final directory = await Directory.systemTemp.createTemp('vendas_app_drift_test_');
      final file = File('${directory.path}/vendas_app.sqlite');

      final firstConnection = AppDatabase.forTesting(NativeDatabase(file));
      await firstConnection.seedIfNeeded();

      final clients = ClientDriftLocalDatasource(firstConnection);
      final categories = CategoryDriftLocalDatasource(firstConnection);
      final products = ProductDriftLocalDatasource(firstConnection);
      final orders = OrderDriftLocalDatasource(firstConnection);

      // Alterações
      final joao = (await clients.getAll()).firstWhere((client) => client.id == 'seed-client-joao');
      await clients.update(joao.copyWith(name: 'João Atualizado'));

      final notebook = (await products.getAll()).firstWhere((product) => product.id == 'seed-product-notebook');
      await products.update(notebook.copyWith(price: 1999.90));

      // Exclusões
      await clients.delete('seed-client-maria');
      await categories.delete('seed-category-moveis');
      await products.delete('seed-product-cadeira');

      // Cadastro de um pedido completo
      final orderClient = ClientModel(
        name: 'Cliente Persistente',
        email: 'persistente@teste.com',
        phone: '31999999999',
      );
      final orderProduct = ProductModel(
        name: 'Produto Persistente',
        price: 75.50,
        imageUrl: 'https://example.com/produto.png',
        category: 'Geral',
      );
      final order = OrderModel(
        client: orderClient,
        date: DateTime(2026, 12, 8, 9, 15),
        items: [
          OrderItem(product: orderProduct, quantity: 2),
          OrderItem(product: notebook.copyWith(price: 1999.90), quantity: 1),
        ],
      );
      await clients.add(orderClient);
      await products.add(orderProduct);
      await orders.add(order);

      await firstConnection.close();

      // Reabre o mesmo arquivo, simulando o reinício do aplicativo
      final secondConnection = AppDatabase.forTesting(NativeDatabase(file));
      await secondConnection.seedIfNeeded();

      final restoredClients = await ClientDriftLocalDatasource(
        secondConnection,
      ).getAll();
      expect(
        restoredClients.any((client) => client.id == 'seed-client-maria'),
        isFalse,
      );
      expect(
        restoredClients.firstWhere((client) => client.id == 'seed-client-joao').name,
        'João Atualizado',
      );
      expect(
        restoredClients.any((client) => client.id == orderClient.id),
        isTrue,
      );

      final restoredCategories = await CategoryDriftLocalDatasource(
        secondConnection,
      ).getAll();
      expect(
        restoredCategories.any(
          (category) => category.id == 'seed-category-moveis',
        ),
        isFalse,
      );

      final restoredProducts = await ProductDriftLocalDatasource(
        secondConnection,
      ).getAll();
      expect(
        restoredProducts.any((product) => product.id == 'seed-product-cadeira'),
        isFalse,
      );
      expect(
        restoredProducts.firstWhere((product) => product.id == 'seed-product-notebook').price,
        1999.90,
      );

      final restoredOrders = await OrderDriftLocalDatasource(
        secondConnection,
      ).getAll();
      final restoredOrder = restoredOrders.firstWhere((item) => item.id == order.id);
      expect(restoredOrder.client.name, 'Cliente Persistente');
      expect(restoredOrder.date, DateTime(2026, 12, 8, 9, 15));
      expect(restoredOrder.items.length, 2);
      expect(restoredOrder.items.first.quantity, 2);
      expect(restoredOrder.totalAmount, 2150.90);

      await secondConnection.close();
      await directory.delete(recursive: true);
    });
  });
}
