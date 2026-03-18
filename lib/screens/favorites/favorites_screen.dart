import 'package:flutter/material.dart';

import '../../app.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/listing_card.dart';
import '../../widgets/roommate_card.dart';
import '../listings/listing_details_screen.dart';
import '../roommates/roommate_details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = UniNestScope.of(context);
    final favorites = scope.favoritesProvider;
    final favoriteListings = scope.listingProvider.listings
        .where((listing) => favorites.isListingFavorite(listing.id))
        .toList();
    final favoriteRoommates = scope.roommateProvider.posts
        .where((post) => favorites.isRoommateFavorite(post.id))
        .toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Favorites'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Listings'),
              Tab(text: 'Roommates'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            favoriteListings.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(20),
                    child: EmptyState(
                      title: 'No saved listings',
                      message:
                          'Tap the heart on apartments you want to compare later.',
                      icon: Icons.favorite_border,
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: favoriteListings
                        .map(
                          (listing) => ListingCard(
                            listing: listing,
                            isFavorite: true,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ListingDetailsScreen(
                                    listingId: listing.id,
                                  ),
                                ),
                              );
                            },
                            onFavoriteTap: () =>
                                favorites.removeListing(listing.id),
                          ),
                        )
                        .toList(),
                  ),
            favoriteRoommates.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(20),
                    child: EmptyState(
                      title: 'No saved roommate posts',
                      message:
                          'Save compatible profiles to revisit them when you are ready.',
                      icon: Icons.people_outline,
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: favoriteRoommates
                        .map(
                          (post) => RoommateCard(
                            post: post,
                            isFavorite: true,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      RoommateDetailsScreen(postId: post.id),
                                ),
                              );
                            },
                            onFavoriteTap: () =>
                                favorites.removeRoommate(post.id),
                          ),
                        )
                        .toList(),
                  ),
          ],
        ),
      ),
    );
  }
}
