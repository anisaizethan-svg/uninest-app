import 'package:flutter/material.dart';

import '../../app.dart';
import '../../providers/roommate_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/roommate_card.dart';
import 'roommate_details_screen.dart';

class RoommatesScreen extends StatelessWidget {
  const RoommatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = UniNestScope.of(context);
    final provider = scope.roommateProvider;
    final favorites = scope.favoritesProvider;
    final posts = provider.filteredPosts;

    return Scaffold(
      appBar: AppBar(title: const Text('Roommates')),
      body: SafeArea(
        child: Column(
          children: [
            _RoommateFilterBar(provider: provider),
            Expanded(
              child: posts.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(20),
                      child: EmptyState(
                        title: 'No roommate matches found',
                        message:
                            'Try removing a filter or searching in a different area.',
                        icon: Icons.people_outline,
                        action: TextButton(
                          onPressed: () =>
                              provider.updateFilters(const RoommateFilters()),
                          child: const Text('Reset filters'),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      itemCount: posts.length,
                      itemBuilder: (context, index) {
                        final post = posts[index];
                        return RoommateCard(
                          post: post,
                          isFavorite: favorites.isRoommateFavorite(post.id),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    RoommateDetailsScreen(postId: post.id),
                              ),
                            );
                          },
                          onFavoriteTap: () =>
                              favorites.toggleRoommate(post.id),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoommateFilterBar extends StatefulWidget {
  const _RoommateFilterBar({required this.provider});

  final RoommateProvider provider;

  @override
  State<_RoommateFilterBar> createState() => _RoommateFilterBarState();
}

class _RoommateFilterBarState extends State<_RoommateFilterBar> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.provider.filters.searchQuery,
    );
  }

  @override
  void didUpdateWidget(covariant _RoommateFilterBar oldWidget) {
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
              hintText: 'Search roommate posts',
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
                  selected: filters.maxBudget == 100000,
                  onSelected: (selected) {
                    widget.provider.updateFilters(
                      filters.copyWith(
                        maxBudget: selected ? 100000 : null,
                        resetBudget: !selected,
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Near campus'),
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
                    filters.genderPreference == 'All'
                        ? 'Gender pref'
                        : filters.genderPreference,
                  ),
                  selected: filters.genderPreference != 'All',
                  onSelected: (_) async {
                    final selected = await showModalBottomSheet<String>(
                      context: context,
                      builder: (context) => const _GenderSheet(),
                    );
                    if (selected != null) {
                      widget.provider.updateFilters(
                        filters.copyWith(genderPreference: selected),
                      );
                    }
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

class _GenderSheet extends StatelessWidget {
  const _GenderSheet();

  @override
  Widget build(BuildContext context) {
    const options = [
      'All',
      'Female only',
      'Male only',
      'Female preferred',
      'No preference',
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Gender preference',
              style: Theme.of(context).textTheme.titleLarge,
            ),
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
