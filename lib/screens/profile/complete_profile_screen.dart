import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../home/main_shell.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _bioController;
  late final TextEditingController _universityController;
  late final TextEditingController _preferredLocationController;
  late final TextEditingController _budgetMinController;
  late final TextEditingController _budgetMaxController;
  late final TextEditingController _roommatePreferenceController;
  bool _isSubmitting = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _bioController = TextEditingController();
    _universityController = TextEditingController();
    _preferredLocationController = TextEditingController();
    _budgetMinController = TextEditingController();
    _budgetMaxController = TextEditingController();
    _roommatePreferenceController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInitialized) return;
    final user = UniNestScope.of(context).userProvider.currentUser;
    _nameController.text = user.name;
    _bioController.text = user.bio;
    _universityController.text = user.university;
    _preferredLocationController.text = user.preferredLocation;
    _budgetMinController.text = user.budgetMin == 0 ? '' : '${user.budgetMin}';
    _budgetMaxController.text = user.budgetMax == 0 ? '' : '${user.budgetMax}';
    _roommatePreferenceController.text = user.roommatePreference;
    _isInitialized = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _universityController.dispose();
    _preferredLocationController.dispose();
    _budgetMinController.dispose();
    _budgetMaxController.dispose();
    _roommatePreferenceController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate() || _isSubmitting) return;

    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your session expired. Please sign in again.'),
        ),
      );
      return;
    }

    final scope = UniNestScope.of(context);
    setState(() => _isSubmitting = true);

    try {
      await scope.firestoreUserService.completeProfile(
        uid: firebaseUser.uid,
        email: firebaseUser.email ?? scope.userProvider.currentUser.email,
        name: _nameController.text.trim(),
        bio: _bioController.text.trim(),
        university: _universityController.text.trim(),
        preferredLocation: _preferredLocationController.text.trim(),
        budgetMin: int.parse(_budgetMinController.text.trim()),
        budgetMax: int.parse(_budgetMaxController.text.trim()),
        roommatePreference: _roommatePreferenceController.text.trim(),
        isVerified: scope.userProvider.currentUser.isVerified,
      );

      final refreshedUser = await scope.firestoreUserService.fetchUserProfile(
        firebaseUser.uid,
      );
      if (refreshedUser != null && mounted) {
        scope.userProvider.setCurrentUser(refreshedUser);
      }

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainShell()),
        (route) => false,
      );
    } on FirebaseException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message ?? 'Failed to save profile.')),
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
      appBar: AppBar(title: const Text('Complete profile')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tell UniNest a bit more about you',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Complete your profile to unlock personalized housing and roommate recommendations.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 28),
                CustomTextField(
                  controller: _nameController,
                  label: 'Full name',
                  prefixIcon: Icons.person_outline,
                  validator: (value) =>
                      Validators.requiredField(value, fieldName: 'Full name'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _universityController,
                  label: 'University',
                  prefixIcon: Icons.school_outlined,
                  validator: (value) =>
                      Validators.requiredField(value, fieldName: 'University'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _preferredLocationController,
                  label: 'Preferred location',
                  prefixIcon: Icons.place_outlined,
                  validator: (value) => Validators.requiredField(
                    value,
                    fieldName: 'Preferred location',
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _budgetMinController,
                        label: 'Budget min',
                        prefixIcon: Icons.payments_outlined,
                        keyboardType: TextInputType.number,
                        validator: (value) =>
                            Validators.numeric(value, fieldName: 'Budget min'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        controller: _budgetMaxController,
                        label: 'Budget max',
                        prefixIcon: Icons.savings_outlined,
                        keyboardType: TextInputType.number,
                        validator: (value) =>
                            Validators.numeric(value, fieldName: 'Budget max'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _roommatePreferenceController,
                  label: 'Roommate preference',
                  prefixIcon: Icons.groups_2_outlined,
                  validator: (value) => Validators.requiredField(
                    value,
                    fieldName: 'Roommate preference',
                  ),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _bioController,
                  label: 'Bio',
                  prefixIcon: Icons.notes_rounded,
                  maxLines: 5,
                  validator: (value) =>
                      Validators.minLength(value, length: 20, fieldName: 'Bio'),
                ),
                const SizedBox(height: 24),
                CustomButton(
                  label: _isSubmitting ? 'Saving...' : 'Save and continue',
                  onPressed: _isSubmitting ? null : _saveProfile,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
