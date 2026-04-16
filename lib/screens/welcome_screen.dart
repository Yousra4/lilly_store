import 'dart:io';

import 'package:flutter/material.dart';
import 'package:lili_store/providers/user_provider.dart';
import 'package:lili_store/screens/bottom_navigation_screen.dart';
import 'package:lili_store/screens/dimention_screen.dart';
import 'package:lili_store/screens/login-screen.dart';
import 'package:lili_store/screens/register_screen.dart';
import 'package:lili_store/utils/colors.dart';
import 'package:lili_store/utils/service.dart';
import 'package:lili_store/widgets/custom_button.dart';
import 'package:provider/provider.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({Key? key}) : super(key: key);

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  ServiceController serviceController = ServiceController();

  final List<String> values_social = [
    "social",
    "social@gmail.com",
    "mobile",
    "password",
  ];

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: (){
        if(Navigator.canPop(context)){
          return Future.value(true);
        }else{
          exit(0);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.orange,
        body: Stack(
          children: [
            Container(
              height: MediaQuery.of(context).size.height,
              width: MediaQuery.of(context).size.width,
              child:Image.asset('assets/images/welcome.png',fit: BoxFit.cover,),
            ),
            Container(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height/4,),
                  Center(
                      child: Padding(
                          padding: const EdgeInsets.only(left: 80,right: 80),
                      child: CustomButton(
                      onPressed: (){
                        Navigator.push(context,PageRouteBuilder(
                          pageBuilder: (c, a1, a2) => const SignUpScreen(),
                          transitionsBuilder: (context, animation, secondaryAnimation, child) {
                            return FadeTransition(
                              opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                              child: child,
                            );
                          },
                          transitionDuration: Duration(milliseconds: 300),
                        ));
                      }, text: 'REGISTER'),)
                  ),

                  SizedBox(height: 10,),
                  Center(
                    child: Padding(
                        padding: const EdgeInsets.only(left: 80,right: 80),
                      child: CustomButton(
                      onPressed: (){
                        Navigator.push(context,PageRouteBuilder(
                          pageBuilder: (c, a1, a2) => LoginScreen(),
                          transitionsBuilder: (context, animation, secondaryAnimation, child) {
                            return FadeTransition(
                              opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                              child: child,
                            );
                          },
                          transitionDuration: Duration(milliseconds: 300),
                        ));
                      },
                      text: 'LOGIN'))
                  ),
                  SizedBox(height: 10,),
                  Center(
                    child: Padding(
                        padding: const EdgeInsets.only(left: 80,right: 80),
                      child: CustomButton(
                      onPressed: (){
                        final userProvider = Provider.of<UserProvider>(context, listen: false);
                        userProvider.saveProfile(null);
                        Navigator.pushAndRemoveUntil(context,PageRouteBuilder(

                          pageBuilder: (c, a1, a2) => BottomNavigationScreen(),
                          transitionsBuilder: (context, animation, secondaryAnimation, child) {
                            return FadeTransition(
                              opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                              child: child,
                            );
                          },
                          transitionDuration: Duration(milliseconds: 300),
                        ),(Route<dynamic> route) => false);
                      },
                      text: 'Skip for Now')),
                  ),
                  SizedBox(height: 10,),
                  Center(child: Text('Sign in with',style: TextStyle(fontSize: 12,color: CustomColors.white),)),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [

                      GestureDetector(
                        onTap: ()async{
                          await serviceController.loadUserFromSharedPref();

                          if(serviceController.users!.any((element) => element.email=="lily@gmail.com")){
                            final userProvider = Provider.of<UserProvider>(context, listen: false);
                            userProvider.saveProfile(serviceController.users!.firstWhere((element) => element.email=="lily@gmail.com"));

                            Navigator.pushAndRemoveUntil(context,PageRouteBuilder(

                              pageBuilder: (c, a1, a2) => BottomNavigationScreen(),
                              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                return FadeTransition(
                                  opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                  child: child,
                                );
                              },
                              transitionDuration: Duration(milliseconds: 300),
                            ),(Route<dynamic> route) => false);

                          }else{
                            Navigator.push(context,PageRouteBuilder(

                              pageBuilder: (c, a1, a2) => DimensionScreen(name: 'Lily',email: 'lily@gmail.com',phone: '',password: null,),
                              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                return FadeTransition(
                                  opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                  child: child,
                                );
                              },
                              transitionDuration: Duration(milliseconds: 300),
                            ));
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(2.0),
                          child: Container(
                            height: 56,
                            width: 56,
                            padding: EdgeInsets.all(6),
                            alignment: Alignment.center,
                            child: Image.asset('assets/icons/google_icon.png'),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: ()async{
                          await serviceController.loadUserFromSharedPref();

                          if(serviceController.users!.any((element) => element.email=="lily@gmail.com")){

                            final userProvider = Provider.of<UserProvider>(context, listen: false);
                            userProvider.saveProfile(serviceController.users!.firstWhere((element) => element.email=="lily@gmail.com"));
                            Navigator.pushAndRemoveUntil(context,PageRouteBuilder(

                              pageBuilder: (c, a1, a2) => BottomNavigationScreen(),
                              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                return FadeTransition(
                                  opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                  child: child,
                                );
                              },
                              transitionDuration: Duration(milliseconds: 300),
                            ),(Route<dynamic> route) => false);

                          }else{
                            Navigator.push(context,PageRouteBuilder(

                              pageBuilder: (c, a1, a2) => DimensionScreen(name: 'Lily',email: 'lily@gmail.com',phone: '',password: null,),
                              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                return FadeTransition(
                                  opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                  child: child,
                                );
                              },
                              transitionDuration: Duration(milliseconds: 300),
                            ));
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(2.0),
                          child: Container(
                            height: 56,
                            width: 56,
                            padding: EdgeInsets.all(6),
                            // decoration: BoxDecoration(
                            //     image: DecorationImage(
                            //       image: AssetImage('assets/icon_images/social_login_pane.png'),
                            //     )
                            // ),
                            alignment: Alignment.center,
                            child: Image.asset('assets/icons/facebook_icon.png'),
                          ),
                        ),
                      )
                    ],
                  ),

                  SizedBox(height: 60,)
                ],
              ),
            ),
          ],
        ),

      ),
    );
  }
}
