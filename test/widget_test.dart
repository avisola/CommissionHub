import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:commission_hub/main.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/shared_preferences'),
      (call) async => call.method == 'getAll' ? <String, Object>{} : null,
    );
    await Supabase.initialize(
      url: 'http://localhost:54321',
      anonKey: 'test-publishable-key',
    );
  });

  testWidgets('CommissionHub opens the real sign-in screen', (WidgetTester tester) async {
    await tester.pumpWidget(const CommissionHubApp());
    await tester.pumpAndSettle();
    expect(find.text('CommissionHub'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);
  });
}
