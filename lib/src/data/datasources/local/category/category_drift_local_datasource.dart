import 'package:drift/drift.dart';
import 'package:vendas_app/src/data/database/app_database.dart';
import 'package:vendas_app/src/models/category_model.dart';
import 'category_local_datasource.dart';

class CategoryDriftLocalDatasource implements CategoryLocalDatasource {
  final AppDatabase _database;

  CategoryDriftLocalDatasource(this._database);

  @override
  Future<List<CategoryModel>> getAll() async {
    final rows = await _database.select(_database.categories).get();
    return rows
        .map((row) => CategoryModel(id: row.id, name: row.name))
        .toList();
  }

  @override
  Future<void> add(CategoryModel category) async {
    await _database
        .into(_database.categories)
        .insert(
          CategoriesCompanion.insert(id: category.id, name: category.name),
        );
  }

  @override
  Future<void> update(CategoryModel category) async {
    await (_database.update(
      _database.categories,
    )..where((table) => table.id.equals(category.id))).write(
      CategoriesCompanion(name: Value(category.name)),
    );
  }

  @override
  Future<void> delete(String id) async {
    await (_database.delete(
      _database.categories,
    )..where((table) => table.id.equals(id))).go();
  }
}
