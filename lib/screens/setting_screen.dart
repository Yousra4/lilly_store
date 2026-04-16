import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:lili_store/models/profile_model.dart';
import 'package:lili_store/providers/user_provider.dart';
import 'package:lili_store/screens/login-screen.dart';
import 'package:lili_store/screens/privacy_policy.dart';
import 'package:lili_store/screens/profile_update.dart';
import 'package:lili_store/screens/track_order_screen.dart';
import 'package:lili_store/utils/colors.dart';
import 'package:lili_store/utils/service.dart';
import 'package:lili_store/widgets/custom_button.dart';
import 'package:lili_store/widgets/decoration_styles.dart';
import 'package:lili_store/widgets/password_widget.dart';
import 'package:lili_store/widgets/size_recommendations.dart';
import 'package:provider/provider.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({Key? key}) : super(key: key);

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  ServiceController serviceController = ServiceController();
  User? user;
  bool _loading = true;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getData();
  }

  getData()async{
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    user = userProvider.user!;
    setState(() {
      _loading = false;
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.SecondColor,
      body: Container(
        decoration: decorationBackground,
        child: _loading?Center(child:  SpinKitPulse(
          color: CustomColors.MainColor,
        )):ListView(
          padding: EdgeInsets.zero,
          children: [
            const SizedBox(height: 40,),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.all(4),
                  width: 60,
                  alignment: Alignment.center,
                  child: Image.asset('assets/icons/logo.png'),
                ),
                Center(child: Text('My account',style: TextStyle(fontWeight: FontWeight.w600,fontSize: 18,color: CustomColors.white),)),

                SizedBox(
                  width: 70,
                )
                // GestureDetector(
                //   onTap: (){
                //   },
                //   child: Padding(
                //     padding: const EdgeInsets.all(8.0),
                //     child: Container(
                //         height: 50,
                //         width: 50,
                //         child: Image.asset('assets/profile_icons/edit_icon_lili.png')),
                //   ),
                // ),
              ],
            ),

            if(user!.name!='')
            GestureDetector(
              onTap: (){
                Navigator.push(context,PageRouteBuilder(

                  pageBuilder: (c, a1, a2) => ProfileUpdate(),
                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                    return FadeTransition(
                      opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                      child: child,
                    );
                  },
                  transitionDuration: Duration(milliseconds: 300),
                )).then((value) => getData());

              },
              child: Center(child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Container(
                        height: 50,
                        width: 50,
                        child: Image.asset('assets/profile_icons/name_icon_lili.png')),
                  ),
                  SizedBox(width: 8,),
                  Text(user!.name!,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 16,color: CustomColors.white,fontWeight: FontWeight.w500),),
                ],
              )),
            ),
            GestureDetector(
                onTap: (){
                  Navigator.push(context,PageRouteBuilder(

                    pageBuilder: (c, a1, a2) => ProfileUpdate(),
                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                      return FadeTransition(
                        opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                        child: child,
                      );
                    },
                    transitionDuration: Duration(milliseconds: 300),
                  )).then((value) => getData());

                },
                child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                      height: 50,
                      width: 50,
                      child: Image.asset('assets/profile_icons/email_icon_lili.png')),
                ),
                SizedBox(width: 8,),
                Text(user!.email!,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 16,color: CustomColors.white,fontWeight: FontWeight.w500),),
              ],
            )),
            if(user!.phone!='')
              GestureDetector(
                  onTap: (){
                    Navigator.push(context,PageRouteBuilder(

                      pageBuilder: (c, a1, a2) => ProfileUpdate(),
                      transitionsBuilder: (context, animation, secondaryAnimation, child) {
                        return FadeTransition(
                          opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                          child: child,
                        );
                      },
                      transitionDuration: Duration(milliseconds: 300),
                    )).then((value) => getData());

                  },
                  child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                      height: 50,
                      width: 50,
                      child: Image.asset('assets/profile_icons/phone_icon_lili.png')),
                ),
                SizedBox(width: 8,),
                Text(user!.phone!,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 16,color: CustomColors.white,fontWeight: FontWeight.w500),),
              ],
            )),
            Center(child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                      height: 50,
                      width: 50,
                      child: Image.asset('assets/profile_icons/password_icon_lili.png')),
                ),
                SizedBox(width: 8,),
                Text('****',overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 16,color: CustomColors.white,fontWeight: FontWeight.w500),),


                Expanded(child: Container()),

                GestureDetector(
                    onTap: (){
                      showPasswordDialog(context);
                    },
                    child: Container(
                        padding: const EdgeInsets.all(8.0),
                        decoration: BoxDecoration(
                          color: CustomColors.white,borderRadius: BorderRadius.circular(25)
                        ),
                        child: Text('Change',style: TextStyle(fontSize: 12,),))),
                SizedBox(width: 16,),

              ],
            )),
            GestureDetector(
                onTap: (){
                  Navigator.push(context,PageRouteBuilder(

                    pageBuilder: (c, a1, a2) => ProfileUpdate(),
                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                      return FadeTransition(
                        opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                        child: child,
                      );
                    },
                    transitionDuration: Duration(milliseconds: 300),
                  )).then((value) => getData());
                },
                child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                      height: 50,
                      width: 50,
                      child: Image.asset('assets/profile_icons/dimension_icon_lili.png')),
                ),
                SizedBox(width: 8,),

                user!.d_shoulder!=0 || user!.d_bust!=0 || user!.d_waist!=0||
                    user!.d_hips!=0?Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(

                      children: [
                        if(user!.d_shoulder!=0)
                          Container(
                          padding: EdgeInsets.all(4),
                          decoration: BoxDecoration(
                              border: Border.all(
                                  color: CustomColors.white
                              ),
                              borderRadius: BorderRadius.circular(24)

                          ),
                          child: Row(
                            children: [
                              Text('Shoulder',overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,color: CustomColors.white,fontWeight: FontWeight.w500),),
                              Text(' ${user!.d_shoulder!} cm',overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,color: CustomColors.white,fontWeight: FontWeight.w500),),
                            ],
                          ),
                        ),
                        SizedBox(width: 8,),
                        if(user!.d_bust!=0)
                        Container(
                          padding: EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: CustomColors.white
                            ),
                            borderRadius: BorderRadius.circular(24)

                          ),
                          child: Row(
                            children: [
                              Text('Bust',overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,color: CustomColors.white,fontWeight: FontWeight.w500),),
                              Text(' ${user!.d_bust!} cm',overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,color: CustomColors.white,fontWeight: FontWeight.w500),),
                            ],
                          ),
                        ),

                      ],
                    ),
                    SizedBox(height: 8,),
                    Row(
                      children: [
                        if(user!.d_waist!=0)
                          Container(
                          padding: EdgeInsets.all(4),
                          decoration: BoxDecoration(
                              border: Border.all(
                                  color: CustomColors.white
                              ),
                              borderRadius: BorderRadius.circular(24)

                          ),
                          child: Row(
                            children: [
                              Text('Waist',overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,color: CustomColors.white,fontWeight: FontWeight.w500),),
                              Text(' ${user!.d_waist!} cm',overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,color: CustomColors.white,fontWeight: FontWeight.w500),),
                            ],
                          ),
                        ),
                        SizedBox(width: 8,),
                        if(user!.d_hips!=0)
                          Container(
                          padding: EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: CustomColors.white
                            ),
                            borderRadius: BorderRadius.circular(24)

                          ),
                          child: Row(
                            children: [
                              Text('Hips',overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,color: CustomColors.white,fontWeight: FontWeight.w500),),
                              Text(' ${user!.d_hips!} cm',overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,color: CustomColors.white,fontWeight: FontWeight.w500),),
                            ],
                          ),
                        ),

                      ],
                    ),
                  ],
                ):
                Text('No values',overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 12,color: CustomColors.white,fontWeight: FontWeight.w500),),

              ],
            )),
            GestureDetector(
                onTap: (){
                  Navigator.push(context,PageRouteBuilder(

                    pageBuilder: (c, a1, a2) => ProfileUpdate(),
                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                      return FadeTransition(
                        opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                        child: child,
                      );
                    },
                    transitionDuration: Duration(milliseconds: 300),
                  )).then((value) => getData());
                },
                child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                      height: 50,
                      width: 50,
                      child: Image.asset('assets/profile_icons/shape_icon_lili.png')),
                ),
                SizedBox(width: 8,),
                Text(user!.shape!=null?user!.shape!:'No value',overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 12,color: CustomColors.white,fontWeight: FontWeight.w500),),
              ],
            )),

            Divider(
              color: CustomColors.white,
            ),

            GestureDetector(
              onTap: (){
                Navigator.push(context,PageRouteBuilder(

                  pageBuilder: (c, a1, a2) => TrackOrder(),
                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                    return FadeTransition(
                      opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                      child: child,
                    );
                  },
                  transitionDuration: Duration(milliseconds: 300),
                ));


              },
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Container(
                        height: 50,
                        width: 50,
                        child: Image.asset('assets/profile_icons/track_icon_lili.png')),
                  ),
                  SizedBox(width: 8,),
                  Text('Track order',overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 16,color: CustomColors.white,fontWeight: FontWeight.w500),),
                ],
              ),
            ),

            Divider(
              color: CustomColors.white,
            ),
            GestureDetector(
              onTap: (){
                showSizeDialog(context);
              },
              child:
              Container(
                color: CustomColors.SecondColor.withOpacity(0.001),
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Container(
                          height: 50,
                          width: 50,
                          child: Image.asset('assets/icons/size_recommendations_icon.png')),
                    ),
                    SizedBox(width: 8,),
                    Text('Size recommendations',overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 16,color: CustomColors.white,fontWeight: FontWeight.w500),),
                    Expanded(child: Container()),

                    if(user!.size!=null)
                    Container(
                      width: 60,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.all(8.0),
                        decoration: BoxDecoration(
                            color: CustomColors.white,borderRadius: BorderRadius.circular(25)
                        ),
                        child: Text(user!.size!,style: TextStyle(fontSize: 14,color: CustomColors.MainColor,fontWeight: FontWeight.w600),)),
                    SizedBox(width: 16,),
                  ],
                ),
              ),
            ),
            GestureDetector(
              onTap: (){
                Navigator.push(context,PageRouteBuilder(

                  pageBuilder: (c, a1, a2) => PrivacyPolicy(),
                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                    return FadeTransition(
                      opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                      child: child,
                    );
                  },
                  transitionDuration: Duration(milliseconds: 300),
                ));
              },
              child:
              Container(
                color: CustomColors.SecondColor.withOpacity(0.001),
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Container(
                          height: 50,
                          width: 50,
                          child: Image.asset('assets/profile_icons/privacy_icon_lili.png')),
                    ),
                    SizedBox(width: 8,),
                    Text('Privacy policy',overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 16,color: CustomColors.white,fontWeight: FontWeight.w500),),
                  ],
                ),
              ),
            ),


            GestureDetector(
              onTap: (){
                serviceController.removeLoggedIn();
                Navigator.pushAndRemoveUntil(context,PageRouteBuilder(

                  pageBuilder: (c, a1, a2) => LoginScreen(),
                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                    return FadeTransition(
                      opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                      child: child,
                    );
                  },
                  transitionDuration: Duration(milliseconds: 300),
                ), (Route<dynamic> route) => false);

              },
              child: Container(
                color: CustomColors.SecondColor.withOpacity(0.001),
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Container(
                          height: 50,
                          width: 50,
                          child: Image.asset('assets/profile_icons/logout_icon_lili.png')),
                    ),
                    SizedBox(width: 8,),
                    Text('Logout',overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 16,color: CustomColors.white,fontWeight: FontWeight.w500),),
                  ],
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }

  void showPasswordDialog(BuildContext context) {
    showGeneralDialog(
      barrierLabel: "Barrier",
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.05),
      transitionDuration: Duration(milliseconds: 200),
      context: context,
      pageBuilder: (_, __, ___) {
        return PasswordUpdate();
      },
    ).then((data){
      if(data==true){
      }
      // then will return value when the loginScreen's pop is called.
      // _displaySnackBar(context,data);
    });
  }

  void showSizeDialog(BuildContext context) {
    showGeneralDialog(
      barrierLabel: "Barrier",
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.05),
      transitionDuration: Duration(milliseconds: 200),
      context: context,
      pageBuilder: (_, __, ___) {
        return SizeRecommendationsDialog();
      },
    ).then((data){
      if(data==true){
      }
      // then will return value when the loginScreen's pop is called.
      // _displaySnackBar(context,data);
    });
  }

}
