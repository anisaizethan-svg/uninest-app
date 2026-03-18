import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/constants/app_constants.dart';
import '../home/main_shell.dart';
import '../profile/complete_profile_screen.dart';
import '../welcome/welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await Future<void>.delayed(AppConstants.splashDelay);
    if (!mounted) return;

    final scope = UniNestScope.of(context);
    final firebaseUser = scope.authService.currentUser;

    if (firebaseUser != null) {
      final authMethod =
          firebaseUser.providerData.any(
            (provider) => provider.providerId == 'google.com',
          )
          ? 'google'
          : 'email';
      scope.authProvider.setAuthenticated(authMethod: authMethod);

      final profile = await scope.firestoreUserService.fetchUserProfile(
        firebaseUser.uid,
      );

      if (profile != null) {
        scope.userProvider.setCurrentUser(profile);
      } else {
        scope.userProvider.setCurrentUser(
          scope.userProvider.currentUser.copyWith(
            id: firebaseUser.uid,
            email: firebaseUser.email ?? '',
            isProfileCompleted: false,
          ),
        );
      }

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => profile?.isProfileCompleted == true
              ? const MainShell()
              : const CompleteProfileScreen(),
        ),
      );
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => scope.authProvider.isGuest
            ? const MainShell()
            : const WelcomeScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Theme.of(context).colorScheme.primary,
              const Color(0xFF5DB7A4),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.apartment_rounded,
                  size: 54,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                AppConstants.appName,
                style: Theme.of(
                  context,
                ).textTheme.headlineLarge?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                'Student housing made simple',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
