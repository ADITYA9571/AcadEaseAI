// This is a basic Flutter widget test.
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/main.dart';

void main() {
  testWidgets('ResearchGap dashboard displays three modules',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ResearchGapApp());

    expect(find.text('Smart Paper Reader'), findsWidgets);
    expect(find.text('AI Text Humanizer'), findsWidgets);
    expect(find.text('Future Work Generator'), findsWidgets);
  });
}
