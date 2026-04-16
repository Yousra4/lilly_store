import 'package:flutter/material.dart';
class ModelHud extends ChangeNotifier {
  bool isLoading = false;
  changingIsLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }
}
