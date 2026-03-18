import 'package:flutter/material.dart';

import '../../app.dart';
import '../../providers/listing_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/listing_card.dart';
import 'listing_details_screen.dart';

class ListingsScreen extends StatelessWidget {
  const ListingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = UniNestScope.of(context);
    final provider = scope.listingProvider;
    final favorites = scope.favoritesProvider;
    final listings = provider.filteredListings;
    final filters = provider.filters;

    return Scaffold(
      appBar: AppBar(title: const Text('Listings')),
      body: SafeArea(
        child: Column(
          children: [
            _ListingFilterBar(provider: provider),
            Expanded(
              child: listings.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(20),
                      child: EmptyState(
                        title: 'No listings match your filters',
                        message:
                            'Try widening the budget, turning off verified-only, or clearing the search.',
                        icon: Icons.search_off_rounded,
                        action: TextButton(
                          onPressed: () {
                            provider.updateFilters(const ListingFilters());
                          },
                          child: const Text('Reset filters'),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      itemCount: listings.length,
                      itemBuilder: (context, index) {
                        final listing = listings[index];
                        return ListingCard(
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
                          onFavoriteTap: () =>
                              favorites.toggleListing(listing.id),
                        );
                      },
                    ),
            ),
            if (filters.searchQuery.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Text(
                  'Showing results for "${filters.searchQuery}"',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ListingFilterBar extends StatefulWidget {
  const _ListingFilterBar({required this.provider});

  final ListingProvider provider;

  @override
  State<_ListingFilterBar> createState() => _ListingFilterBarState();
}

class _ListingFilterBarState extends State<_ListingFilterBar> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.provider.filters.searchQuery,
    );
  }

  @override
  void didUpdateWidget(covariant _ListingFilterBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_searchController.text != widget.provider.filters.searchQuery) {
      _searchController.text = widget.provider.filters.searchQuery;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filters = widget.provider.filters;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              hintText: 'Search listings',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (value) {
              widget.provider.updateFilters(
                filters.copyWith(searchQuery: value),
              );
            },
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Under 100k'),
                  selected: filters.maxPrice == 100000,
                  onSelected: (selected) {
                    widget.provider.updateFilters(
                      filters.copyWith(
                        maxPrice: selected ? 100000 : null,
                        resetPrice: !selected,
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Near university'),
                  selected: filters.nearUniversityOnly,
                  onSelected: (selected) {
                    widget.provider.updateFilters(
                      filters.copyWith(nearUniversityOnly: selected),
                    );
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(
                    filters.housingType == 'All'
                        ? 'Type: All'
                        : filters.housingType,
                  ),
                  selected: filters.housingType != 'All',
                  onSelected: (_) async {
                    final selected = await showModalBottomSheet<String>(
                      context: context,
                      builder: (context) => const _ChoiceSheet(
                        title: 'Housing type',
                        options: [
                          'All',
                          'Studio',
                          'Apartment',
                          'Private Room',
                          'Shared Room',
                        ],
                      ),
                    );
                    if (selected != null) {
                      widget.provider.updateFilters(
                        filters.copyWith(housingType: selected),
                      );
                    }
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(
                    filters.roommateCount == null
                        ? 'Roommates'
                        : '${filters.roommateCount} roommates',
                  ),
                  selected: filters.roommateCount != null,
                  onSelected: (_) async {
                    final selected = await showModalBottomSheet<int?>(
                      context: context,
                      builder: (context) => const _RoommateChoiceSheet(),
                    );
                    widget.provider.updateFilters(
                      filters.copyWith(
                        roommateCount: selected,
                        resetRoommateCount: selected == null,
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Verified'),
                  selected: filters.verifiedOnly,
                  onSelected: (selected) {
                    widget.provider.updateFilters(
                      filters.copyWith(verifiedOnly: selected),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChoiceSheet extends StatelessWidget {
  const _ChoiceSheet({required this.title, required this.options});

  final String title;
  final List<String> options;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            ...options.map(
              (option) => ListTile(
                title: Text(option),
                onTap: () => Navigator.of(context).pop(option),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoommateChoiceSheet extends StatelessWidget {
  const _RoommateChoiceSheet();

  @override
  Widget build(BuildContext context) {
    final options = <int?>[null, 1, 2, 3, 4];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Roommate count',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            ...options.map(
              (value) => ListTile(
                title: Text(value == null ? 'Any' : '$value roommates'),
                onTap: () => Navigator.of(context).pop(value),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
