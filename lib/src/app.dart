import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'application/theme/app_theme.dart';
import 'data/database/app_database.dart';
import 'data/database/in_memory_database.dart';
import 'dependencies.dart';
import 'features/cart/cart_page.dart';
import 'features/category/category_list_page.dart';
import 'features/client/client_form_page.dart';
import 'features/client/client_list_page.dart';
import 'features/home/home_page.dart';
import 'features/order/order_detail_page.dart';
import 'features/order/order_list_page.dart';
import 'features/product/product_form_page.dart';
import 'features/product/product_list_page.dart';
import 'features/theme/theme_viewmodel.dart';

class App extends StatefulWidget {
  final AppDatabase? database;

  const App({super.key, this.database});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final AppDatabase _database =
      widget.database ?? createInMemoryDatabase();
  late final _providers = appProviders(_database);

  @override
  void dispose() {
    // Somente fecha o banco quando ele foi criado internamente.
    if (widget.database == null) {
      unawaited(_database.close());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: _providers,
      child: Consumer<ThemeViewModel>(
        builder: (context, themeViewModel, child) {
          return MaterialApp(
            title: 'Vendas App',
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeViewModel.themeMode,
            debugShowCheckedModeBanner: false,
            initialRoute: '/',
            routes: {
              '/': (context) => const HomePage(),
              '/clients': (context) => const ClientListPage(),
              '/clients/form': (context) => const ClientFormPage(),
              '/products': (context) => const ProductListPage(),
              '/products/form': (context) => const ProductFormPage(),
              '/categories': (context) => const CategoryListPage(),
              '/orders': (context) => const OrderListPage(),
              '/orders/detail': (context) => const OrderDetailPage(),
              '/cart': (context) => const CartPage(),
            },
          );
        },
      ),
    );
  }
}
