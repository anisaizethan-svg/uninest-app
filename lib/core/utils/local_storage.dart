import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/chat_conversation_model.dart';
import '../../models/listing_model.dart';
import '../../models/roommate_post_model.dart';
import '../../models/user_model.dart';
import 'mock_listing_images.dart';

class AppLocalSnapshot {
  const AppLocalSnapshot({
    this.user,
    required this.listings,
    required this.roommatePosts,
    required this.favoriteListingIds,
    required this.favoriteRoommateIds,
    required this.chats,
    required this.isAuthenticated,
    required this.isGuest,
    required this.authMethod,
    this.registeredEmail,
    this.registeredPassword,
  });

  final UserModel? user;
  final List<ListingModel> listings;
  final List<RoommatePostModel> roommatePosts;
  final Set<String> favoriteListingIds;
  final Set<String> favoriteRoommateIds;
  final List<ChatConversationModel> chats;
  final bool isAuthenticated;
  final bool isGuest;
  final String authMethod;
  final String? registeredEmail;
  final String? registeredPassword;
}

class LocalStorage {
  static const _userKey = 'uninest_user';
  static const _listingsKey = 'uninest_listings';
  static const _roommatesKey = 'uninest_roommates';
  static const _favoriteListingsKey = 'uninest_favorite_listings';
  static const _favoriteRoommatesKey = 'uninest_favorite_roommates';
  static const _chatsKey = 'uninest_chats';
  static const _isAuthenticatedKey = 'uninest_is_authenticated';
  static const _isGuestKey = 'uninest_is_guest';
  static const _authMethodKey = 'uninest_auth_method';
  static const _registeredEmailKey = 'uninest_registered_email';
  static const _registeredPasswordKey = 'uninest_registered_password';

  static Future<AppLocalSnapshot?> loadSnapshot() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    final listingsJson = prefs.getString(_listingsKey);
    final roommatesJson = prefs.getString(_roommatesKey);
    final chatsJson = prefs.getString(_chatsKey);

    if (listingsJson == null || roommatesJson == null || chatsJson == null) {
      return null;
    }

    return AppLocalSnapshot(
      user: userJson == null
          ? null
          : UserModel.fromMap(jsonDecode(userJson) as Map<String, dynamic>),
      listings: (jsonDecode(listingsJson) as List<dynamic>)
          .map(
            (item) => _normalizeListing(
              ListingModel.fromMap(item as Map<String, dynamic>),
            ),
          )
          .toList(),
      roommatePosts: (jsonDecode(roommatesJson) as List<dynamic>)
          .map(
            (item) => RoommatePostModel.fromMap(item as Map<String, dynamic>),
          )
          .toList(),
      favoriteListingIds: Set<String>.from(
        prefs.getStringList(_favoriteListingsKey) ?? <String>[],
      ),
      favoriteRoommateIds: Set<String>.from(
        prefs.getStringList(_favoriteRoommatesKey) ?? <String>[],
      ),
      chats: (jsonDecode(chatsJson) as List<dynamic>)
          .map(
            (item) => _normalizeConversation(
              ChatConversationModel.fromMap(item as Map<String, dynamic>),
            ),
          )
          .toList(),
      isAuthenticated: prefs.getBool(_isAuthenticatedKey) ?? false,
      isGuest: prefs.getBool(_isGuestKey) ?? false,
      authMethod: prefs.getString(_authMethodKey) ?? 'guest',
      registeredEmail: prefs.getString(_registeredEmailKey),
      registeredPassword: prefs.getString(_registeredPasswordKey),
    );
  }

  static Future<void> saveSnapshot(AppLocalSnapshot snapshot) async {
    final prefs = await SharedPreferences.getInstance();
    if (snapshot.user == null) {
      await prefs.remove(_userKey);
    } else {
      await prefs.setString(_userKey, jsonEncode(snapshot.user!.toMap()));
    }
    await prefs.setString(
      _listingsKey,
      jsonEncode(snapshot.listings.map((item) => item.toMap()).toList()),
    );
    await prefs.setString(
      _roommatesKey,
      jsonEncode(snapshot.roommatePosts.map((item) => item.toMap()).toList()),
    );
    await prefs.setString(
      _chatsKey,
      jsonEncode(snapshot.chats.map((item) => item.toMap()).toList()),
    );
    await prefs.setStringList(
      _favoriteListingsKey,
      snapshot.favoriteListingIds.toList(),
    );
    await prefs.setStringList(
      _favoriteRoommatesKey,
      snapshot.favoriteRoommateIds.toList(),
    );
    await prefs.setBool(_isAuthenticatedKey, snapshot.isAuthenticated);
    await prefs.setBool(_isGuestKey, snapshot.isGuest);
    await prefs.setString(_authMethodKey, snapshot.authMethod);
    if (snapshot.registeredEmail != null) {
      await prefs.setString(_registeredEmailKey, snapshot.registeredEmail!);
    } else {
      await prefs.remove(_registeredEmailKey);
    }
    if (snapshot.registeredPassword != null) {
      await prefs.setString(
        _registeredPasswordKey,
        snapshot.registeredPassword!,
      );
    } else {
      await prefs.remove(_registeredPasswordKey);
    }
  }

  static ChatConversationModel _normalizeConversation(
    ChatConversationModel conversation,
  ) {
    final normalizedName = conversation.participantName.replaceAll(
      'UniNest Bot',
      _fallbackNameForType(conversation.type),
    );
    final normalizedSubtitle = conversation.subtitle
        .replaceAll('Roommate assistant for ', '')
        .replaceAll('Listing assistant for ', '');

    final normalizedMessages = conversation.messages
        .map(
          (message) => message.copyWith(
            text: message.text
                .replaceAll('UniNest Bot here. ', '')
                .replaceAll('UniNest Bot: ', '')
                .replaceAll('Hi! I am UniNest Bot. ', ''),
          ),
        )
        .toList();

    return conversation.copyWith(
      participantName: normalizedName,
      subtitle: normalizedSubtitle,
      messages: normalizedMessages,
    );
  }

  static String _fallbackNameForType(String type) {
    return type == 'listing' ? 'Host' : 'Student';
  }

  static ListingModel _normalizeListing(ListingModel listing) {
    if (listing.imageUrls.isNotEmpty) {
      return listing;
    }

    return listing.copyWith(
      imageUrls: MockListingImages.forListingId(listing.id),
    );
  }
}
