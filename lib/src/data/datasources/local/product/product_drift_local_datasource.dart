import 'package:drift/drift.dart';
import 'package:vendas_app/src/data/database/app_database.dart';
import 'package:vendas_app/src/models/product_model.dart';
import 'product_local_datasource.dart';

class ProductDriftLocalDatasource implements ProductLocalDatasource {
  final AppDatabase _database;

  ProductDriftLocalDatasource(this._database);

  @override
  Future<List<ProductModel>> getAll() async {
    final rows = await _database.select(_database.products).get();
    return rows
        .map(
          (row) => ProductModel(
            id: row.id,
            name: row.name,
            price: row.price,
            imageUrl: row.imageUrl,
            category: row.category,
            isFavorite: row.isFavorite,
          ),
        )
        .toList();
  }

  @override
  Future<void> add(ProductModel product) async {
    await _database
        .into(_database.products)
        .insert(
          ProductsCompanion.insert(
            id: product.id,
            name: product.name,
            price: product.price,
            imageUrl: product.imageUrl,
            category: product.category,
            isFavorite: product.isFavorite,
          ),
        );
  }

  @override
  Future<void> update(ProductModel product) async {
    await (_database.update(
      _database.products,
    )..where((table) => table.id.equals(product.id))).write(
      ProductsCompanion(
        name: Value(product.name),
        price: Value(product.price),
        imageUrl: Value(product.imageUrl),
        category: Value(product.category),
        isFavorite: Value(product.isFavorite),
      ),
    );
  }

  @override
  Future<void> delete(String id) async {
    await (_database.delete(
      _database.products,
    )..where((table) => table.id.equals(id))).go();
  }
}
