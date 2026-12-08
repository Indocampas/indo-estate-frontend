import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/app_strings.dart';
import '../../../app/router/app_router.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/utils/app_session_store.dart';
import '../../authentication/data/auth_repository.dart';
import '../../../core/widgets/app_logo.dart';
import '../../role_switcher/data/app_mode_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _timer = Timer(const Duration(milliseconds: 1800), _restoreSession);
  }

  Future<void> _restoreSession() async {
    final tokenIsValid = await AuthSessionStore.hasValidToken();
    if (!tokenIsValid) {
      await AuthSessionStore.clear();
      await AppSessionStore.clear();
      if (!mounted) return;
      ref.read(authProvider.notifier).continueAsGuest();
      context.go(AppRoutes.login);
      return;
    }

    final saved = await AppSessionStore.restore();
    if (!mounted) return;

    if (saved == null || saved['guest'] == true) {
      await AuthSessionStore.clear();
      await AppSessionStore.clear();
      if (!mounted) return;
      ref.read(authProvider.notifier).continueAsGuest();
      context.go(AppRoutes.login);
      return;
    }

    ref.read(authProvider.notifier).signIn(
      mobile: (saved['mobile'] as String?) ?? '',
      name: saved['name'] as String?,
      email: saved['email'] as String?,
      role: ((saved['role'] as String?) ?? 'buyer').toUpperCase(),
    );

    final role = saved['role'] as String?;
    if (role == null) {
      context.go(AppRoutes.roleSelection);
      return;
    }
    final mode = role.toLowerCase() == 'seller' ? AppMode.seller : AppMode.buyer;
    ref.read(appModeProvider.notifier).setMode(mode);
    context.go(
        mode == AppMode.seller ? AppRoutes.sellerHome : AppRoutes.buyerHome);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/agricultural_land.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  Container(color: const Color(0xFF0F6B22))),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xE60F6B22),
                  Color(0x990F6B22),
                  Color(0xCC0A3D14),
                ],
              ),
            ),
          ),
          SafeArea(
            child: FadeTransition(
              opacity: _fade,
              child: const Column(
                children: [
                  Spacer(flex: 3),
                  AppLogo(size: 92, onDark: true, showTagline: true),
                  Spacer(flex: 4),
                  Text(
                    AppStrings.splashTagline,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      letterSpacing: .6,
                    ),
                  ),
                  SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _Dot(active: true),
                      _Dot(),
                      _Dot(),
                    ],
                  ),
                  SizedBox(height: 36),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({this.active = false});

  final bool active;

  @override
  Widget build(BuildContext context) => Container(
    width: 9,
    height: 9,
    margin: const EdgeInsets.symmetric(horizontal: 4),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: active ? Colors.white : Colors.white38,
    ),
  );
}
