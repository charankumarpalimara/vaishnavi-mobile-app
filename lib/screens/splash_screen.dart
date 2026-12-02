import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/connectivity_provider.dart';
import 'main_navigation_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  Timer? _minTimer;
  bool _minSplashTimePassed = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    // Enable edge-to-edge transparent system UI
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _controller.forward();

    // Minimum branding display duration (2.2 seconds) before gating on connectivity
    _minTimer = Timer(const Duration(milliseconds: 2200), () {
      if (!mounted) return;
      _minSplashTimePassed = true;
      _checkAndNavigate();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage('assets/images/splash.png'), context);
  }

  /// Verifies connectivity: only navigates inside if internet is connected.
  /// If offline, it stops on the splash screen and waits.
  void _checkAndNavigate() {
    if (!mounted || _navigated) return;
    if (!_minSplashTimePassed) return;

    final connectivity = ref.read(connectivityProvider);
    if (connectivity.isOnline) {
      _navigateToHome();
    }
    // If offline: do NOT navigate! Stops on splash screen until internet is connected.
  }

  void _navigateToHome() {
    if (!mounted || _navigated) return;
    _navigated = true;
    _minTimer?.cancel();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (context, animation, secondaryAnimation) =>
            const MainNavigationScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _minTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Listen for connectivity changes: as soon as internet connects, navigate inside!
    ref.listen<ConnectivityState>(connectivityProvider, (previous, next) {
      if (next.isOnline && _minSplashTimePassed && !_navigated) {
        _navigateToHome();
      }
    });

    final connectivity = ref.watch(connectivityProvider);
    final isOffline = connectivity.isOffline;

    const topBgColor = Color(0xFFF4E1D8);
    const midBgColor = Color(0xFFF5E5DF);
    const bottomBgColor = Color(0xFFEBC7BF);

    return Scaffold(
      backgroundColor: topBgColor,
      body: GestureDetector(
        onTap: () {
          if (isOffline) {
            // If offline, check connectivity immediately when tapped
            ref.read(connectivityProvider.notifier).checkConnection();
          } else if (_minSplashTimePassed) {
            _navigateToHome();
          }
        },
        behavior: HitTestBehavior.opaque,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Seamless background gradient matching artwork tones
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [topBgColor, midBgColor, bottomBgColor],
                    stops: [0.0, 0.5, 1.0],
                  ),
                ),
              ),
            ),

            // 2. Full-bleed Edge-to-Edge Splash Artwork
            Positioned.fill(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Image.asset(
                  'assets/images/splash.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Text(
                        'Vaishnavi Beauty Services',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                          fontFamily: 'serif',
                          color: Color(0xFF581C3C),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // 3. Loader below the splash image (spins continuously while checking/waiting)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).padding.bottom + 52,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 30,
                        height: 30,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.6,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Color(0xFF581C3C)),
                          backgroundColor: Color(0x33C5A880),
                        ),
                      ),
                      if (isOffline) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFFFECDD3),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.wifi_off_rounded,
                                size: 14,
                                color: Color(0xFFE11D48),
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Waiting for internet connection...',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF881337),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
