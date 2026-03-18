class RoommatePostModel {
  const RoommatePostModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.budget,
    required this.university,
    required this.preferredArea,
    required this.genderPreference,
    required this.habits,
    required this.bio,
    required this.isVerified,
    required this.isFavorite,
    required this.isUserCreated,
  });

  final String id;
  final String userId;
  final String name;
  final int budget;
  final String university;
  final String preferredArea;
  final String genderPreference;
  final String habits;
  final String bio;
  final bool isVerified;
  final bool isFavorite;
  final bool isUserCreated;

  factory RoommatePostModel.fromMap(Map<String, dynamic> map) {
    return RoommatePostModel(
      id: (map['id'] ?? '') as String,
      userId: map['userId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      budget: (map['budget'] as num?)?.toInt() ?? 0,
      university: map['university'] as String? ?? '',
      preferredArea: map['preferredArea'] as String? ?? '',
      genderPreference: map['genderPreference'] as String? ?? '',
      habits: map['habits'] as String? ?? '',
      bio: map['bio'] as String? ?? '',
      isVerified: map['isVerified'] as bool? ?? false,
      isFavorite: map['isFavorite'] as bool? ?? false,
      isUserCreated: map['isUserCreated'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'budget': budget,
      'university': university,
      'preferredArea': preferredArea,
      'genderPreference': genderPreference,
      'habits': habits,
      'bio': bio,
      'isVerified': isVerified,
      'isFavorite': isFavorite,
      'isUserCreated': isUserCreated,
    };
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'budget': budget,
      'university': university,
      'preferredArea': preferredArea,
      'genderPreference': genderPreference,
      'habits': habits,
      'bio': bio,
      'isVerified': isVerified,
      'isUserCreated': isUserCreated,
    };
  }

  RoommatePostModel copyWith({
    String? id,
    String? userId,
    String? name,
    int? budget,
    String? university,
    String? preferredArea,
    String? genderPreference,
    String? habits,
    String? bio,
    bool? isVerified,
    bool? isFavorite,
    bool? isUserCreated,
  }) {
    return RoommatePostModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      budget: budget ?? this.budget,
      university: university ?? this.university,
      preferredArea: preferredArea ?? this.preferredArea,
      genderPreference: genderPreference ?? this.genderPreference,
      habits: habits ?? this.habits,
      bio: bio ?? this.bio,
      isVerified: isVerified ?? this.isVerified,
      isFavorite: isFavorite ?? this.isFavorite,
      isUserCreated: isUserCreated ?? this.isUserCreated,
    );
  }
}
