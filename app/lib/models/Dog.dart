import 'package:ruff/https/RequestsConst.dart';

class Dog {
  final String id;
  final String name;
  final String breed;
  final String imageUrl;
  final List<String>? images;
  final List<String>? attributes;
  final String? ownerId;
  final Map<String, dynamic>? location;
  final String? bio;

  Dog({
    required this.id,
    required this.name,
    required this.breed,
    required this.imageUrl,
    this.images,
    this.attributes,
    this.ownerId,
    this.location,
    this.bio,
  });

  factory Dog.fromJson(Map<String, dynamic> json) {
    String rawImage = json['profileImage'] as String? ?? '';

    // If profileImage does not start with http/https, prepend base API URL
    String imageUrl = rawImage.startsWith('http')
        ? rawImage
        : '${RequestsConst.DOMAIN_URL}${rawImage.replaceFirst(RegExp(r'^/'), '')}';

    return Dog(
      id: json['_id'] as String,
      name: json['name'] as String,
      breed:
          (((json['breed'] ?? "")
                  as String) // Fucntion to capitalize first letter
              .replaceAll('-', ' ')
              .split(' ')
              .map(
                (w) => w.isEmpty
                    ? w
                    : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}',
              )
              .join(' ')),
      attributes: (json['attributes'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      imageUrl: imageUrl,
      images: json['images'] != null ? List<String>.from(json['images']) : null,
      ownerId: json['owner'] as String?,
      location: json['location'] as Map<String, dynamic>?,
      bio: json['bio'] as String?,
    );
  }
}
