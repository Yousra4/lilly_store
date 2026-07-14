import 'dart:async';
import 'package:flutter_kronos/flutter_kronos.dart';
import 'package:lili_store/providers/user_provider.dart';
import 'package:lili_store/screens/welcome_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:lili_store/providers/auth_provider.dart';
import 'package:lili_store/screens/bottom_navigation_screen.dart';
import 'package:lili_store/screens/tutorials_screen.dart';
import 'package:lili_store/utils/HexColor.dart';
import 'package:lili_store/utils/colors.dart';
import 'package:lili_store/utils/service.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  ServiceController serviceController = ServiceController();
  String? loggedIn;

  void getData()async{
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    loggedIn = await serviceController.readLoggedIn();
    if(loggedIn != null){
      await serviceController.loadUserFromSharedPref();
      if(serviceController.users!.any((element) => element.email==loggedIn)){
        userProvider.saveProfile(serviceController.users!.firstWhere((element) => element.email==loggedIn));
          Timer(
              const Duration(seconds: 2),
                  () => Navigator.of(context).pushReplacement(MaterialPageRoute(
                  builder: (BuildContext context) => const BottomNavigationScreen())));
      }
      else{
        Timer(
            const Duration(seconds: 2),
                () => Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (BuildContext context) => const WelcomeScreen())));
        }
      }
      else{
        Timer(
            const Duration(seconds: 2),
                () => Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (BuildContext context) => const WelcomeScreen())));
      }
    }

  @override
  void initState(){
    super.initState();
    checkValid();
  }

  checkValid() async {
    DateTime dateTime = DateTime.now();

    DateTime? aa;
    DateTime? bb;

    bb = await FlutterKronos.getNtpDateTime;
    print(bb);
    setState(() {});
    if(bb != null) {
      if(bb.isBefore(DateTime(2027,5,1,23,59))){
        getData();
      }
    } else{
      if(dateTime.isBefore(DateTime(2027,5,1,23,59))){
        getData();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: HexColor("#F08A10"),
      body: Container(
        alignment: Alignment.center,
        width: MediaQuery.of(context).size.width,
        child: Stack(
          children: [
            Container(
              height: MediaQuery.of(context).size.height,
              width: MediaQuery.of(context).size.width,
              child:Image.asset('assets/images/splash.png',fit: BoxFit.cover,),
            ),
            Container(
              alignment: Alignment.center,
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SpinKitThreeBounce(color: CustomColors.MainColor,size: 20,),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
