import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:skripsi/main.dart';

void main() {
  testWidgets('Check sensor cards exist', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp());

    await tester.pump(); // render

    expect(find.text('Suhu'), findsOneWidget);
    expect(find.text('Kelembaban'), findsOneWidget);
  });
}