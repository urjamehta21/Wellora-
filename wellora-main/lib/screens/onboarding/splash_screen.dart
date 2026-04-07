import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/app_state.dart';
import '../../utils/theme.dart';
import '../../widgets/widgets.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _fade  = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _scale = Tween(begin: 0.8, end: 1.0).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack));
    _ctrl.forward();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    final state = context.read<AppState>();
    // wait for firebase to respond
    int waited = 0;
    while (state.status == AuthStatus.initial && waited < 10) {
      await Future.delayed(const Duration(milliseconds: 200));
      waited++;
    }
    if (!mounted) return;
    if (!state.isLoggedIn) {
      Navigator.pushReplacementNamed(context, '/login');
    } else {
      final u = state.user;
      if (u == null || !u.profileComplete) {
        Navigator.pushReplacementNamed(context, '/profile-setup');
      } else if (!u.goalSetup) {
        Navigator.pushReplacementNamed(context, '/goal-setup');
      } else {
        Navigator.pushReplacementNamed(context, '/main');
      }
    }
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: FadeTransition(opacity: _fade,
          child: ScaleTransition(scale: _scale,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              // Logo
              Container(
                width: 120, height: 120,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Color(0xFF8BC34A), WColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 60),
              ),
              const SizedBox(height: 20),
              Text('Wellora',
                  style: WText.h1(color: WColors.primary).copyWith(
                      fontSize: 40, fontWeight: FontWeight.w700, letterSpacing: -1)),
              const SizedBox(height: 8),
              Text('Your wellness journey starts here',
                  style: WText.small(color: WColors.n500)),
            ]),
          ),
        ),
      ),
    );
  }
}
