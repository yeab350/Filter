import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:csv_user_filter_app/main.dart';

void main() {
  testWidgets('App loads home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const CsvUserApp());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
