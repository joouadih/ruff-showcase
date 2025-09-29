import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:ruff/https/RequestsConst.dart';
import 'package:ruff/models/Owner.dart';

class ProfileRequests {
  /// Fetch profile of User
  static Future<Owner?> fetchProfile(String userID, String token) async {
    final response = await http.get(
      Uri.parse("${RequestsConst().API_PROFILE_INFO}/$userID"),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token', // assuming auth token needed
      },
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> json = jsonDecode(response.body);

      return Owner.fromJson(json['user']);
    } else {
      return null;
    }
  }
}
