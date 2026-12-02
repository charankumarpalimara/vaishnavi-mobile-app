import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'services/auth_service.dart';
import 'widgets/network_banner_overlay.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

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
}

class VaishnaviBeautyApp extends StatelessWidget {
  const VaishnaviBeautyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vaishnavi Beauty',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
      builder: (context, child) {
        return NetworkBannerOverlay(child: child ?? const SizedBox());
      },
    );
  }
}
