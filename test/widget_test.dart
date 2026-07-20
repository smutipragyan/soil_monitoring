import 'package:flutter_test/flutter_test.dart';
import 'package:agrosphere/main.dart';

void main() {
  testWidgets('AgroSphere app starts with dashboard shell', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AgroSphereApp());
    await tester.pump();

    if (find.text('Skip').evaluate().isNotEmpty) {
      await tester.tap(find.text('Skip'));
      await tester.pump(const Duration(milliseconds: 250));
    }

    expect(find.text('AgroSphere'), findsWidgets);
    expect(find.text('Home'), findsOneWidget);
    expect(find.byTooltip('Menu'), findsOneWidget);

    await tester.tap(find.byTooltip('Menu'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Bluetooth'), findsOneWidget);
    expect(find.text('Theme'), findsOneWidget);

    await tester.tap(find.text('Theme'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('System default'), findsOneWidget);
    expect(find.text('Light'), findsWidgets);
    expect(find.text('Dark'), findsOneWidget);
  });
}
