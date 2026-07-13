import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:dplay_app/main.dart';

void main() {
  testWidgets('App renders without crash', (WidgetTester tester) async {
    await tester.pumpWidget(const DPlayApp());
    // La app debe renderizar sin errores
    await tester.pumpAndSettle();
    expect(find.text('DPlay'), findsOneWidget);
  });
}