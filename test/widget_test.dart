import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:judgy/main.dart';

void main() {
  testWidgets('App should show home screen with title', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the app shows the home screen with the correct title
    expect(find.text('Judgy Tools'), findsOneWidget);
    
    // Verify that we have some tool buttons
    expect(find.byType(Card), findsWidgets);
  });
}
