enum OwnerType { private, shelter, business, buyer }

class Owner {
  final String id;
  final String username;
  final String profileImage;
  final String? headerImage;
  final String? bio;
  final List<String> attributes;
  final bool isSeller;
  final bool isCert;
  final OwnerType? sellerType;

  Owner({
    required this.id,
    required this.username,
    required this.profileImage,
    this.headerImage,
    this.bio,
    this.attributes = const [],
    this.isSeller = false,
    this.isCert = false,
    this.sellerType,
  });

  static OwnerType userTypeFromString(String type) {
    switch (type) {
      case 'Private':
        return OwnerType.private;
      case 'Shelter':
        return OwnerType.shelter;
      case 'Business':
        return OwnerType.business;
      case 'Buyer':
        return OwnerType.buyer;
      default:
        throw ArgumentError('Invalid user type: $type');
    }
  }

  static String fromTypeToString(OwnerType type) {
    switch (type) {
      case OwnerType.private:
        return 'Private';
      case OwnerType.shelter:
        return 'Shelter';
      case OwnerType.business:
        return 'Business';
      case OwnerType.buyer:
        return 'Buyer';
    }
  }

  factory Owner.fromJson(Map<String, dynamic> json) {
    return Owner(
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
      isSeller: json['type'] == 'Seller' || json['isSeller'] == true,
      sellerType: json['type'] != null
          ? userTypeFromString(json['type'])
          : null,
      isCert: json['isCertified'] != null
          ? json['isCertified'] ==
                "true" // Fix API to send boolean as integer
          : false,
    );
  }
}
