import 'package:vendas_app/src/data/datasources/local/database/app_database.dart';
import 'package:vendas_app/src/models/product_model.dart';
import 'product_local_datasource.dart';

class ProductDriftLocalDatasource implements ProductLocalDatasource {
  final AppDatabase _database;

  ProductDriftLocalDatasource(this._database);

  @override
  Future<List<ProductModel>> getAll() => _database.getAllProducts();

  @override
  Future<void> add(ProductModel product) => _database.saveProduct(product);

  @override
  Future<void> update(ProductModel product) => _database.saveProduct(product);

  @override
  Future<void> delete(String id) => _database.deleteProduct(id);
}
