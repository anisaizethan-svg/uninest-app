import 'package:flutter/material.dart';

import '../../app.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/listing_photo.dart';
import '../chats/chat_screen.dart';
import '../listings/edit_listing_screen.dart';

class ListingDetailsScreen extends StatelessWidget {
  const ListingDetailsScreen({super.key, required this.listingId});

  final String listingId;

  @override
  Widget build(BuildContext context) {
    final scope = UniNestScope.of(context);
    final listing = scope.listingProvider.listings.firstWhere(
      (item) => item.id == listingId,
    );
    final isFavorite = scope.favoritesProvider.isListingFavorite(listing.id);
    final gallery = listing.imageUrls.isEmpty ? const [''] : listing.imageUrls;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Listing details'),
        actions: [
          IconButton(
            onPressed: () => scope.favoritesProvider.toggleListing(listing.id),
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.redAccent : null,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 280,
                child: PageView.builder(
                  itemCount: gallery.length,
                  itemBuilder: (context, index) {
                    return ListingPhoto(
                      imageUrl: gallery[index],
                      height: 280,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (listing.isVerified)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.9,
                                      ),
                                      borderRadius: BorderRadius.circular(100),
                                    ),
                                    child: const Text(
                                      'Verified',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    borderRadius: BorderRadius.circular(100),
                                  ),
                                  child: Text(
                                    '${index + 1}/${gallery.length}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            Text(
                              listing.title,
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(color: Colors.white),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '${listing.price} KZT / month',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(color: Colors.white),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              listing.location,
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _InfoPill(
                    icon: Icons.school_outlined,
                    text: listing.nearbyUniversity,
                  ),
                  _InfoPill(
                    icon: Icons.route_outlined,
                    text: '${listing.distanceKm} km away',
                  ),
                  _InfoPill(
                    icon: Icons.home_work_outlined,
                    text: listing.housingType,
                  ),
                  _InfoPill(
                    icon: Icons.people_outline,
                    text: '${listing.roommateCount} roommates',
                  ),
                  if (listing.isVerified)
                    const _InfoPill(
                      icon: Icons.verified_rounded,
                      text: 'Verified host',
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Description',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              Text(listing.description),
              const SizedBox(height: 28),
              if (!listing.isUserCreated) ...[
                CustomButton(
                  label: 'Message host',
                  icon: Icons.chat_bubble_outline_rounded,
                  onPressed: () {
                    final conversation = scope.chatProvider
                        .openOrCreateConversation(
                          targetId: listing.id,
                          type: 'listing',
                          participantName: 'Host • ${listing.title}',
                          subtitle: listing.location,
                          introMessage:
                              'Hi! Feel free to ask about availability, deposit, or viewing times.',
                        );
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            ChatScreen(conversationId: conversation.id),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
              ],
              if (listing.isUserCreated) ...[
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        label: 'Edit listing',
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  EditListingScreen(listingId: listing.id),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomButton(
                        label: 'Delete',
                        isPrimary: false,
                        onPressed: () async {
                          try {
                            await scope.listingProvider.deleteListing(
                              listing.id,
                            );
                            scope.favoritesProvider.removeListing(listing.id);
                            if (!context.mounted) return;
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Listing deleted from Firestore'),
                              ),
                            );
                          } catch (_) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Failed to delete listing'),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [Icon(icon, size: 16), const SizedBox(width: 8), Text(text)],
      ),
    );
  }
}
