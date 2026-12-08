import 'package:drift_flutter/drift_flutter.dart';
import 'package:vendas_app/src/data/database/app_database.dart';

/// Fallback para web quando nenhuma conexão é informada.
AppDatabase createInMemoryDatabase() {
  return AppDatabase(
    executor: driftDatabase(name: 'vendas_app_memory'),
  );
}
