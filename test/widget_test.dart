// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:speedy_serve_bus_booking/main.dart';

void main() {
  testWidgets('shows the splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const WeeBusApp());

    expect(find.text('Wee'), findsOneWidget);
    expect(find.text('BUS'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
  });
}
