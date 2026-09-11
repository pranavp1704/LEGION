import 'package:flutter_test/flutter_test.dart';
import 'package:legion_app/main.dart';

void main() {
  testWidgets('LegionApp smoke test - verifies review screen loads', (WidgetTester tester) async {
    // Build our app and trigger frames until all timers settle.
    await tester.pumpWidget(const LegionApp());
    await tester.pumpAndSettle();

    // Verify that AppBar title appears
    expect(find.text('Verification & Findings'), findsOneWidget);
  });
}
