import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:lili_store/models/profile_model.dart';
import 'package:lili_store/providers/user_provider.dart';
import 'package:lili_store/screens/dimention_screen.dart';
import 'package:lili_store/screens/privacy_policy.dart';
import 'package:lili_store/screens/welcome_screen.dart';
import 'package:lili_store/widgets/custom_text_field.dart';
import 'package:lili_store/providers/model_hud.dart';
import 'package:lili_store/screens/bottom_navigation_screen.dart';
import 'package:lili_store/screens/register_screen.dart';
import 'package:lili_store/utils/colors.dart';
import 'package:lili_store/utils/service.dart';
import 'package:lili_store/widgets/custom_button.dart';
import 'package:lili_store/widgets/my_alert_dialog.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:panara_dialogs/panara_dialogs.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  ServiceController serviceController = ServiceController();
  GlobalKey<FormState> _globalKey = GlobalKey<FormState>();
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  String email = '';
  String password = '';
  bool checkedValue = false;
  final List<String> values_social = [
    "social",
    "social@gmail.com",
    "mobile",
    "password",
  ];

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    return WillPopScope(
      onWillPop: (){
        if(Navigator.canPop(context)){
          return Future.value(true);
        }else{
          Navigator.pushAndRemoveUntil(context,PageRouteBuilder(

            pageBuilder: (c, a1, a2) => WelcomeScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                child: child,
              );
            },
            transitionDuration: Duration(milliseconds: 300),
          ),(Route<dynamic> route) => false);
          return Future.value(false);
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: CustomColors.MainColor,
        body: Stack(
          children: [
            Container(
              height: MediaQuery.of(context).size.height,
              width: MediaQuery.of(context).size.width,
              child: Image.asset('assets/images/basic_purple.jpg',fit: BoxFit.fill),
            ),
            Container(
              height: MediaQuery.of(context).size.height,
              width: MediaQuery.of(context).size.width,
              decoration: BoxDecoration(
                border: Border.all(
                  width: 2,
                  color: CustomColors.MainColor
                )
                // image: DecorationImage(
                //     image: AssetImage('assets/images/basic_purple.jpg'),
                //     fit: BoxFit.fill
                // ),
              ),
              child: ModalProgressHUD(
                inAsyncCall: Provider.of<ModelHud>(context).isLoading,
                progressIndicator: SpinKitDoubleBounce(
                  color: CustomColors.MainColor,
                ),
                child: Container(
                  height: MediaQuery.of(context).size.height,
                  // decoration: decorationLogin,
                  child: SingleChildScrollView(
                    child: Form(
                      key: _globalKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(height: height*0.06,),
                          GestureDetector(
                              onTap: (){
                                if(Navigator.canPop(context)){
                                  Navigator.pop(context);
                                }else{
                                  Navigator.pushAndRemoveUntil(context,PageRouteBuilder(

                                    pageBuilder: (c, a1, a2) => WelcomeScreen(),
                                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                      return FadeTransition(
                                        opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                        child: child,
                                      );
                                    },
                                    transitionDuration: Duration(milliseconds: 300),
                                  ),(Route<dynamic> route) => false);
                                }

                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  CustomBack(),
                                  Center(child: Text('LOGIN',style: TextStyle(fontSize: 18,fontWeight: FontWeight.w600,color: CustomColors.white),)),
                                  SizedBox(width: 90,),
                                ],
                              ),),
                          SizedBox(height: height*0.08,),

                          CustomTextField(
                            hint: "Email",
                            textInputType: TextInputType.emailAddress,
                            onClick: (val) {
                              email = val!;
                            },
                          ),
                          SizedBox(height: 24,),

                          CustomTextField(
                            hint: "Password",
                            textInputType: TextInputType.visiblePassword,
                            onClick: (val) {
                              password = val!;
                            },
                          ),
                          SizedBox(height: 8,),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal:16.0),
                            child: Row(
                              children: [
                                GestureDetector(
                                    onTap: (){
                                      setState(() {
                                        checkedValue = !checkedValue;
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Icon(checkedValue?Icons.check_circle_outline:Icons.circle_outlined,color: CustomColors.white,),
                                    )),
                                Text('Remember me',style: TextStyle(fontSize: 12,color: CustomColors.white),)
                              ],
                            ),
                          ),

                          SizedBox(height: 16,),

                          Center(child: CustomButton(
                              color: CustomColors.SecondColor,
                              onPressed: (){
                                FocusManager.instance.primaryFocus?.unfocus();

                                _validate(context);
                                // Navigator.push(context, MaterialPageRoute(builder: (context)=>BottomNavigationScreen()));
                              },
                              text: 'LOGIN'
                          )),
                          SizedBox(height: 16,),
                          // GestureDetector(
                          //   onTap: ()async{
                          //       await serviceController.loadUserFromSharedPref();
                          //       if(serviceController.user!=null){
                          //         PanaraInfoDialog.show(
                          //           context,
                          //           title: "Alert",
                          //           message: "You have registered account",
                          //           color: CustomColors.MainColor,
                          //
                          //           panaraDialogType: PanaraDialogType.custom,
                          //           barrierDismissible: false,
                          //           buttonText: 'Ok', onTapDismiss: () {
                          //           Navigator.pop(context);
                          //         }, // optional parameter (default is true)
                          //         );
                          //       }else{
                          //         Navigator.push(context,PageRouteBuilder(
                          //
                          //           pageBuilder: (c, a1, a2) => SignUpScreen(),
                          //           transitionsBuilder: (context, animation, secondaryAnimation, child) {
                          //             return FadeTransition(
                          //               opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                          //               child: child,
                          //             );
                          //           },
                          //           transitionDuration: Duration(milliseconds: 300),
                          //         ));
                          //
                          //       }
                          //   },
                          //   child: Row(
                          //     mainAxisAlignment: MainAxisAlignment.center,
                          //     children: [
                          //       Text('Don\'t have account? ',style: TextStyle(fontSize: 12,color: CustomColors.black),),
                          //       Text('Sign up now',style: TextStyle(fontSize: 12,fontWeight: FontWeight.w600,color: CustomColors.MainColor),)
                          //     ],
                          //   ),
                          // ),
                          // SizedBox(height: 12,),
                          // Center(child: Text('Sign in with',style: TextStyle(fontSize: 12,color: CustomColors.offWhite),)),
                          SizedBox(height: 10,),
                          Center(child: CustomButton(
                            color: CustomColors.SecondColor,
                              onPressed: (){
                                Navigator.push(context, MaterialPageRoute(builder: (context)=>SignUpScreen()));
                              },
                              text: 'REGISTER'
                          )),
                          //PRIVACY POLICE
                          // Center(child:
                          // RichText(
                          //     text: TextSpan(text: 'By creating an account, you agree to our',style: TextStyle(color: CustomColors.offWhite,fontSize: 14))
                          // )),
                          // Center(
                          //   child: GestureDetector(
                          //     onTap: (){
                          //       Navigator.push(context,PageRouteBuilder(
                          //
                          //         pageBuilder: (c, a1, a2) => PrivacyPolicy(),
                          //         transitionsBuilder: (context, animation, secondaryAnimation, child) {
                          //           return FadeTransition(
                          //             opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                          //             child: child,
                          //           );
                          //         },
                          //         transitionDuration: Duration(milliseconds: 300),
                          //       ));
                          //     },
                          //     child: RichText(text: TextSpan(
                          //         children: [
                          //           TextSpan(text: 'Terms of Service',style: TextStyle(color: CustomColors.black,fontSize: 14,fontWeight: FontWeight.w500)),
                          //           TextSpan(text: ' and ',style: TextStyle(color: CustomColors.black,fontSize: 14,fontWeight: FontWeight.w500)),
                          //           TextSpan(text: 'Privacy Policy',style: TextStyle(color: CustomColors.black,fontSize: 14,fontWeight: FontWeight.w500)),
                          //
                          //         ]
                          //     )),
                          //   ),
                          // ),
                          SizedBox(height: 32,),
                          //GOOGLE AND FACEBOOK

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
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  void _validate(BuildContext context) async {
    User? user;
    final modelHud = Provider.of<ModelHud>(context, listen: false);
    if (_globalKey.currentState!.validate()) {
      _globalKey.currentState!.save();

      await serviceController.loadUserFromSharedPref();
      modelHud.changingIsLoading(false);

      if(serviceController.users!.any((element) => element.email==email)){
        user = serviceController.users!.firstWhere((element) => element.email==email);
        if(user.email!=email){
          showAlertDialog(context, 'Email is not valid!');
          await Future.delayed(Duration(seconds: 3));
          Navigator.pop(context);
          // PanaraInfoDialog.show(
          //   context,
          //   title: "Alert",
          //   message: "Email is not valid!",
          //   color: CustomColors.MainColor,
          //
          //   panaraDialogType: PanaraDialogType.custom,
          //   barrierDismissible: true,
          //   buttonText: 'Ok', onTapDismiss: () {
          //   Navigator.pop(context);
          // }, // optional parameter (default is true)
          // );

        }
        else if(user.password!=password){
          showAlertDialog(context, 'The password is wrong.');
          await Future.delayed(Duration(seconds: 3));
          Navigator.pop(context);
          // PanaraInfoDialog.show(
          //   context,
          //   title: "Alert",
          //   message: "The password is wrong.",
          //   color: CustomColors.MainColor,
          //
          //   panaraDialogType: PanaraDialogType.custom,
          //   barrierDismissible: false,
          //   buttonText: 'Ok', onTapDismiss: () {
          //   Navigator.pop(context);
          // }, // optional parameter (default is true)
          // );
        }
        else{
          final userProvider = Provider.of<UserProvider>(context, listen: false);
          userProvider.saveProfile(user);
          if(checkedValue == true){
            serviceController.saveLoggedIn(email);
          }else{
            serviceController.saveLoggedIn("false");
          }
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
        }

      }else{
        // PanaraInfoDialog.show(
        //   context,
        //   title: "Alert",
        //   message: "Email is not valid.",
        //   color: CustomColors.MainColor,
        //
        //   panaraDialogType: PanaraDialogType.custom,
        //   barrierDismissible: false,
        //   buttonText: 'Ok', onTapDismiss: () {
        //   Navigator.pop(context);
        // }, // optional parameter (default is true)
        // );
        showAlertDialog(context, 'Email is not valid!');
        await Future.delayed(Duration(seconds: 3));
        Navigator.pop(context);
      }



    }


  }


  void showAlertDialog(BuildContext context,String text) {
    showGeneralDialog(
      barrierLabel: "Barrier",
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.05),
      transitionDuration: Duration(milliseconds: 200),
      context: context,
      pageBuilder: (_, __, ___) {
        return MyAlertDialog(text: text,);
      },
    ).then((data){
      if(data==true){
      }
      // then will return value when the loginScreen's pop is called.
      // _displaySnackBar(context,data);
    });
  }

}
