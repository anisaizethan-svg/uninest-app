import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/roommate_post_model.dart';
import '../services/firestore_roommate_service.dart';

class RoommateFilters {
  const RoommateFilters({
    this.maxBudget,
    this.nearUniversityOnly = false,
    this.genderPreference = 'All',
    this.verifiedOnly = false,
    this.searchQuery = '',
  });

  final int? maxBudget;
  final bool nearUniversityOnly;
  final String genderPreference;
  final bool verifiedOnly;
  final String searchQuery;

  RoommateFilters copyWith({
    int? maxBudget,
    bool? nearUniversityOnly,
    String? genderPreference,
    bool? verifiedOnly,
    String? searchQuery,
    bool resetBudget = false,
  }) {
    return RoommateFilters(
      maxBudget: resetBudget ? null : (maxBudget ?? this.maxBudget),
      nearUniversityOnly: nearUniversityOnly ?? this.nearUniversityOnly,
      genderPreference: genderPreference ?? this.genderPreference,
      verifiedOnly: verifiedOnly ?? this.verifiedOnly,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class RoommateProvider extends ChangeNotifier {
  RoommateProvider(
    List<RoommatePostModel> initialPosts, {
    FirestoreRoommateService? firestoreService,
  }) : _posts = List<RoommatePostModel>.from(initialPosts),
       _firestoreService = firestoreService;

  final List<RoommatePostModel> _posts;
  final FirestoreRoommateService? _firestoreService;
  RoommateFilters _filters = const RoommateFilters();
  StreamSubscription<List<RoommatePostModel>>? _subscription;

  List<RoommatePostModel> get posts => List.unmodifiable(_posts);
  RoommateFilters get filters => _filters;
  List<RoommatePostModel> get suggestedPosts => _posts.take(4).toList();

  List<RoommatePostModel> get filteredPosts {
    return _posts.where((post) {
      final query = _filters.searchQuery.toLowerCase();
      final matchesQuery =
          query.isEmpty ||
          post.name.toLowerCase().contains(query) ||
          post.university.toLowerCase().contains(query) ||
          post.preferredArea.toLowerCase().contains(query);
      final matchesBudget =
          _filters.maxBudget == null || post.budget <= _filters.maxBudget!;
      final matchesNear =
          !_filters.nearUniversityOnly ||
          post.preferredArea.toLowerCase().contains('district') ||
          post.preferredArea.toLowerCase().contains('center');
      final matchesGender =
          _filters.genderPreference == 'All' ||
          post.genderPreference == _filters.genderPreference;
      final matchesVerified = !_filters.verifiedOnly || post.isVerified;

      return matchesQuery &&
          matchesBudget &&
          matchesNear &&
          matchesGender &&
          matchesVerified;
    }).toList();
  }

  void updateFilters(RoommateFilters filters) {
    _filters = filters;
    notifyListeners();
  }

  void clearFilters() {
    _filters = const RoommateFilters();
    notifyListeners();
  }

  void bindFirestore() {
    if (_firestoreService == null) return;
    _subscription?.cancel();
    _subscription = _firestoreService.watchRoommates().listen((items) {
      _posts
        ..clear()
        ..addAll(items);
      notifyListeners();
    });
  }

  Future<void> seedIfNeeded(List<RoommatePostModel> seedData) async {
    await _firestoreService?.seedRoommatesIfEmpty(seedData);
  }

  Future<void> createPost(RoommatePostModel post) async {
    if (_firestoreService == null) {
      _posts.insert(0, post);
      notifyListeners();
      return;
    }
    await _firestoreService.createPost(post);
  }

  Future<void> updatePost(RoommatePostModel post) async {
    if (_firestoreService == null) {
      final index = _posts.indexWhere((item) => item.id == post.id);
      if (index == -1) return;
      _posts[index] = post;
      notifyListeners();
      return;
    }
    await _firestoreService.updatePost(post);
  }

  Future<void> deletePost(String id) async {
    if (_firestoreService == null) {
      _posts.removeWhere((item) => item.id == id);
      notifyListeners();
      return;
    }
    await _firestoreService.deletePost(id);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
