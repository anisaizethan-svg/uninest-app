import 'dart:async';

import 'package:flutter/material.dart';

import 'core/mock/mock_data.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/local_storage.dart';
import 'providers/auth_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/listing_provider.dart';
import 'providers/roommate_provider.dart';
import 'providers/user_provider.dart';
import 'screens/splash/splash_screen.dart';
import 'services/auth_service.dart';
import 'services/firestore_listing_service.dart';
import 'services/firestore_roommate_service.dart';
import 'services/firestore_user_service.dart';

Future<void> runUniNest() async {
  WidgetsFlutterBinding.ensureInitialized();
  final snapshot = await LocalStorage.loadSnapshot();
  runApp(UniNestRoot(initialSnapshot: snapshot));
}

class UniNestRoot extends StatefulWidget {
  const UniNestRoot({super.key, this.initialSnapshot});

  final AppLocalSnapshot? initialSnapshot;

  @override
  State<UniNestRoot> createState() => _UniNestRootState();
}

class _UniNestRootState extends State<UniNestRoot> {
  late final UserProvider _userProvider;
  late final ListingProvider _listingProvider;
  late final RoommateProvider _roommateProvider;
  late final FavoritesProvider _favoritesProvider;
  late final ChatProvider _chatProvider;
  late final AuthProvider _authProvider;
  late final AuthService _authService;
  late final FirestoreUserService _firestoreUserService;
  late final FirestoreListingService _firestoreListingService;
  late final FirestoreRoommateService _firestoreRoommateService;
  late final Listenable _appListenable;

  @override
  void initState() {
    super.initState();
    final snapshot = widget.initialSnapshot;
    _userProvider = UserProvider(snapshot?.user ?? MockData.currentUser);
    _firestoreListingService = FirestoreListingService();
    _firestoreRoommateService = FirestoreRoommateService();
    _listingProvider = ListingProvider(
      snapshot?.listings ?? MockData.listings,
      firestoreService: _firestoreListingService,
    );
    _roommateProvider = RoommateProvider(
      snapshot?.roommatePosts ?? MockData.roommatePosts,
      firestoreService: _firestoreRoommateService,
    );
    _favoritesProvider = FavoritesProvider(
      favoriteListingIds:
          snapshot?.favoriteListingIds ??
          MockData.listings
              .where((listing) => listing.isFavorite)
              .map((listing) => listing.id)
              .toSet(),
      favoriteRoommateIds:
          snapshot?.favoriteRoommateIds ??
          MockData.roommatePosts
              .where((post) => post.isFavorite)
              .map((post) => post.id)
              .toSet(),
    );
    _chatProvider = ChatProvider(snapshot?.chats ?? MockData.chats);
    _authProvider = AuthProvider(
      isAuthenticated: snapshot?.isAuthenticated ?? false,
      isGuest: snapshot?.isGuest ?? false,
      authMethod: snapshot?.authMethod ?? 'guest',
      registeredEmail: snapshot?.registeredEmail,
      registeredPassword: snapshot?.registeredPassword,
    );
    _authService = AuthService();
    _firestoreUserService = FirestoreUserService();
    unawaited(_listingProvider.seedIfNeeded(MockData.listings));
    unawaited(_roommateProvider.seedIfNeeded(MockData.roommatePosts));
    _listingProvider.bindFirestore();
    _roommateProvider.bindFirestore();
    _appListenable = Listenable.merge([
      _authProvider,
      _userProvider,
      _listingProvider,
      _roommateProvider,
      _favoritesProvider,
      _chatProvider,
    ]);
    _appListenable.addListener(_persistState);
  }

  @override
  void dispose() {
    _appListenable.removeListener(_persistState);
    _userProvider.dispose();
    _listingProvider.dispose();
    _roommateProvider.dispose();
    _favoritesProvider.dispose();
    _chatProvider.dispose();
    _authProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return UniNestScope(
      notifier: _appListenable,
      userProvider: _userProvider,
      listingProvider: _listingProvider,
      roommateProvider: _roommateProvider,
      favoritesProvider: _favoritesProvider,
      chatProvider: _chatProvider,
      authProvider: _authProvider,
      authService: _authService,
      firestoreUserService: _firestoreUserService,
      child: MaterialApp(
        title: 'UniNest',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }

  Future<void> _persistState() async {
    await LocalStorage.saveSnapshot(
      AppLocalSnapshot(
        user: _authService.currentUser == null
            ? _userProvider.currentUser
            : null,
        listings: _listingProvider.listings,
        roommatePosts: _roommateProvider.posts,
        favoriteListingIds: _favoritesProvider.favoriteListingIds,
        favoriteRoommateIds: _favoritesProvider.favoriteRoommateIds,
        chats: _chatProvider.conversations,
        isAuthenticated: _authProvider.isAuthenticated,
        isGuest: _authProvider.isGuest,
        authMethod: _authProvider.authMethod,
        registeredEmail: _authProvider.registeredEmail,
        registeredPassword: _authProvider.registeredPassword,
      ),
    );
  }
}

class UniNestScope extends InheritedNotifier<Listenable> {
  const UniNestScope({
    super.key,
    required super.notifier,
    required this.userProvider,
    required this.listingProvider,
    required this.roommateProvider,
    required this.favoritesProvider,
    required this.chatProvider,
    required this.authProvider,
    required this.authService,
    required this.firestoreUserService,
    required super.child,
  });

  final UserProvider userProvider;
  final ListingProvider listingProvider;
  final RoommateProvider roommateProvider;
  final FavoritesProvider favoritesProvider;
  final ChatProvider chatProvider;
  final AuthProvider authProvider;
  final AuthService authService;
  final FirestoreUserService firestoreUserService;

  static UniNestScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<UniNestScope>();
    assert(scope != null, 'UniNestScope is missing in the widget tree.');
    return scope!;
  }
}
