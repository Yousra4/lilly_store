import 'package:flutter/material.dart';
class AdminProvider extends ChangeNotifier {
  String isChosen = "";
  changingIsChosen(String choice) {
    isChosen = choice;
    notifyListeners();
  }

  String role = "";
  changingRoleData(String? choice) {
    role = choice!;
    notifyListeners();
  }


}
