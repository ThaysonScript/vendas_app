import 'package:vendas_app/src/data/datasources/local/database/app_database.dart';
import 'package:vendas_app/src/models/client_model.dart';
import 'client_local_datasource.dart';

class ClientDriftLocalDatasource implements ClientLocalDatasource {
  final AppDatabase _database;

  ClientDriftLocalDatasource(this._database);

  @override
  Future<List<ClientModel>> getAll() => _database.getAllClients();

  @override
  Future<void> add(ClientModel client) => _database.saveClient(client);

  @override
  Future<void> update(ClientModel client) => _database.saveClient(client);

  @override
  Future<void> delete(String id) => _database.deleteClient(id);
}
