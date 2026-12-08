import 'package:drift/drift.dart';
import 'package:vendas_app/src/data/database/app_database.dart';
import 'package:vendas_app/src/models/client_model.dart';
import 'client_local_datasource.dart';

class ClientDriftLocalDatasource implements ClientLocalDatasource {
  final AppDatabase _database;

  ClientDriftLocalDatasource(this._database);

  @override
  Future<List<ClientModel>> getAll() async {
    final rows = await _database.select(_database.clients).get();
    return rows
        .map(
          (row) => ClientModel(
            id: row.id,
            name: row.name,
            email: row.email,
            phone: row.phone,
          ),
        )
        .toList();
  }

  @override
  Future<void> add(ClientModel client) async {
    await _database
        .into(_database.clients)
        .insert(
          ClientsCompanion.insert(
            id: client.id,
            name: client.name,
            email: client.email,
            phone: client.phone,
          ),
        );
  }

  @override
  Future<void> update(ClientModel client) async {
    await (_database.update(
      _database.clients,
    )..where((table) => table.id.equals(client.id))).write(
      ClientsCompanion(
        name: Value(client.name),
        email: Value(client.email),
        phone: Value(client.phone),
      ),
    );
  }

  @override
  Future<void> delete(String id) async {
    await (_database.delete(
      _database.clients,
    )..where((table) => table.id.equals(id))).go();
  }
}
