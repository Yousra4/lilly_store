import 'package:flutter/material.dart';
class AuthProvider extends ChangeNotifier {
  bool isAuth = false;
  changingIsAuth(bool auth) {
    isAuth = auth;
    notifyListeners();
  }
}
