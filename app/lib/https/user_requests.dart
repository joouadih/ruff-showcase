import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:ruff/https/RequestsConst.dart';
import 'package:ruff/models/User.dart';

class UserLogin {
  final User user;
  final String token;

  UserLogin({required this.user, required this.token});
}

class UserRequest {
  static Future<UserLogin?> login(String username, String password) async {
    final response = await http.post(
      Uri.parse(RequestsConst().API_AUTH_LOGIN),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final user = json['user'];
      final token = json['token'];

      return UserLogin(user: User.fromJson(user), token: token);
    } else {
      return null;
    }
  }

  static Future<User?> verify(String token) async {
    final response = await http.post(
      Uri.parse(RequestsConst().API_AUTH_VERIFY),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{'token': token}),
    );

    if (response.statusCode == 200) {
      final user = jsonDecode(response.body)['user'];

      return User.fromJson(user);
    } else if (response.statusCode == 401) {
      return null;
    } else {
      return null;
    }
  }
}
