// Basic Flutter widget test for Merckz Print System.

import 'package:flutter_test/flutter_test.dart';
import 'package:merckzprintsystem/main.dart';

void main() {
  testWidgets('App shows login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MerckzPrintApp());
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Merckz Print System'), findsOneWidget);
  });
}
