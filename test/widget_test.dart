import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:co_mentor/main.dart';
import 'package:co_mentor/providers/auth_provider.dart';
import 'package:co_mentor/services/auth_service.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Setup dependencies
    final authService = AuthService(); // Ideally this should be mocked
    final authProvider = AuthProvider(authService);

    // Build our app and trigger a frame.
    await tester.pumpWidget(MyApp(authProvider: authProvider));

    // Verify that empty state starts (just to verify it builds)
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
