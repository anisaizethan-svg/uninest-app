class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.university,
    required this.avatarUrl,
    required this.gender,
    required this.budgetMin,
    required this.budgetMax,
    required this.preferredLocation,
    required this.roommatePreference,
    required this.bio,
    required this.isVerified,
    required this.isProfileCompleted,
  });

  final String id;
  final String name;
  final String email;
  final String university;
  final String avatarUrl;
  final String gender;
  final int budgetMin;
  final int budgetMax;
  final String preferredLocation;
  final String roommatePreference;
  final String bio;
  final bool isVerified;
  final bool isProfileCompleted;

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: (map['id'] ?? map['uid'] ?? '') as String,
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      university: map['university'] as String? ?? '',
      avatarUrl: map['avatarUrl'] as String? ?? '',
      gender: map['gender'] as String? ?? '',
      budgetMin: map['budgetMin'] as int? ?? 0,
      budgetMax: map['budgetMax'] as int? ?? 0,
      preferredLocation: map['preferredLocation'] as String? ?? '',
      roommatePreference: map['roommatePreference'] as String? ?? '',
      bio: map['bio'] as String? ?? '',
      isVerified: map['isVerified'] as bool? ?? false,
      isProfileCompleted: map['isProfileCompleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'uid': id,
      'name': name,
      'email': email,
      'university': university,
      'avatarUrl': avatarUrl,
      'gender': gender,
      'budgetMin': budgetMin,
      'budgetMax': budgetMax,
      'preferredLocation': preferredLocation,
      'roommatePreference': roommatePreference,
      'bio': bio,
      'isVerified': isVerified,
      'isProfileCompleted': isProfileCompleted,
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? university,
    String? avatarUrl,
    String? gender,
    int? budgetMin,
    int? budgetMax,
    String? preferredLocation,
    String? roommatePreference,
    String? bio,
    bool? isVerified,
    bool? isProfileCompleted,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      university: university ?? this.university,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      gender: gender ?? this.gender,
      budgetMin: budgetMin ?? this.budgetMin,
      budgetMax: budgetMax ?? this.budgetMax,
      preferredLocation: preferredLocation ?? this.preferredLocation,
      roommatePreference: roommatePreference ?? this.roommatePreference,
      bio: bio ?? this.bio,
      isVerified: isVerified ?? this.isVerified,
      isProfileCompleted: isProfileCompleted ?? this.isProfileCompleted,
    );
  }
}
