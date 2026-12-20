import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'services/auth_service.dart';
import 'services/push_notification_service.dart';
import 'widgets/network_banner_overlay.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase (requires google-services.json / GoogleService-Info.plist or firebase_options.dart)
  try {
    await Firebase.initializeApp();
    await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);
  } catch (e) {
    debugPrint('Firebase initialization skipped: $e');
  }

  // Load saved user from local storage
  await AuthService.instance.init();

  // Set status bar styling
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const ProviderScope(child: VaishnaviBeautyApp()));

  // Initialize FCM push notifications after first frame so startup never blocks
  if (Firebase.apps.isNotEmpty) {
    PushNotificationService.instance.init();
  }
}

class VaishnaviBeautyApp extends StatelessWidget {
  const VaishnaviBeautyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vaishnavi Beauty',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: PushNotificationService.scaffoldMessengerKey,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
      builder: (context, child) {
        return NetworkBannerOverlay(child: child ?? const SizedBox());
      },
    );
  }
}

// dart pub global activate flutterfire_cli
// flutterfire configure --project=vaishnavi-beauty-services
