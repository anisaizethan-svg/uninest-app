import 'package:flutter/material.dart';

import '../../app.dart';
import '../../widgets/listing_card.dart';
import '../../widgets/roommate_card.dart';
import '../../widgets/section_header.dart';
import '../favorites/favorites_screen.dart';
import '../listings/listing_details_screen.dart';
import '../listings/listings_screen.dart';
import '../roommates/roommate_details_screen.dart';
import '../roommates/roommates_screen.dart';
import '../chats/chat_list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onNavigateTab});

  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    final scope = UniNestScope.of(context);
    final user = scope.userProvider.currentUser;
    final featuredListings = scope.listingProvider.featuredListings;
    final featuredRoommates = scope.roommateProvider.suggestedPosts;
    final favorites = scope.favoritesProvider;
    final favoriteCount =
        favorites.favoriteListingIds.length +
        favorites.favoriteRoommateIds.length;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back,',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  user.name.split(' ').first,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'A calmer dashboard for housing, roommates, and saved plans.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    const Color(0xFF29557D),
                    Theme.of(context).colorScheme.secondary,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1E406A).withValues(alpha: 0.12),
                    blurRadius: 24,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _HeroAction(
                        icon: Icons.chat_bubble_outline_rounded,
                        label: 'Chats',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ChatListScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 10),
                      _HeroAction(
                        icon: Icons.favorite_border,
                        label: 'Saved',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const FavoritesScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your next student home starts here',
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(color: Colors.white, height: 1.08),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Explore verified housing, shortlist favorites, and connect with compatible roommates in one calm, polished flow.',
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.82),
                                    height: 1.35,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.11),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: const Icon(
                          Icons.apartment_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _HeroStatCard(
                          value: '${featuredListings.length}+',
                          label: 'Featured spaces',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _HeroStatCard(
                          value: '${featuredRoommates.length}+',
                          label: 'Roommate picks',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _HeroStatCard(
                          value: '$favoriteCount',
                          label: 'Saved',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Search student homes',
                    style: Theme.of(
                      context,
                    ).textTheme.titleLarge?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'Search by area, university, or listing',
                      prefixIcon: const Icon(Icons.search),
                      fillColor: Colors.white,
                      filled: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 16,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (value) {
                      scope.listingProvider.updateFilters(
                        scope.listingProvider.filters.copyWith(
                          searchQuery: value,
                        ),
                      );
                      onNavigateTab(1);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SectionHeader(
              title: 'Featured housing',
              subtitle: 'Popular student-friendly options near campus',
              actionLabel: 'See all',
              onActionTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ListingsScreen()),
                );
              },
            ),
            const SizedBox(height: 12),
            ...featuredListings.map(
              (listing) => ListingCard(
                listing: listing,
                isFavorite: favorites.isListingFavorite(listing.id),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          ListingDetailsScreen(listingId: listing.id),
                    ),
                  );
                },
                onFavoriteTap: () => favorites.toggleListing(listing.id),
              ),
            ),
            const SizedBox(height: 12),
            SectionHeader(
              title: 'Roommate suggestions',
              subtitle: 'Students looking for compatible shared living',
              actionLabel: 'Browse',
              onActionTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const RoommatesScreen()),
                );
              },
            ),
            const SizedBox(height: 12),
            ...featuredRoommates.map(
              (post) => RoommateCard(
                post: post,
                isFavorite: favorites.isRoommateFavorite(post.id),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => RoommateDetailsScreen(postId: post.id),
                    ),
                  );
                },
                onFavoriteTap: () => favorites.toggleRoommate(post.id),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroAction extends StatelessWidget {
  const _HeroAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.11),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroStatCard extends StatelessWidget {
  const _HeroStatCard({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 86),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.8),
              height: 1.25,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
