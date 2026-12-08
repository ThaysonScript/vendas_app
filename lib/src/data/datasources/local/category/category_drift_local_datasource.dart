import 'package:vendas_app/src/data/datasources/local/database/app_database.dart';
import 'package:vendas_app/src/models/category_model.dart';
import 'category_local_datasource.dart';

class CategoryDriftLocalDatasource implements CategoryLocalDatasource {
  final AppDatabase _database;

  CategoryDriftLocalDatasource(this._database);

  @override
  Future<List<CategoryModel>> getAll() => _database.getAllCategories();

  @override
  Future<void> add(CategoryModel category) => _database.saveCategory(category);

  @override
  Future<void> update(CategoryModel category) => _database.saveCategory(category);

  @override
  Future<void> delete(String id) => _database.deleteCategory(id);
}
