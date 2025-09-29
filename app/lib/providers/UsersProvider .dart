import 'package:flutter/material.dart';
import 'package:ruff/models/Owner.dart';

class UsersProvider with ChangeNotifier {
  final List<Owner> _users = [];

  List<Owner> get users => List.unmodifiable(_users);

  void addUser(Owner user) {
    _users.add(user);
    notifyListeners();
  }

  void addUsers(List<Owner> newUsers) {
    _users.addAll(newUsers);
    notifyListeners();
  }

  void removeUser(Owner user) {
    _users.remove(user);
    notifyListeners();
  }

  void clearUsers() {
    _users.clear();
    notifyListeners();
  }

  void setUsers(List<Owner> users) {
    _users
      ..clear()
      ..addAll(users);
    notifyListeners();
  }

  Owner? getUserById(String id) {
    try {
      return _users.firstWhere((u) => u.id == id);
    } catch (e) {
      return null;
    }
  }
}
