import 'package:flutter/material.dart';
import 'src/app.dart';
import 'src/data/datasources/local/database/app_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = AppDatabase();
  await database.seedIfNeeded();

  runApp(App(database: database));
}
