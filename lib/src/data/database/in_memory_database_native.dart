import 'package:drift/native.dart';
import 'package:vendas_app/src/data/database/app_database.dart';

/// Banco em memória usado em testes e quando nenhuma conexão é informada.
AppDatabase createInMemoryDatabase() {
  return AppDatabase(executor: NativeDatabase.memory());
}
