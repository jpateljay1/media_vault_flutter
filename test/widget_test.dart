import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:media_vault/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MediaVaultApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
