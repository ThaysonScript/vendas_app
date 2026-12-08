import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// Clientes cadastrados.
class Clients extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get email => text()();
  TextColumn get phone => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Produtos do catálogo, incluindo o estado de favorito.
class Products extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  RealColumn get price => real()();
  TextColumn get imageUrl => text()();
  TextColumn get category => text()();
  BoolColumn get isFavorite => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Categorias disponíveis para os produtos.
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Pedidos finalizados. Os dados do cliente são mantidos como snapshot
/// para preservar o histórico mesmo que o cadastro seja alterado.
class Orders extends Table {
  TextColumn get id => text()();
  TextColumn get clientId => text()();
  TextColumn get clientName => text()();
  TextColumn get clientEmail => text()();
  TextColumn get clientPhone => text()();
  DateTimeColumn get date => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Itens de um pedido. Os dados do produto também são um snapshot do
/// momento da compra.
@DataClassName('OrderItemRow')
class OrderItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get orderId =>
      text().references(Orders, #id, onDelete: KeyAction.cascade)();
  TextColumn get productId => text()();
  TextColumn get productName => text()();
  RealColumn get productPrice => real()();
  TextColumn get productImageUrl => text()();
  TextColumn get productCategory => text()();
  BoolColumn get productIsFavorite => boolean()();
  IntColumn get quantity => integer()();
}

@DriftDatabase(tables: [Clients, Products, Categories, Orders, OrderItems])
class AppDatabase extends _$AppDatabase {
  final bool seedData;

  AppDatabase({QueryExecutor? executor, this.seedData = true})
    : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      if (seedData) {
        await _seedDatabase();
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Banco SQLite persistido no diretório de suporte do aplicativo.
  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'vendas_app',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
    );
  }

  /// Dados iniciais usados na primeira criação do banco.
  Future<void> _seedDatabase() async {
    await batch((batch) {
      batch.insertAll(clients, [
        ClientsCompanion.insert(
          id: 'client-joao-silva',
          name: 'João Silva',
          email: 'joao.silva@example.com',
          phone: '(11) 98888-8888',
        ),
        ClientsCompanion.insert(
          id: 'client-maria-souza',
          name: 'Maria Souza',
          email: 'maria.souza@example.com',
          phone: '(21) 97777-7777',
        ),
      ]);

      batch.insertAll(categories, [
        CategoriesCompanion.insert(id: 'category-informatica', name: 'Informática'),
        CategoriesCompanion.insert(id: 'category-moveis', name: 'Móveis'),
        CategoriesCompanion.insert(id: 'category-geral', name: 'Geral'),
      ]);

      batch.insertAll(products, [
        ProductsCompanion.insert(
          id: 'product-notebook-pro-15',
          name: 'Notebook Pro 15',
          price: 8500.0,
          imageUrl:
              'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?q=80&w=600&auto=format&fit=crop',
          category: 'Informática',
          isFavorite: false,
        ),
        ProductsCompanion.insert(
          id: 'product-cadeira-ergonomica',
          name: 'Cadeira Ergonomica',
          price: 1200.0,
          // URL inválida de propósito para demonstrar o fallback de imagem.
          imageUrl: 'https://example.invalid/cadeira-ergonomica.jpg',
          category: 'Móveis',
          isFavorite: false,
        ),
        ProductsCompanion.insert(
          id: 'product-teclado-mecanico-rgb',
          name: 'Teclado Mecânico RGB',
          price: 450.0,
          imageUrl:
              'https://images.unsplash.com/photo-1595225476474-87563907a212?q=80&w=600&auto=format&fit=crop',
          category: 'Informática',
          isFavorite: false,
        ),
        ProductsCompanion.insert(
          id: 'product-monitor-ultrawide-34',
          name: 'Monitor UltraWide 34"',
          price: 3200.0,
          imageUrl:
              'https://images.unsplash.com/photo-1527443224154-c4a3942d3acf?q=80&w=600&auto=format&fit=crop',
          category: 'Informática',
          isFavorite: false,
        ),
        ProductsCompanion.insert(
          id: 'product-mouse-sem-fio',
          name: 'Mouse Sem Fio',
          price: 250.0,
          imageUrl:
              'https://images.unsplash.com/photo-1527864550417-7fd91fc51a46?q=80&w=600&auto=format&fit=crop',
          category: 'Informática',
          isFavorite: true,
        ),
      ]);

      batch.insert(
        orders,
        OrdersCompanion.insert(
          id: 'order-demo-0001',
          clientId: 'client-joao-silva',
          clientName: 'João Silva',
          clientEmail: 'joao.silva@example.com',
          clientPhone: '(11) 98888-8888',
          date: DateTime.now().subtract(const Duration(days: 1)),
        ),
      );

      batch.insertAll(orderItems, [
        OrderItemsCompanion.insert(
          orderId: 'order-demo-0001',
          productId: 'product-notebook-pro-15',
          productName: 'Notebook Pro 15',
          productPrice: 8500.0,
          productImageUrl: '',
          productCategory: 'Informática',
          productIsFavorite: false,
          quantity: 1,
        ),
        OrderItemsCompanion.insert(
          orderId: 'order-demo-0001',
          productId: 'product-mouse-sem-fio',
          productName: 'Mouse Sem Fio',
          productPrice: 250.0,
          productImageUrl: '',
          productCategory: 'Informática',
          productIsFavorite: true,
          quantity: 2,
        ),
      ]);
    });
  }
}
