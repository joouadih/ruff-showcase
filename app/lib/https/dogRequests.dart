import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:ruff/https/RequestsConst.dart';
import 'package:ruff/models/Dog.dart';
import 'dart:io';

class DogRequest {
  /// Create a new dog
  static Future<http.Response> createDog({
    required String name,
    required String breed,
    required List<String> attributes,
    required File profileImage,
    required String token,
  }) async {
    final uri = Uri.parse(RequestsConst().API_DOG_CREATE);

    // Convert file to base64
    final bytes = await profileImage.readAsBytes();
    final base64Image = base64Encode(bytes);

    // Determine MIME type from file extension
    final extension = profileImage.path.split('.').last.toLowerCase();
    final mimeType = 'image/$extension';

    final dataUri = 'data:$mimeType;base64,$base64Image';

    final body = jsonEncode({
      'name': name,
      'breed': breed,
      'attributes': attributes,
      'profileImage': dataUri, // Send base64, backend saves file
      "location": {"lat": 40.7128, "lng": -74.0060},
    });

    return http.post(
      uri,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: body,
    );
  }

  /// Fetch nearby dogs using latitude and longitude
  static Future<List<Dog>> fetchNearby(
    double lat,
    double lng,
    String token,
  ) async {
    final response = await http.post(
      Uri.parse(RequestsConst().API_SWIPE_NEARBY),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token', // assuming auth token needed
      },
      body: jsonEncode({'lat': lat.toString(), 'lng': lng.toString()}),
    );

    if (response.statusCode == 200) {
      final List<dynamic> dogsJson = jsonDecode(response.body);
      return dogsJson.map((json) => Dog.fromJson(json)).toList();
    } else {
      print('Failed to fetch nearby dogs: ${response.statusCode}');
      return [];
    }
  }

  /// Swipe a dog: like = true, dislike = false
  static Future<bool> swipeDog(String dogId, bool like, String token) async {
    final response = await http.post(
      Uri.parse("${RequestsConst().API_SWIPE_LIKE}/$dogId"),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'like': like}),
    );

    print(Uri.parse("${RequestsConst().API_SWIPE_LIKE}/$dogId"));
    print(response.body);

    if (response.statusCode == 201) {
      return true; // swipe successful
    } else {
      print('Failed to swipe dog: ${response.statusCode}');
      return false;
    }
  }
}
