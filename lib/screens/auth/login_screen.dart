import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../app.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../home/main_shell.dart';
import '../profile/complete_profile_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isSubmitting) return;

    final scope = UniNestScope.of(context);
    setState(() => _isSubmitting = true);

    try {
      final credential = await scope.authService.signInWithEmailPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );
      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw FirebaseAuthException(
          code: 'missing-user',
          message: 'Failed to sign in. Please try again.',
        );
      }

      scope.authProvider.setAuthenticated(authMethod: 'email');
      final profile = await scope.firestoreUserService.fetchUserProfile(
        firebaseUser.uid,
      );

      if (profile != null) {
        scope.userProvider.setCurrentUser(profile);
      } else {
        scope.userProvider.setCurrentUser(
          scope.userProvider.currentUser.copyWith(
            id: firebaseUser.uid,
            email: firebaseUser.email ?? _emailController.text.trim(),
            isProfileCompleted: false,
          ),
        );
      }

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => profile?.isProfileCompleted == true
              ? const MainShell()
              : const CompleteProfileScreen(),
        ),
        (route) => false,
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message ?? 'Sign in failed.')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    if (_isSubmitting) return;

    final scope = UniNestScope.of(context);
    setState(() => _isSubmitting = true);

    try {
      final credential = await scope.authService.signInWithGoogle();
      if (credential == null) {
        return;
      }

      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw FirebaseAuthException(
          code: 'missing-user',
          message: 'Failed to sign in with Google.',
        );
      }

      scope.authProvider.setAuthenticated(authMethod: 'google');
      var profile = await scope.firestoreUserService.fetchUserProfile(
        firebaseUser.uid,
      );

      if (profile == null) {
        await scope.firestoreUserService.createUserDocument(
          uid: firebaseUser.uid,
          email: firebaseUser.email ?? '',
          name: firebaseUser.displayName ?? 'UniNest Student',
        );
        profile = await scope.firestoreUserService.fetchUserProfile(
          firebaseUser.uid,
        );
      }

      scope.userProvider.setCurrentUser(
        profile ??
            scope.userProvider.currentUser.copyWith(
              id: firebaseUser.uid,
              name: firebaseUser.displayName ?? 'UniNest Student',
              email: firebaseUser.email ?? '',
              isProfileCompleted: false,
            ),
      );

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => profile?.isProfileCompleted == true
              ? const MainShell()
              : const CompleteProfileScreen(),
        ),
        (route) => false,
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message ?? 'Google sign-in failed.')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text('Sign in with your UniNest account to continue.'),
                const SizedBox(height: 28),
                CustomTextField(
                  controller: _emailController,
                  label: 'Email',
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.email_outlined,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Email is required';
                    }
                    if (!value.contains('@')) {
                      return 'Enter a valid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _passwordController,
                  label: 'Password',
                  obscureText: true,
                  prefixIcon: Icons.lock_outline,
                  validator: (value) {
                    if (value == null || value.trim().length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {},
                    child: const Text('Forgot password?'),
                  ),
                ),
                const SizedBox(height: 12),
                CustomButton(
                  label: 'Sign in with Google',
                  icon: Icons.account_circle_outlined,
                  isPrimary: false,
                  onPressed: _isSubmitting ? null : _signInWithGoogle,
                ),
                const SizedBox(height: 12),
                CustomButton(
                  label: _isSubmitting ? 'Signing in...' : 'Sign In',
                  onPressed: _isSubmitting ? null : _submit,
                ),
                const SizedBox(height: 20),
                Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const RegisterScreen(),
                        ),
                      );
                    },
                    child: const Text('Need an account? Register'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
