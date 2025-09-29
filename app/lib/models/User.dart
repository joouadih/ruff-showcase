enum UserType { private, shelter, business, buyer }

UserType userTypeFromString(String type) {
  switch (type) {
    case 'Private':
      return UserType.private;
    case 'Shelter':
      return UserType.shelter;
    case 'Business':
      return UserType.business;
    case 'Buyer':
      return UserType.buyer;
    default:
      throw ArgumentError('Invalid user type: $type');
  }
}

class User {
  final String id;
  final String username;
  final String profileImage;
  final String? headerImage;
  final String? bio;
  final List<String> attributes;
  final bool isSeller;
  final bool? isCert;
  final String? sellerType;

  User({
    required this.id,
    required this.username,
    required this.profileImage,
    this.headerImage,
    this.bio,
    this.attributes = const [],
    this.isSeller = false,
    this.isCert,
    this.sellerType,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] as String,
      username: json['username'] as String,
      profileImage: json['profileImage'] as String,
      headerImage: json['headerImage'] as String?,
      bio: json['bio'] as String?,
      attributes:
          (json['attributes'] as List<dynamic>?)
              ?.map((attr) => attr.toString())
              .toList() ??
          [],
      isSeller: json['role'] == 'owner',
    );
  }
}
