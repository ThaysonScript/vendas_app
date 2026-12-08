import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:vendas_app/src/data/datasources/local/category/category_drift_local_datasource.dart';
import 'package:vendas_app/src/data/datasources/local/client/client_drift_local_datasource.dart';
import 'package:vendas_app/src/data/datasources/local/database/app_database.dart';
import 'package:vendas_app/src/data/datasources/local/order/order_drift_local_datasource.dart';
import 'package:vendas_app/src/data/datasources/local/product/product_drift_local_datasource.dart';
import 'package:vendas_app/src/data/repositories/category/category_repository_impl.dart';
import 'package:vendas_app/src/data/repositories/client/client_repository_impl.dart';
import 'package:vendas_app/src/data/repositories/order/order_repository_impl.dart';
import 'package:vendas_app/src/data/repositories/product/product_repository_impl.dart';
import 'package:vendas_app/src/features/cart/cart_viewmodel.dart';
import 'package:vendas_app/src/features/category/category_viewmodel.dart';
import 'package:vendas_app/src/features/client/client_viewmodel.dart';
import 'package:vendas_app/src/features/order/order_viewmodel.dart';
import 'package:vendas_app/src/features/product/product_viewmodel.dart';
import 'package:vendas_app/src/features/settings/settings_viewmodel.dart';

List<SingleChildWidget> appProviders(AppDatabase database) {
  // Inicialização de DataSources persistentes (SQLite via Drift)
  final clientDatasource = ClientDriftLocalDatasource(database);
  final productDatasource = ProductDriftLocalDatasource(database);
  final orderDatasource = OrderDriftLocalDatasource(database);
  final categoryDatasource = CategoryDriftLocalDatasource(database);

  // Inicialização de Repositories
  final clientRepository = ClientRepositoryImpl(clientDatasource);
  final productRepository = ProductRepositoryImpl(productDatasource);
  final orderRepository = OrderRepositoryImpl(orderDatasource);
  final categoryRepository = CategoryRepositoryImpl(categoryDatasource);

  return [
    Provider<AppDatabase>.value(value: database),
    ChangeNotifierProvider(
      create: (_) => ClientViewModel(clientRepository)..loadClients(),
    ),
    ChangeNotifierProvider(
      create: (_) => CategoryViewModel(categoryRepository)..loadCategories(),
    ),
    ChangeNotifierProvider(
      create: (_) => ProductViewModel(productRepository)..loadProducts(),
    ),
    ChangeNotifierProvider(
      create: (_) => OrderViewModel(orderRepository)..loadOrders(),
    ),
    ChangeNotifierProvider(
      create: (_) => CartViewModel(orderRepository),
    ),
    ChangeNotifierProvider(
      create: (_) => SettingsViewModel(),
    ),
  ];
}
