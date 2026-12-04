import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weather_app/main.dart';

void main() {
  testWidgets('Weather app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MaterialApp(home: WeatherScreen()));

    // Verify that the title and search input exist.
    expect(find.text('Weather App'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });
}
