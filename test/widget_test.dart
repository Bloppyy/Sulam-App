// test/widget_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/src/app.dart'; // import the file that declares PineappleApp

void main() {
  testWidgets('App builds', (WidgetTester tester) async {
    await tester.pumpWidget(const PineappleApp());
    expect(find.byType(PineappleApp), findsOneWidget);
  });
}
