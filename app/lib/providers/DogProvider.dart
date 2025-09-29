import 'package:flutter/material.dart';
import 'package:ruff/models/Dog.dart';

class DogProvider with ChangeNotifier {
  List<Dog> _dogs = [];

  List<Dog> get dogs => _dogs;

  int _swipeCounter = 0;

  void setDogs(List<Dog> dogs) {
    _dogs = dogs;
    notifyListeners();
  }

  void addDog(Dog dog) {
    _dogs.add(dog);
    notifyListeners();
  }

  void removeDog(Dog dog) {
    _dogs.removeWhere((d) => d.id == dog.id);
    _swipeCounter += 1;
    notifyListeners();
  }

  void clearDogs() {
    _dogs.clear();
    notifyListeners();
  }

  int howManySwiped() {
    return _swipeCounter;
  }
}
