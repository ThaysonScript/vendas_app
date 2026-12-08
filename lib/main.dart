import 'package:flutter/material.dart';
import 'src/app.dart';
import 'src/data/database/app_database.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(App(database: AppDatabase()));
}
