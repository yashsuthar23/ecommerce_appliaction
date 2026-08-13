import 'package:emart/View/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App loads successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // App should load without errors.
    expect(find.byType(MyApp), findsOneWidget);
  });
}