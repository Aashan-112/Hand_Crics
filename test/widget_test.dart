// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wicketwhiz_flutter/main.dart';

void main() {
  testWidgets('WicketWhiz app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const WicketWhizApp());
    
    // Just pump once to render the initial frame
    await tester.pump();

    // Verify that the app starts and renders without crashing
    // Check for scaffold which should be present in home screen
    expect(find.byType(Scaffold), findsAtLeastNWidgets(1));
  });
}
