import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:lili_store/models/address_model.dart';
import 'package:lili_store/models/cart_model.dart';
import 'package:lili_store/models/menu_model.dart';
import 'package:lili_store/models/profile_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ServiceController {
  User? user;
  List<User>? users = [];
  CartModel? cartModel;
  AddressModel? addressModel;
  MenuModel? menuModel;

  Future loadData() async {
    var data = await rootBundle.loadString("assets/product_menu.json");
    menuModel = MenuModel.fromJson(json.decode(data));

  }

  void saveUserToSharedPref(String userData) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var myData = await prefs.getStringList('userData');
    if (myData != null) {
      myData.add(userData);

    } else{
      myData = [userData];
    }
    await prefs.setStringList('userData', myData);
  }
  void updateUserToSharedPref(String user1,User obj) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? myData = await prefs.getStringList('userData');
    List<String> newData = [];
    if (myData != null) {
      myData.forEach((element) {
        user =  UserFromJson(element);
        if(user!.email == obj.email){
          print(element);
          print(user1);
          newData.add(user1);
        }else{
          newData.add(element);
        }
      });
      print(newData);

    }
    await prefs.setStringList('userData', newData);
  }

  Future loadUserFromSharedPref() async {

    SharedPreferences prefs = await SharedPreferences.getInstance();
    var myData = prefs.getStringList('userData');
    if (myData != null) {
      myData.forEach((element) {
        user =  UserFromJson(element);
        users!.add(user!);
      });
      return true;
    }
    else {
      return false;
    }
  }

  void saveAddressToSharedPref(String key,String addressData) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print(key);
    print(addressData);

    await prefs.setString(key, addressData);
  }

  Future loadAddressFromSharedPref(String key) async {

    print(key);
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var myData = prefs.getString(key);
    print(myData);
    if (myData != null) {
      print(121);
      addressModel = addressModelFromJson(myData);
      return true;
    }
    else {
      return false;
    }
  }

  saveLoggedIn(String loggedIn) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'loggedIn';
    prefs.setString(key, loggedIn);
  }


  Future<String?> readLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'loggedIn';
    final value = prefs.getString(key);
    return value;
  }

  Future removeLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'loggedIn';
    prefs.remove(key);

  }


  void saveCardToSharedPref(String userData) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('CardData', userData);
  }

  Future loadCardFromSharedPref() async {

    SharedPreferences prefs = await SharedPreferences.getInstance();
    var myData = prefs.getString('CardData');
    if (myData != null) {
      cartModel =  cartModelFromJson(myData);
      print(myData);
      return true;
    }
    else {
      return false;
    }
  }

  Future removeCard() async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'CardData';
    prefs.remove(key);

  }

  void saveTrackToSharedPref(String userData) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('TrackData', userData);
  }

  Future loadTrackFromSharedPref() async {

    SharedPreferences prefs = await SharedPreferences.getInstance();
    var myData = prefs.getString('TrackData');
    if (myData != null) {
      cartModel =  cartModelFromJson(myData);
      return true;
    }
    else {
      return false;
    }
  }

  Future removeTrack() async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'TrackData';
    prefs.remove(key);

  }

  _saveId(int token) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'user_id';
    final value = token;
    prefs.setInt(key, value);
  }

  Future<int?> readId() async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'user_id';
    final value = prefs.getInt(key);
    return value;
  }



}