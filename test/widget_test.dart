import 'package:flutter/material.dart';
import 'package:flutter_application_1/acleda_bank/acleda_app.dart';
import 'package:flutter_application_1/acleda_bank/widgets/acleda_painters.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps frames cleanly while ambient sky/avatar motion tickers run at 60fps.
Future<void> settleFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 450));
  await tester.pump(const Duration(milliseconds: 250));
}

void main() {
  testWidgets('ACLEDA Sky Super-App animated orbital layout and flows work', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const AcledaBankApp());
    await settleFrames(tester);

    // 1. Verify the animated Sky Super-App Hero screen & picture-man ring
    expect(find.text('SOPANHA'), findsOneWidget);
    expect(find.byType(AcledaSkyBackdrop), findsWidgets);
    expect(find.byType(CenterOrbitalAvatarRing), findsOneWidget);
    expect(find.text('Mobile Top-up'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Toanchet'), findsOneWidget);
    expect(find.text('Payment'), findsOneWidget);
    expect(find.text('Pay-Me'), findsOneWidget);
    expect(find.text('Transfer'), findsOneWidget);
    expect(find.byTooltip('Favorites'), findsOneWidget);
    expect(find.byTooltip('Home'), findsOneWidget);
    expect(find.byTooltip('Notifications'), findsWidgets);
    expect(find.byTooltip('Menu'), findsOneWidget);

    // Tap the center picture-man to cycle expressive emotion & trigger burst
    await tester.tap(find.byType(CenterOrbitalAvatarRing));
    await settleFrames(tester);
    expect(find.text('Cheerful'), findsOneWidget);

    await tester.tap(find.byType(CenterOrbitalAvatarRing));
    await settleFrames(tester);
    expect(find.text('Warm Heart'), findsOneWidget);

    // 2. Swipe right (drag towards right) to Page 0 (Balances & Recent Transactions)
    await tester.drag(find.byType(PageView), const Offset(350, 0));
    await settleFrames(tester);
    expect(find.text('Total Balances'), findsOneWidget);
    expect(find.text('750,345,000'), findsOneWidget);
    expect(find.text('15,000.56'), findsOneWidget);

    // Toggle balance visibility
    await tester.tap(find.byIcon(Icons.visibility_off_outlined));
    await settleFrames(tester);
    expect(find.text('750,345,000'), findsNothing);
    expect(find.text('•••,•••,•••'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await settleFrames(tester);
    expect(find.text('15,000.56'), findsOneWidget);

    // Swipe back to Page 1 (Orbital Hero)
    await tester.drag(find.byType(PageView), const Offset(-350, 0));
    await settleFrames(tester);
    expect(find.text('Mobile Top-up'), findsOneWidget);

    // 3. Open Mobile Top-up from orbital node and perform a $5.00 top-up
    await tester.tap(find.text('Mobile Top-up'));
    await settleFrames(tester);
    await tester.tap(find.text('Top Up \$5.00'));
    await settleFrames(tester);
    expect(find.text('Top-up Completed'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await settleFrames(tester);

    // Verify USD balance updated to 14,995.56 via Account orbital node
    await tester.tap(find.text('Account'));
    await settleFrames(tester);
    expect(find.text('\$14,995.56'), findsOneWidget);
    await tester.pageBack();
    await settleFrames(tester);

    // 4. Open Toanchet Hub -> Cambodia Market -> Product Detail
    await tester.tap(find.text('Toanchet'));
    await settleFrames(tester);
    expect(find.text('ACLEDA Toanchet Ecosystem'), findsOneWidget);
    await tester.tap(find.text('Cambodia Market'));
    await settleFrames(tester);
    expect(find.text('Kampot Organic Black Pepper'), findsOneWidget);
    await tester.tap(find.text('Kampot Organic Black Pepper'));
    await settleFrames(tester);
    expect(find.text('Description'), findsOneWidget);
    await tester.pageBack();
    await settleFrames(tester);
    await tester.pageBack();
    await settleFrames(tester);
    await tester.pageBack();
    await settleFrames(tester);

    // 5. Switch floating glass dock tabs: Favorites -> Notifications -> Menu (AI Assistant)
    await tester.tap(find.byTooltip('Favorites'));
    await settleFrames(tester);
    expect(find.text('Dara Chan'), findsOneWidget);

    await tester.tap(find.byTooltip('Notifications').last);
    await settleFrames(tester);
    expect(find.text('Mark all read'), findsOneWidget);

    await tester.tap(find.byTooltip('Menu'));
    await settleFrames(tester);
    expect(find.text('ACLEDA Smart Assistant'), findsOneWidget);

    // Test AI assistant quick chip
    await tester.tap(find.text('My balances'));
    await settleFrames(tester);
    expect(find.textContaining('14,995.56'), findsOneWidget);

    // 6. Open Settings & switch Dark -> Light theme
    await tester.scrollUntilVisible(
      find.text('All Settings & Security'),
      200,
      scrollable: find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ).first,
    );
    await settleFrames(tester);
    await tester.tap(find.text('All Settings & Security'));
    await settleFrames(tester);

    MaterialApp appWidget() => tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(appWidget().themeMode, ThemeMode.dark);
    await tester.tap(find.text('Light'));
    await settleFrames(tester);
    expect(appWidget().themeMode, ThemeMode.light);

    // 7. Log out -> PIN Login Screen -> unlock with demo PIN 123456
    await tester.scrollUntilVisible(
      find.text('Log Out'),
      200,
      scrollable: find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ).first,
    );
    await tester.ensureVisible(find.text('Log Out'));
    await settleFrames(tester);
    await tester.tap(find.text('Log Out'));
    await settleFrames(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Log out'));
    await settleFrames(tester);

    expect(find.text('Welcome back, SOPANHA'), findsOneWidget);
    for (final digit in ['1', '2', '3', '4', '5', '6']) {
      await tester.tap(find.text(digit));
      await tester.pump();
    }
    await settleFrames(tester);
    expect(find.text('Mobile Top-up'), findsOneWidget);
  });

  testWidgets('ACLEDA Bank stays centered in phone frame on wide desktop screens', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const AcledaBankApp());
    await settleFrames(tester);

    final scaffoldBox = tester.getRect(find.byType(Scaffold).first);
    expect(scaffoldBox.width, closeTo(412, 4));
    expect(find.text('SOPANHA'), findsOneWidget);
    expect(find.text('Mobile Top-up'), findsOneWidget);
    expect(find.text('Toanchet'), findsOneWidget);
  });
}
