class ListingModel {
  const ListingModel({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.imageUrls,
    required this.price,
    required this.location,
    required this.nearbyUniversity,
    required this.distanceKm,
    required this.housingType,
    required this.roommateCount,
    required this.description,
    required this.isVerified,
    required this.isFavorite,
    required this.isUserCreated,
  });

  final String id;
  final String ownerId;
  final String title;
  final List<String> imageUrls;
  final int price;
  final String location;
  final String nearbyUniversity;
  final double distanceKm;
  final String housingType;
  final int roommateCount;
  final String description;
  final bool isVerified;
  final bool isFavorite;
  final bool isUserCreated;

  factory ListingModel.fromMap(Map<String, dynamic> map) {
    return ListingModel(
      id: (map['id'] ?? '') as String,
      ownerId: map['ownerId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      imageUrls: List<String>.from(map['imageUrls'] as List<dynamic>? ?? []),
      price: (map['price'] as num?)?.toInt() ?? 0,
      location: map['location'] as String? ?? '',
      nearbyUniversity: map['nearbyUniversity'] as String? ?? '',
      distanceKm: (map['distanceKm'] as num?)?.toDouble() ?? 0,
      housingType: map['housingType'] as String? ?? '',
      roommateCount: (map['roommateCount'] as num?)?.toInt() ?? 0,
      description: map['description'] as String? ?? '',
      isVerified: map['isVerified'] as bool? ?? false,
      isFavorite: map['isFavorite'] as bool? ?? false,
      isUserCreated: map['isUserCreated'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ownerId': ownerId,
      'title': title,
      'imageUrls': imageUrls,
      'price': price,
      'location': location,
      'nearbyUniversity': nearbyUniversity,
      'distanceKm': distanceKm,
      'housingType': housingType,
      'roommateCount': roommateCount,
      'description': description,
      'isVerified': isVerified,
      'isFavorite': isFavorite,
      'isUserCreated': isUserCreated,
    };
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'id': id,
      'ownerId': ownerId,
      'title': title,
      'imageUrls': imageUrls,
      'price': price,
      'location': location,
      'nearbyUniversity': nearbyUniversity,
      'distanceKm': distanceKm,
      'housingType': housingType,
      'roommateCount': roommateCount,
      'description': description,
      'isVerified': isVerified,
      'isUserCreated': isUserCreated,
    };
  }

  ListingModel copyWith({
    String? id,
    String? ownerId,
    String? title,
    List<String>? imageUrls,
    int? price,
    String? location,
    String? nearbyUniversity,
    double? distanceKm,
    String? housingType,
    int? roommateCount,
    String? description,
    bool? isVerified,
    bool? isFavorite,
    bool? isUserCreated,
  }) {
    return ListingModel(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      title: title ?? this.title,
      imageUrls: imageUrls ?? this.imageUrls,
      price: price ?? this.price,
      location: location ?? this.location,
      nearbyUniversity: nearbyUniversity ?? this.nearbyUniversity,
      distanceKm: distanceKm ?? this.distanceKm,
      housingType: housingType ?? this.housingType,
      roommateCount: roommateCount ?? this.roommateCount,
      description: description ?? this.description,
      isVerified: isVerified ?? this.isVerified,
      isFavorite: isFavorite ?? this.isFavorite,
      isUserCreated: isUserCreated ?? this.isUserCreated,
    );
  }
}
