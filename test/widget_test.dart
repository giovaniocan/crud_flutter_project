import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crud_flutter_project/main.dart';

void main() {
  testWidgets('app carrega tela inicial', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    expect(find.text('CRUD de Produtos'), findsAtLeastNWidgets(1));
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}
