import 'package:flutter/material.dart';
import 'package:lili_store/models/profile_model.dart';

class UserProvider extends ChangeNotifier {

  User? user;
  saveProfile(User? value) {
    user = value;
    notifyListeners();
  }

}