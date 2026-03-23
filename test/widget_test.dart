import 'package:flutter_test/flutter_test.dart';

import 'package:healthedconnectapp/main.dart';


void main() {
  testWidgets('App launches smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const HealthEdConnectApp());
    expect(find.text('Welcome To'), findsOneWidget);
    expect(find.text('HeathedConnect'), findsOneWidget);
  });
}
