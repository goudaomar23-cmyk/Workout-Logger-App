import 'package:flutter_test/flutter_test.dart';
import 'package:workout_logger_app/main.dart';

void main() {
  testWidgets('HEAVIER app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const HeavierApp());
    expect(find.text('HEAVIER'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
  });
}
