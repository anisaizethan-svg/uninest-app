import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _universityController;
  late final TextEditingController _budgetMinController;
  late final TextEditingController _budgetMaxController;
  late final TextEditingController _locationController;
  late final TextEditingController _preferenceController;
  late final TextEditingController _bioController;
  late final TextEditingController _avatarController;
  bool _isInitialized = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _universityController = TextEditingController();
    _budgetMinController = TextEditingController();
    _budgetMaxController = TextEditingController();
    _locationController = TextEditingController();
    _preferenceController = TextEditingController();
    _bioController = TextEditingController();
    _avatarController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInitialized) return;
    final user = UniNestScope.of(context).userProvider.currentUser;
    _nameController.text = user.name;
    _universityController.text = user.university;
    _budgetMinController.text = user.budgetMin.toString();
    _budgetMaxController.text = user.budgetMax.toString();
    _locationController.text = user.preferredLocation;
    _preferenceController.text = user.roommatePreference;
    _bioController.text = user.bio;
    _avatarController.text = user.avatarUrl;
    _isInitialized = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _universityController.dispose();
    _budgetMinController.dispose();
    _budgetMaxController.dispose();
    _locationController.dispose();
    _preferenceController.dispose();
    _bioController.dispose();
    _avatarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = UniNestScope.of(context);
    final user = scope.userProvider.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                CustomTextField(
                  controller: _nameController,
                  label: 'Name',
                  validator: (value) =>
                      Validators.requiredField(value, fieldName: 'Name'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _universityController,
                  label: 'University',
                  validator: (value) =>
                      Validators.requiredField(value, fieldName: 'University'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _budgetMinController,
                  label: 'Budget min',
                  keyboardType: TextInputType.number,
                  validator: (value) =>
                      Validators.numeric(value, fieldName: 'Budget min'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _budgetMaxController,
                  label: 'Budget max',
                  keyboardType: TextInputType.number,
                  validator: (value) =>
                      Validators.numeric(value, fieldName: 'Budget max'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _locationController,
                  label: 'Preferred location',
                  validator: (value) => Validators.requiredField(
                    value,
                    fieldName: 'Preferred location',
                  ),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _preferenceController,
                  label: 'Roommate preference',
                  validator: (value) => Validators.requiredField(
                    value,
                    fieldName: 'Roommate preference',
                  ),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _avatarController,
                  label: 'Avatar URL placeholder',
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _bioController,
                  label: 'Bio',
                  maxLines: 5,
                  validator: (value) =>
                      Validators.minLength(value, length: 20, fieldName: 'Bio'),
                ),
                const SizedBox(height: 24),
                CustomButton(
                  label: _isSaving ? 'Saving...' : 'Save profile',
                  onPressed: _isSaving
                      ? null
                      : () async {
                          if (!_formKey.currentState!.validate()) return;
                          final updated = user.copyWith(
                            name: _nameController.text.trim(),
                            university: _universityController.text.trim(),
                            budgetMin: int.parse(
                              _budgetMinController.text.trim(),
                            ),
                            budgetMax: int.parse(
                              _budgetMaxController.text.trim(),
                            ),
                            preferredLocation: _locationController.text.trim(),
                            roommatePreference: _preferenceController.text
                                .trim(),
                            avatarUrl: _avatarController.text.trim(),
                            bio: _bioController.text.trim(),
                            isProfileCompleted: true,
                          );

                          final firebaseUser =
                              FirebaseAuth.instance.currentUser;
                          if (firebaseUser == null) {
                            scope.userProvider.updateProfile(updated);
                            if (!context.mounted) return;
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Profile updated locally'),
                              ),
                            );
                            return;
                          }

                          setState(() => _isSaving = true);
                          try {
                            await scope.firestoreUserService.completeProfile(
                              uid: firebaseUser.uid,
                              email: firebaseUser.email ?? updated.email,
                              name: updated.name,
                              bio: updated.bio,
                              university: updated.university,
                              preferredLocation: updated.preferredLocation,
                              budgetMin: updated.budgetMin,
                              budgetMax: updated.budgetMax,
                              roommatePreference: updated.roommatePreference,
                              isVerified: updated.isVerified,
                            );
                            final refreshedUser = await scope
                                .firestoreUserService
                                .fetchUserProfile(firebaseUser.uid);
                            scope.userProvider.setCurrentUser(
                              refreshedUser ?? updated,
                            );

                            if (!context.mounted) return;
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Profile updated in Firestore'),
                              ),
                            );
                          } catch (_) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Failed to update profile'),
                              ),
                            );
                          } finally {
                            if (mounted) {
                              setState(() => _isSaving = false);
                            }
                          }
                        },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
