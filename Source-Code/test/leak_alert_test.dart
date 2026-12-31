import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/screens/leak_alert_shell.dart';

void main() {
  testWidgets('LeakAlertApp renders responsive navigation', (tester) async {
    await tester.pumpWidget(const LeakAlertApp());
    expect(find.text('LeakAlert'), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Alerts'), findsOneWidget);
    expect(find.text('Report'), findsOneWidget);
  });
}
