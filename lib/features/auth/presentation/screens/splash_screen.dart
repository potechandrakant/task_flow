import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/user_entity.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';
import '../../../tasks/presentation/screens/dashboard_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _minimumDurationTimer;
  bool _minimumDurationElapsed = false;
  bool _navigationHandled = false;

  @override
  void initState() {
    super.initState();
    _minimumDurationTimer = Timer(const Duration(milliseconds: 900), () {
      _minimumDurationElapsed = true;
      _routeWhenReady(ref.read(authStateProvider));
    });
  }

  @override
  void dispose() {
    _minimumDurationTimer?.cancel();
    super.dispose();
  }

  void _routeWhenReady(AsyncValue<UserEntity?> auth) {
    if (!mounted || !_minimumDurationElapsed || _navigationHandled) return;

    auth.when(
      data: (user) => _navigate(
        user == null ? const LoginScreen() : const DashboardScreen(),
      ),
      loading: () {},
      error: (_, _) => _navigate(const LoginScreen()),
    );
  }

  void _navigate(Widget screen) {
    if (!mounted || _navigationHandled) return;
    _navigationHandled = true;
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<UserEntity?>>(authStateProvider, (_, auth) {
      _routeWhenReady(auth);
    });

    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 38,
              backgroundColor: AppColors.primary,
              child: Icon(
                Icons.checklist_rounded,
                color: Colors.white,
                size: 44,
              ),
            ),
            SizedBox(height: 18),
            Text(
              AppStrings.appName,
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 8),
            Text(
              AppStrings.tagline,
              style: TextStyle(color: AppColors.secondaryText),
            ),
            SizedBox(height: 28),
            SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
          ],
        ),
      ),
    );
  }
}
