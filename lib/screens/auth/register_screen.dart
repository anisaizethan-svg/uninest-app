import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../app.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../home/main_shell.dart';
import '../profile/complete_profile_screen.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _universityController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _universityController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isSubmitting) return;

    final scope = UniNestScope.of(context);
    setState(() => _isSubmitting = true);

    try {
      final credential = await scope.authService.registerWithEmailPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );
      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw FirebaseAuthException(
          code: 'missing-user',
          message: 'Failed to create the user account.',
        );
      }

      await scope.firestoreUserService.createUserDocument(
        uid: firebaseUser.uid,
        email: _emailController.text.trim(),
        name: _nameController.text.trim(),
        university: _universityController.text.trim(),
      );

      scope.authProvider.setAuthenticated(authMethod: 'email');
      scope.userProvider.setCurrentUser(
        scope.userProvider.currentUser.copyWith(
          id: firebaseUser.uid,
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          university: _universityController.text.trim(),
          isProfileCompleted: false,
        ),
      );

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const CompleteProfileScreen()),
        (route) => false,
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message ?? 'Registration failed.')),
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
                  'Create account',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Register with email and we will take you straight to profile setup.',
                ),
                const SizedBox(height: 28),
                CustomTextField(
                  controller: _nameController,
                  label: 'Full name',
                  prefixIcon: Icons.person_outline,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Name is required'
                      : null,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _emailController,
                  label: 'Email',
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.email_outlined,
                  validator: (value) => value == null || !value.contains('@')
                      ? 'Enter a valid email'
                      : null,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _passwordController,
                  label: 'Password',
                  obscureText: true,
                  prefixIcon: Icons.lock_outline,
                  validator: (value) => value == null || value.trim().length < 6
                      ? 'Password must be at least 6 characters'
                      : null,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _universityController,
                  label: 'University',
                  prefixIcon: Icons.school_outlined,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'University is required'
                      : null,
                ),
                const SizedBox(height: 20),
                CustomButton(
                  label: 'Sign in with Google',
                  icon: Icons.account_circle_outlined,
                  isPrimary: false,
                  onPressed: _isSubmitting ? null : _signInWithGoogle,
                ),
                const SizedBox(height: 12),
                CustomButton(
                  label: _isSubmitting ? 'Creating account...' : 'Sign Up',
                  onPressed: _isSubmitting ? null : _submit,
                ),
                const SizedBox(height: 16),
                Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },
                    child: const Text('Already have an account? Sign in'),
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
