import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:vendas_app/src/models/category_model.dart';
import 'package:vendas_app/src/models/client_model.dart';
import 'package:vendas_app/src/models/order_model.dart';
import 'package:vendas_app/src/models/product_model.dart';

part 'app_database.g.dart';

@DataClassName('ClientRow')
class Clients extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get email => text().withDefault(const Constant(''))();
  TextColumn get phone => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CategoryRow')
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ProductRow')
class Products extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  RealColumn get price => real()();
  TextColumn get imageUrl => text().withDefault(const Constant(''))();
  TextColumn get category => text().withDefault(const Constant('Geral'))();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('OrderRow')
class Orders extends Table {
  TextColumn get id => text()();
  TextColumn get clientId => text()();
  TextColumn get clientName => text()();
  TextColumn get clientEmail => text().withDefault(const Constant(''))();
  TextColumn get clientPhone => text().withDefault(const Constant(''))();
  DateTimeColumn get date => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('OrderItemRow')
class OrderItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get orderId => text().references(Orders, #id, onDelete: KeyAction.cascade)();
  TextColumn get productId => text()();
  TextColumn get productName => text()();
  RealColumn get productPrice => real()();
  TextColumn get productImageUrl => text().withDefault(const Constant(''))();
  TextColumn get productCategory => text().withDefault(const Constant('Geral'))();
  BoolColumn get productIsFavorite => boolean().withDefault(const Constant(false))();
  IntColumn get quantity => integer()();
}

@DataClassName('MetadataRow')
class AppMetadata extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [Clients, Categories, Products, Orders, OrderItems, AppMetadata],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'vendas_app'));

  /// Usado nos testes para abrir um banco em memória ou em um arquivo
  /// temporário, sem depender do path_provider.
  AppDatabase.forTesting(super.e);

  static const _seedVersionKey = 'seed_version';
  static const _seedVersion = '1';

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (migrator) => migrator.createAll(),
      beforeOpen: (details) async {
        await customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Clientes
  // ---------------------------------------------------------------------------

  Future<List<ClientModel>> getAllClients() async {
    final rows = await (select(clients)..orderBy([(table) => OrderingTerm.asc(table.name)])).get();

    return rows.map(_clientFromRow).toList();
  }

  Future<void> saveClient(ClientModel client) {
    return into(clients).insertOnConflictUpdate(
      ClientsCompanion.insert(
        id: client.id,
        name: client.name,
        email: Value(client.email),
        phone: Value(client.phone),
      ),
    );
  }

  Future<void> deleteClient(String id) async {
    await (delete(clients)..where((table) => table.id.equals(id))).go();
  }

  // ---------------------------------------------------------------------------
  // Categorias
  // ---------------------------------------------------------------------------

  Future<List<CategoryModel>> getAllCategories() async {
    final rows = await (select(categories)..orderBy([(table) => OrderingTerm.asc(table.name)])).get();

    return rows.map((row) => CategoryModel(id: row.id, name: row.name)).toList();
  }

  Future<void> saveCategory(CategoryModel category) {
    return into(categories).insertOnConflictUpdate(
      CategoriesCompanion.insert(id: category.id, name: category.name),
    );
  }

  Future<void> deleteCategory(String id) async {
    await (delete(categories)..where((table) => table.id.equals(id))).go();
  }

  // ---------------------------------------------------------------------------
  // Produtos
  // ---------------------------------------------------------------------------

  Future<List<ProductModel>> getAllProducts() async {
    final rows = await (select(products)..orderBy([(table) => OrderingTerm.asc(table.name)])).get();

    return rows.map(_productFromRow).toList();
  }

  Future<void> saveProduct(ProductModel product) {
    return into(products).insertOnConflictUpdate(
      ProductsCompanion.insert(
        id: product.id,
        name: product.name,
        price: product.price,
        imageUrl: Value(product.imageUrl),
        category: Value(product.category),
        isFavorite: Value(product.isFavorite),
      ),
    );
  }

  Future<void> deleteProduct(String id) async {
    await (delete(products)..where((table) => table.id.equals(id))).go();
  }

  // ---------------------------------------------------------------------------
  // Pedidos
  // ---------------------------------------------------------------------------

  Future<List<OrderModel>> getAllOrders() async {
    final orderRows = await (select(orders)..orderBy([(table) => OrderingTerm.desc(table.date)])).get();
    final itemRows = await (select(orderItems)..orderBy([(table) => OrderingTerm.asc(table.id)])).get();

    final itemsByOrder = <String, List<OrderItem>>{};
    for (final row in itemRows) {
      itemsByOrder
          .putIfAbsent(row.orderId, () => [])
          .add(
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

    return orderRows.map((row) {
      return OrderModel(
        id: row.id,
        client: ClientModel(
          id: row.clientId,
          name: row.clientName,
          email: row.clientEmail,
          phone: row.clientPhone,
        ),
        items: itemsByOrder[row.id] ?? const [],
        date: row.date,
      );
    }).toList();
  }

  Future<void> saveOrder(OrderModel order) async {
    await transaction(() async {
      await into(orders).insertOnConflictUpdate(
        OrdersCompanion.insert(
          id: order.id,
          clientId: order.client.id,
          clientName: order.client.name,
          clientEmail: Value(order.client.email),
          clientPhone: Value(order.client.phone),
          date: order.date,
        ),
      );

      // Um pedido salvo novamente substitui seus itens antigos.
      await (delete(orderItems)..where((table) => table.orderId.equals(order.id))).go();

      for (final item in order.items) {
        await into(orderItems).insert(
          OrderItemsCompanion.insert(
            orderId: order.id,
            productId: item.product.id,
            productName: item.product.name,
            productPrice: item.product.price,
            productImageUrl: Value(item.product.imageUrl),
            productCategory: Value(item.product.category),
            productIsFavorite: Value(item.product.isFavorite),
            quantity: item.quantity,
          ),
        );
      }
    });
  }

  Future<void> deleteOrder(String id) async {
    await transaction(() async {
      await (delete(orderItems)..where((table) => table.orderId.equals(id))).go();
      await (delete(orders)..where((table) => table.id.equals(id))).go();
    });
  }

  // ---------------------------------------------------------------------------
  // Dados iniciais
  // ---------------------------------------------------------------------------

  /// Popula clientes, categorias e produtos na primeira execução.
  ///
  /// A marca em [AppMetadata] evita que os dados sejam recriados depois que o
  /// usuário apagar registros. Assim, exclusões continuam válidas ao reabrir o
  /// aplicativo.
  Future<void> seedIfNeeded() async {
    final marker = await (select(appMetadata)..where((table) => table.key.equals(_seedVersionKey))).getSingleOrNull();

    if (marker != null) return;

    await transaction(() async {
      final currentMarker = await (select(
        appMetadata,
      )..where((table) => table.key.equals(_seedVersionKey))).getSingleOrNull();
      if (currentMarker != null) return;

      for (final client in _seedClients) {
        await saveClient(client);
      }
      for (final category in _seedCategories) {
        await saveCategory(category);
      }
      for (final product in _seedProducts) {
        await saveProduct(product);
      }

      await into(appMetadata).insertOnConflictUpdate(
        AppMetadataCompanion.insert(
          key: _seedVersionKey,
          value: _seedVersion,
        ),
      );
    });
  }

  ClientModel _clientFromRow(ClientRow row) {
    return ClientModel(
      id: row.id,
      name: row.name,
      email: row.email,
      phone: row.phone,
    );
  }

  ProductModel _productFromRow(ProductRow row) {
    return ProductModel(
      id: row.id,
      name: row.name,
      price: row.price,
      imageUrl: row.imageUrl,
      category: row.category,
      isFavorite: row.isFavorite,
    );
  }

  static final List<ClientModel> _seedClients = [
    ClientModel(
      id: 'seed-client-joao',
      name: 'João Silva',
      email: 'joao.silva@example.com',
      phone: '11999999999',
    ),
    ClientModel(
      id: 'seed-client-maria',
      name: 'Maria Souza',
      email: 'maria.souza@example.com',
      phone: '21988888888',
    ),
  ];

  static final List<CategoryModel> _seedCategories = [
    CategoryModel(id: 'seed-category-informatica', name: 'Informática'),
    CategoryModel(id: 'seed-category-moveis', name: 'Móveis'),
    CategoryModel(id: 'seed-category-geral', name: 'Geral'),
  ];

  static final List<ProductModel> _seedProducts = [
    ProductModel(
      id: 'seed-product-notebook',
      name: 'Notebook',
      price: 2500.0,
      imageUrl: 'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?q=80&w=600&auto=format&fit=crop',
      category: 'Informática',
    ),
    ProductModel(
      id: 'seed-product-cadeira',
      name: 'Cadeira',
      price: 80.0,
      imageUrl: 'https://images.unsplash.com/photo-1505843490538-5133c6c7d0e1?q=80&w=600&auto=format&fit=crop',
      category: 'Móveis',
    ),
    ProductModel(
      id: 'seed-product-teclado',
      name: 'Teclado Mecânico',
      price: 150.0,
      imageUrl: 'https://images.unsplash.com/photo-1595225476474-87563907a212?q=80&w=600&auto=format&fit=crop',
      category: 'Informática',
    ),
    ProductModel(
      id: 'seed-product-monitor',
      name: 'Monitor 24" Full HD',
      price: 500.0,
      imageUrl: 'https://images.unsplash.com/photo-1527443224154-c4a3942d3acf?q=80&w=600&auto=format&fit=crop',
      category: 'Informática',
    ),
    ProductModel(
      id: 'seed-product-mouse',
      name: 'Mouse Sem Fio',
      price: 50.0,
      imageUrl: 'https://images.unsplash.com/photo-1527864550417-7fd91fc51a46?q=80&w=600&auto=format&fit=crop',
      category: 'Informática',
    ),
  ];
}
