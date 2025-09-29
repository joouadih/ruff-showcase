import 'package:flutter/material.dart';
import 'package:ruff/models/User.dart';

class DogOwnerProvider with ChangeNotifier {
  List<User> _owners = [];

  List<User> get owners => _owners;

  void setOwners(List<User> owners) {
    _owners = owners;
    notifyListeners();
  }

  void addOwner(User owner) {
    _owners.add(owner);
    notifyListeners();
  }

  void removeOwner(User owner) {
    _owners.removeWhere((u) => u.id == owner.id);
    notifyListeners();
  }

  void clearOwners() {
    _owners.clear();
    notifyListeners();
  }
}
