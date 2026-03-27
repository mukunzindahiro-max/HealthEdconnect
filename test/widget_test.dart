import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:healthedconnectapp/main.dart';

void main() {
  testWidgets('App renders splash screen with branding', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: HealthEdConnectApp()),
    );

    expect(find.text('Health'), findsOneWidget);
    expect(find.text('Connect'), findsOneWidget);
    expect(find.text('Bridging Care And Technology'), findsOneWidget);
  });

  testWidgets('App uses correct MaterialApp configuration', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: HealthEdConnectApp()),
    );

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.title, 'HealthEdConnect');
    expect(materialApp.debugShowCheckedModeBanner, false);
  });

  testWidgets('App uses Material 3 theme', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: HealthEdConnectApp()),
    );

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.theme?.useMaterial3, true);
  });
}
