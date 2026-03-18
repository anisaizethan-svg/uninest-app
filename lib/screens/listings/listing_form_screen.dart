import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/utils/mock_listing_images.dart';
import '../../core/utils/validators.dart';
import '../../models/listing_model.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class ListingFormScreen extends StatefulWidget {
  const ListingFormScreen({super.key, this.listingId});

  final String? listingId;

  bool get isEditing => listingId != null;

  @override
  State<ListingFormScreen> createState() => _ListingFormScreenState();
}

class _ListingFormScreenState extends State<ListingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _priceController;
  late final TextEditingController _locationController;
  late final TextEditingController _universityController;
  late final TextEditingController _distanceController;
  late final TextEditingController _housingTypeController;
  late final TextEditingController _roommateCountController;
  late final TextEditingController _descriptionController;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _priceController = TextEditingController();
    _locationController = TextEditingController();
    _universityController = TextEditingController();
    _distanceController = TextEditingController();
    _housingTypeController = TextEditingController();
    _roommateCountController = TextEditingController();
    _descriptionController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.isEditing) return;
    final listing = UniNestScope.of(context).listingProvider.listings
        .firstWhere((item) => item.id == widget.listingId);
    if (_titleController.text.isNotEmpty) return;
    _titleController.text = listing.title;
    _priceController.text = listing.price.toString();
    _locationController.text = listing.location;
    _universityController.text = listing.nearbyUniversity;
    _distanceController.text = listing.distanceKm.toString();
    _housingTypeController.text = listing.housingType;
    _roommateCountController.text = listing.roommateCount.toString();
    _descriptionController.text = listing.description;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _locationController.dispose();
    _universityController.dispose();
    _distanceController.dispose();
    _housingTypeController.dispose();
    _roommateCountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = UniNestScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit listing' : 'Create listing'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                CustomTextField(
                  controller: _titleController,
                  label: 'Title',
                  validator: (value) => Validators.minLength(
                    value,
                    length: 5,
                    fieldName: 'Title',
                  ),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _priceController,
                  label: 'Price',
                  keyboardType: TextInputType.number,
                  validator: (value) =>
                      Validators.numeric(value, fieldName: 'Price'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _locationController,
                  label: 'Location',
                  validator: (value) =>
                      Validators.requiredField(value, fieldName: 'Location'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _universityController,
                  label: 'Nearby university',
                  validator: (value) => Validators.requiredField(
                    value,
                    fieldName: 'Nearby university',
                  ),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _distanceController,
                  label: 'Distance in km',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (value) =>
                      Validators.numeric(value, fieldName: 'Distance'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _housingTypeController,
                  label: 'Housing type',
                  hintText: 'Studio, Apartment, Private Room',
                  validator: (value) => Validators.requiredField(
                    value,
                    fieldName: 'Housing type',
                  ),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _roommateCountController,
                  label: 'Roommate count',
                  keyboardType: TextInputType.number,
                  validator: (value) =>
                      Validators.numeric(value, fieldName: 'Roommate count'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _descriptionController,
                  label: 'Description',
                  maxLines: 5,
                  validator: (value) => Validators.minLength(
                    value,
                    length: 20,
                    fieldName: 'Description',
                  ),
                ),
                const SizedBox(height: 24),
                CustomButton(
                  label: widget.isEditing
                      ? 'Update listing'
                      : 'Publish listing',
                  onPressed: _isSubmitting
                      ? null
                      : () async {
                          if (!_formKey.currentState!.validate()) return;
                          setState(() => _isSubmitting = true);
                          try {
                            final user = scope.userProvider.currentUser;
                            final existingListing = widget.isEditing
                                ? scope.listingProvider.listings.firstWhere(
                                    (item) => item.id == widget.listingId,
                                  )
                                : null;
                            final listingId =
                                widget.listingId ??
                                'listing_${DateTime.now().millisecondsSinceEpoch}';
                            final listing = ListingModel(
                              id: listingId,
                              ownerId: user.id,
                              title: _titleController.text.trim(),
                              imageUrls:
                                  existingListing?.imageUrls ??
                                  MockListingImages.forListingId(listingId),
                              price: int.parse(_priceController.text.trim()),
                              location: _locationController.text.trim(),
                              nearbyUniversity: _universityController.text
                                  .trim(),
                              distanceKm: double.parse(
                                _distanceController.text.trim(),
                              ),
                              housingType: _housingTypeController.text.trim(),
                              roommateCount: int.parse(
                                _roommateCountController.text.trim(),
                              ),
                              description: _descriptionController.text.trim(),
                              isVerified: user.isVerified,
                              isFavorite: false,
                              isUserCreated: true,
                            );
                            if (widget.isEditing) {
                              await scope.listingProvider.updateListing(
                                listing,
                              );
                            } else {
                              await scope.listingProvider.createListing(
                                listing,
                              );
                            }
                            scope.listingProvider.clearFilters();
                            if (!context.mounted) return;
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  widget.isEditing
                                      ? 'Listing updated in Firestore'
                                      : 'Listing published to Firestore',
                                ),
                              ),
                            );
                          } catch (_) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Failed to save listing'),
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
                    label: 'Delete listing',
                    isPrimary: false,
                    onPressed: _isSubmitting
                        ? null
                        : () async {
                            setState(() => _isSubmitting = true);
                            try {
                              await scope.listingProvider.deleteListing(
                                widget.listingId!,
                              );
                              scope.favoritesProvider.removeListing(
                                widget.listingId!,
                              );
                              if (!context.mounted) return;
                              Navigator.of(context).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Listing deleted from Firestore',
                                  ),
                                ),
                              );
                            } catch (_) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Failed to delete listing'),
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
