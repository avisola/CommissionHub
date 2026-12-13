import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:commission_hub/main.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/shared_preferences'),
          (call) async => call.method == 'getAll' ? <String, Object>{} : null,
        );
    await Supabase.initialize(
      url: 'http://localhost:54321',
      anonKey: 'test-publishable-key',
    );
  });

  testWidgets('CommissionHub opens the real sign-in screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CommissionHubApp());
    await tester.pumpAndSettle();
    expect(find.text('CommissionHub'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);
  });

  testWidgets(
    'talent demo opens the local marketplace and sends a chat message',
    (WidgetTester tester) async {
      await tester.pumpWidget(const CommissionHubApp());
      await tester.pumpAndSettle();

      final talentDemoButton = find.textContaining('Demo Talent 01');
      await tester.ensureVisible(talentDemoButton);
      await tester.pumpAndSettle();
      await tester.tap(talentDemoButton);
      await tester.pumpAndSettle();

      expect(find.textContaining('Sample workspace'), findsOneWidget);
      expect(find.textContaining('Open Commission Tasks'), findsOneWidget);

      await tester.tap(find.text('Messages'));
      await tester.pumpAndSettle();
      expect(find.text('Demo Client 01'), findsOneWidget);

      await tester.tap(find.text('Demo Client 01'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField).last,
        'Hello sample account',
      );
      await tester.tap(find.byIcon(Icons.send));
      await tester.pumpAndSettle();

      expect(find.text('Hello sample account'), findsOneWidget);
    },
  );

  testWidgets('client demo can review and accept a sample talent bid', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CommissionHubApp());
    await tester.pumpAndSettle();

    final clientDemoButton = find.textContaining('Demo Client 01');
    await tester.ensureVisible(clientDemoButton);
    await tester.pumpAndSettle();
    await tester.tap(clientDemoButton);
    await tester.pumpAndSettle();

    expect(find.text('Your posted gigs'), findsOneWidget);
    final bidButton = find.text('1 bids');
    await tester.ensureVisible(bidButton);
    await tester.pumpAndSettle();
    await tester.tap(bidButton);
    await tester.pumpAndSettle();

    expect(find.text('Incoming talent'), findsOneWidget);
    expect(find.text('Demo Talent 01'), findsOneWidget);
    await tester.tap(find.text('Demo Talent 01'));
    await tester.pumpAndSettle();
    expect(find.text('User profile'), findsOneWidget);
    expect(find.text('No reviews yet'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Accept talent'));
    await tester.pumpAndSettle();
    expect(find.text('End commission'), findsOneWidget);

    await tester.tap(find.text('End commission'));
    await tester.pumpAndSettle();
    expect(find.text('End this commission?'), findsOneWidget);
    await tester.tap(find.text('Yes, end commission'));
    await tester.pumpAndSettle();
    expect(find.text('Rate this commission'), findsOneWidget);
    await tester.tap(find.text('Post review'));
    await tester.pumpAndSettle();
    expect(find.text('Review submitted'), findsOneWidget);

    await tester.tap(find.text('Demo Talent 01'));
    await tester.pumpAndSettle();
    expect(find.text('5.0'), findsOneWidget);
    expect(find.textContaining('verified project reviews'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Demo Client 01'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Demo Client 01'), findsOneWidget);
  });
}
