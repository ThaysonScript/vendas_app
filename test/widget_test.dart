import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendas_app/src/app.dart';
import 'package:vendas_app/src/data/datasources/local/database/app_database.dart';
import 'package:vendas_app/src/features/home/home_page.dart';

void main() {
  testWidgets('App initialization test', (WidgetTester tester) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    await database.seedIfNeeded();
    addTearDown(database.close);

    // Build our app and trigger a frame.
    await tester.pumpWidget(App(database: database));
    await tester.pump();

    // Verify that the home page is shown.
    expect(find.byType(HomePage), findsOneWidget);
  });
}
