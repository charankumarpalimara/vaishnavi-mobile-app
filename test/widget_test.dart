import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaishnavi_beauty/main.dart';
import 'package:vaishnavi_beauty/screens/splash_screen.dart';

void main() {
  group('Vaishnavi Beauty Mobile App Test Suite', () {
    testWidgets('1. Splash screen boots and auto-transitions to Home screen', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const VaishnaviBeautyApp());

      // 1. Verify Splash Screen is initially mounted
      expect(find.byType(SplashScreen), findsOneWidget);

      // 2. Fast-forward through splash timer (2.8s) + fade transition (600ms)
      await tester.pump(const Duration(milliseconds: 2900));
      await tester.pumpAndSettle();

      // 3. Verify App Header & User Avatar Identity
      expect(find.text('Guest User'), findsOneWidget);
      expect(find.text('Bahadurpally & Within 15 KM'), findsOneWidget);

      // 4. Verify 4 Core Navigation Tabs
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Services'), findsOneWidget);
      expect(find.text('Bookings'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
    });

    testWidgets('2. Hero carousel renders Banner 1 and swipes to Banner 2', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const VaishnaviBeautyApp());
      // Fast-forward through splash timer (2.8s) + fade transition (600ms)
      await tester.pump(const Duration(milliseconds: 2900));
      await tester.pumpAndSettle();

      // Verify Hero PageView is present
      expect(find.byType(PageView), findsOneWidget);

      // Verify Hero Banner 1 image is present
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName ==
                  'assets/images/hero_glow_offer.png',
        ),
        findsOneWidget,
      );

      // Swipe to Hero Banner 2
      await tester.fling(find.byType(PageView), const Offset(-600, 0), 1000);
      await tester.pump(const Duration(milliseconds: 600));

      // Verify Hero Banner 2 image is present
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName ==
                  'assets/images/hero_spa_relax.png',
        ),
        findsOneWidget,
      );
    });

    testWidgets('3. Bottom navigation bar switches across all screens', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const VaishnaviBeautyApp());
      // Skip splash instantly
      await tester.tap(find.byType(GestureDetector).first);
      await tester.pumpAndSettle();

      // Tap Services tab
      await tester.tap(find.text('Services'));
      await tester.pumpAndSettle();
      expect(find.text('Services & Pricing'), findsOneWidget);

      // Tap Bookings tab
      await tester.tap(find.text('Bookings'));
      await tester.pumpAndSettle();
      expect(find.text('Appointments'), findsOneWidget);

      // Tap Profile tab (unauthenticated -> renders Client Sign In)
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Client Sign In'), findsOneWidget);
      expect(find.text('Quick Demo Sign In (Priya Sharma)'), findsOneWidget);

      // Perform quick demo client sign-in
      await tester.tap(find.text('Quick Demo Sign In (Priya Sharma)'));
      await tester.pumpAndSettle();

      // Now authenticated -> renders User Profile Screen
      expect(find.text('My Profile'), findsOneWidget);
      expect(find.text('Saved Doorstep & Beauty Notes'), findsOneWidget);

      // Tap Home tab back
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.text('Priya Sharma'), findsOneWidget);
    });
  });
}
