import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/listing_model.dart';
import '../services/firestore_listing_service.dart';

class ListingFilters {
  const ListingFilters({
    this.maxPrice,
    this.nearUniversityOnly = false,
    this.housingType = 'All',
    this.roommateCount,
    this.verifiedOnly = false,
    this.searchQuery = '',
  });

  final int? maxPrice;
  final bool nearUniversityOnly;
  final String housingType;
  final int? roommateCount;
  final bool verifiedOnly;
  final String searchQuery;

  ListingFilters copyWith({
    int? maxPrice,
    bool? nearUniversityOnly,
    String? housingType,
    int? roommateCount,
    bool? verifiedOnly,
    String? searchQuery,
    bool resetPrice = false,
    bool resetRoommateCount = false,
  }) {
    return ListingFilters(
      maxPrice: resetPrice ? null : (maxPrice ?? this.maxPrice),
      nearUniversityOnly: nearUniversityOnly ?? this.nearUniversityOnly,
      housingType: housingType ?? this.housingType,
      roommateCount: resetRoommateCount
          ? null
          : (roommateCount ?? this.roommateCount),
      verifiedOnly: verifiedOnly ?? this.verifiedOnly,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class ListingProvider extends ChangeNotifier {
  ListingProvider(
    List<ListingModel> initialListings, {
    FirestoreListingService? firestoreService,
  }) : _listings = List<ListingModel>.from(initialListings),
       _firestoreService = firestoreService;

  final List<ListingModel> _listings;
  final FirestoreListingService? _firestoreService;
  ListingFilters _filters = const ListingFilters();
  StreamSubscription<List<ListingModel>>? _subscription;

  List<ListingModel> get listings => List.unmodifiable(_listings);
  ListingFilters get filters => _filters;

  List<ListingModel> get featuredListings => _listings.take(4).toList();

  List<ListingModel> get filteredListings {
    return _listings.where((listing) {
      final query = _filters.searchQuery.toLowerCase();
      final matchesQuery =
          query.isEmpty ||
          listing.title.toLowerCase().contains(query) ||
          listing.location.toLowerCase().contains(query) ||
          listing.nearbyUniversity.toLowerCase().contains(query);
      final matchesPrice =
          _filters.maxPrice == null || listing.price <= _filters.maxPrice!;
      final matchesDistance =
          !_filters.nearUniversityOnly || listing.distanceKm <= 2.5;
      final matchesType =
          _filters.housingType == 'All' ||
          listing.housingType == _filters.housingType;
      final matchesRoommates =
          _filters.roommateCount == null ||
          listing.roommateCount == _filters.roommateCount;
      final matchesVerified = !_filters.verifiedOnly || listing.isVerified;

      return matchesQuery &&
          matchesPrice &&
          matchesDistance &&
          matchesType &&
          matchesRoommates &&
          matchesVerified;
    }).toList();
  }

  void updateFilters(ListingFilters filters) {
    _filters = filters;
    notifyListeners();
  }

  void clearFilters() {
    _filters = const ListingFilters();
    notifyListeners();
  }

  void bindFirestore() {
    if (_firestoreService == null) return;
    _subscription?.cancel();
    _subscription = _firestoreService.watchListings().listen((items) {
      _listings
        ..clear()
        ..addAll(items);
      notifyListeners();
    });
  }

  Future<void> seedIfNeeded(List<ListingModel> seedData) async {
    await _firestoreService?.seedListingsIfEmpty(seedData);
  }

  Future<void> createListing(ListingModel listing) async {
    if (_firestoreService == null) {
      _listings.insert(0, listing);
      notifyListeners();
      return;
    }
    await _firestoreService.createListing(listing);
  }

  Future<void> updateListing(ListingModel listing) async {
    if (_firestoreService == null) {
      final index = _listings.indexWhere((item) => item.id == listing.id);
      if (index == -1) return;
      _listings[index] = listing;
      notifyListeners();
      return;
    }
    await _firestoreService.updateListing(listing);
  }

  Future<void> deleteListing(String id) async {
    if (_firestoreService == null) {
      _listings.removeWhere((item) => item.id == id);
      notifyListeners();
      return;
    }
    await _firestoreService.deleteListing(id);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
