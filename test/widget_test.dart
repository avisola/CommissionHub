import 'package:flutter_test/flutter_test.dart';
import 'package:commission_hub/main.dart';

void main() {
  testWidgets('CommissionHub smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const CommissionHubApp());
    expect(find.text('Marketplace'), findsOneWidget);
  });
}
