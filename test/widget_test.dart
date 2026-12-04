import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker/main.dart';

void main() {
  testWidgets('Paisio app loads smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const PaisioApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
