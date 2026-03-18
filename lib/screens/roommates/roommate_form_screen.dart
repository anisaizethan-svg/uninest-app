import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/utils/validators.dart';
import '../../models/roommate_post_model.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class RoommateFormScreen extends StatefulWidget {
  const RoommateFormScreen({super.key, this.postId});

  final String? postId;

  bool get isEditing => postId != null;

  @override
  State<RoommateFormScreen> createState() => _RoommateFormScreenState();
}

class _RoommateFormScreenState extends State<RoommateFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _budgetController;
  late final TextEditingController _universityController;
  late final TextEditingController _areaController;
  late final TextEditingController _genderPreferenceController;
  late final TextEditingController _habitsController;
  late final TextEditingController _bioController;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _budgetController = TextEditingController();
    _universityController = TextEditingController();
    _areaController = TextEditingController();
    _genderPreferenceController = TextEditingController();
    _habitsController = TextEditingController();
    _bioController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.isEditing) return;
    final post = UniNestScope.of(
      context,
    ).roommateProvider.posts.firstWhere((item) => item.id == widget.postId);
    if (_nameController.text.isNotEmpty) return;
    _nameController.text = post.name;
    _budgetController.text = post.budget.toString();
    _universityController.text = post.university;
    _areaController.text = post.preferredArea;
    _genderPreferenceController.text = post.genderPreference;
    _habitsController.text = post.habits;
    _bioController.text = post.bio;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _budgetController.dispose();
    _universityController.dispose();
    _areaController.dispose();
    _genderPreferenceController.dispose();
    _habitsController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = UniNestScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? 'Edit roommate post' : 'Create roommate post',
        ),
      ),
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
                  controller: _budgetController,
                  label: 'Budget',
                  keyboardType: TextInputType.number,
                  validator: (value) =>
                      Validators.numeric(value, fieldName: 'Budget'),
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
                  controller: _areaController,
                  label: 'Preferred area',
                  validator: (value) => Validators.requiredField(
                    value,
                    fieldName: 'Preferred area',
                  ),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _genderPreferenceController,
                  label: 'Gender preference',
                  validator: (value) => Validators.requiredField(
                    value,
                    fieldName: 'Gender preference',
                  ),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _habitsController,
                  label: 'Habits',
                  maxLines: 3,
                  validator: (value) => Validators.minLength(
                    value,
                    length: 10,
                    fieldName: 'Habits',
                  ),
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
                  label: widget.isEditing
                      ? 'Update roommate post'
                      : 'Publish roommate post',
                  onPressed: _isSubmitting
                      ? null
                      : () async {
                          if (!_formKey.currentState!.validate()) return;
                          setState(() => _isSubmitting = true);
                          try {
                            final user = scope.userProvider.currentUser;
                            final post = RoommatePostModel(
                              id:
                                  widget.postId ??
                                  'roommate_${DateTime.now().millisecondsSinceEpoch}',
                              userId: user.id,
                              name: _nameController.text.trim(),
                              budget: int.parse(_budgetController.text.trim()),
                              university: _universityController.text.trim(),
                              preferredArea: _areaController.text.trim(),
                              genderPreference: _genderPreferenceController.text
                                  .trim(),
                              habits: _habitsController.text.trim(),
                              bio: _bioController.text.trim(),
                              isVerified: user.isVerified,
                              isFavorite: false,
                              isUserCreated: true,
                            );
                            if (widget.isEditing) {
                              await scope.roommateProvider.updatePost(post);
                            } else {
                              await scope.roommateProvider.createPost(post);
                            }
                            scope.roommateProvider.clearFilters();
                            if (!context.mounted) return;
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  widget.isEditing
                                      ? 'Roommate post updated in Firestore'
                                      : 'Roommate post published to Firestore',
                                ),
                              ),
                            );
                          } catch (_) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Failed to save roommate post'),
                              ),
                            );
                          } finally {
                            if (mounted) {
                              setState(() => _isSubmitting = false);
                            }
                          }
                        },
                ),
                if (widget.isEditing) ...[
                  const SizedBox(height: 12),
                  CustomButton(
                    label: 'Delete roommate post',
                    isPrimary: false,
                    onPressed: _isSubmitting
                        ? null
                        : () async {
                            setState(() => _isSubmitting = true);
                            try {
                              await scope.roommateProvider.deletePost(
                                widget.postId!,
                              );
                              scope.favoritesProvider.removeRoommate(
                                widget.postId!,
                              );
                              if (!context.mounted) return;
                              Navigator.of(context).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Roommate post deleted from Firestore',
                                  ),
                                ),
                              );
                            } catch (_) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Failed to delete roommate post',
                                  ),
                                ),
                              );
                            } finally {
                              if (mounted) {
                                setState(() => _isSubmitting = false);
                              }
                            }
                          },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
