import 'package:flutter/foundation.dart';

class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider({
    Set<String>? favoriteListingIds,
    Set<String>? favoriteRoommateIds,
  }) : _favoriteListingIds = favoriteListingIds ?? <String>{},
       _favoriteRoommateIds = favoriteRoommateIds ?? <String>{};

  final Set<String> _favoriteListingIds;
  final Set<String> _favoriteRoommateIds;

  Set<String> get favoriteListingIds => Set.unmodifiable(_favoriteListingIds);
  Set<String> get favoriteRoommateIds => Set.unmodifiable(_favoriteRoommateIds);

  bool isListingFavorite(String id) => _favoriteListingIds.contains(id);
  bool isRoommateFavorite(String id) => _favoriteRoommateIds.contains(id);

  void toggleListing(String id) {
    if (!_favoriteListingIds.add(id)) {
      _favoriteListingIds.remove(id);
    }
    notifyListeners();
  }

  void toggleRoommate(String id) {
    if (!_favoriteRoommateIds.add(id)) {
      _favoriteRoommateIds.remove(id);
    }
    notifyListeners();
  }

  void removeListing(String id) {
    _favoriteListingIds.remove(id);
    notifyListeners();
  }

  void removeRoommate(String id) {
    _favoriteRoommateIds.remove(id);
    notifyListeners();
  }
}
