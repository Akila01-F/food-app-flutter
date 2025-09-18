import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_food/main.dart';
import 'package:flutter_food/providers/theme_provider.dart';

void main() {
  testWidgets('Cafe Sen app loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    final themeProvider = ThemeProvider();
    await themeProvider.initializeTheme();

    await tester.pumpWidget(CafeSenApp(themeProvider: themeProvider));

    // Verify that our app starts correctly
    expect(find.text('Cafe Sen'), findsOneWidget);
  });
}
