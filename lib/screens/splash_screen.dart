import 'package:flutter/material.dart';

import '../core/routing.dart';
import '../core/supabase_service.dart';
import 'welcome_screen.dart';

/// Shaashadda furitaanka: background madow + logo-ga dugsiga.
/// Haddii session jiro, si toos ah ayuu u gelayaa home-ka doorka.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loader = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..forward();

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final minWait = Future<void>.delayed(const Duration(milliseconds: 2000));
    Widget next = const WelcomeScreen();
    try {
      if (db.auth.currentSession != null) {
        final p = await AuthService.currentProfile();
        if (p != null && p.isActive) next = homeFor(p);
      }
    } catch (_) {
      // internet la'aan: tag Welcome
    }
    await minWait;
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, __, ___) => next,
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _loader.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: Image.asset(
              'assets/icon/logo.png',
              width: 170,
              filterQuality: FilterQuality.high,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 64,
            child: FadeTransition(
              opacity: _loader,
              child: const Center(
                child: SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: Colors.white54,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
