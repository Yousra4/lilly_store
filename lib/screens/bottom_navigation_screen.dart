import 'package:convex_bottom_bar/convex_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:lili_store/providers/auth_provider.dart';
import 'package:lili_store/providers/user_provider.dart';
import 'package:lili_store/providers/validator_provider.dart';
import 'package:lili_store/screens/cart_screen.dart';
import 'package:lili_store/screens/details_screen.dart';
import 'package:lili_store/screens/home_screen.dart';
import 'package:lili_store/screens/menu_screen.dart';
import 'package:lili_store/screens/product_menu_screen.dart';
import 'package:lili_store/screens/search_screen.dart';
import 'package:lili_store/screens/setting_screen.dart';
import 'package:lili_store/screens/welcome_screen.dart';
import 'package:lili_store/utils/colors.dart';
import 'package:provider/provider.dart';
import 'package:tflite/tflite.dart';

class BottomNavigationScreen extends StatefulWidget {
  final int? index;
  const BottomNavigationScreen ({ Key? key,this.index}): super(key: key);
  @override
  _BottomNavigationScreenState createState() => _BottomNavigationScreenState();
}

class _BottomNavigationScreenState extends State<BottomNavigationScreen> {
  int _currentIndex = 0;
  late List<Widget> _children;

  initItems(){
    _children = [
      HomeScreen(),
      SearchScreen(),
      MenuScreen(),
      CartScreen(),
      SettingScreen(),
    ];
  }
  @override
  void initState() {
    super.initState();
    initItems();
    if(widget.index !=null){
      _currentIndex = widget.index!;
    }
    // loadModel();
  }

  // loadModel()async{
  //   await Tflite.loadModel(
  //     model: 'assets/model_unquant.tflite',
  //     labels: 'assets/labels.txt',
  //   );
  // }
  //

  @override
  void dispose() {
    // _pageController.dispose();
    super.dispose();

  }


  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final validator = Provider.of<ValidatorProvider>(context, listen: false);
    return WillPopScope(
      onWillPop: () async {

        if(_currentIndex==1||_currentIndex==2){
          if(validator.searchValidator) {
                validator.searchValidator = false;
                validator.notifyListeners();
                setState(() {

                });
          } else{
            Navigator.pushReplacement(context,PageRouteBuilder(

              pageBuilder: (c, a1, a2) => BottomNavigationScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return FadeTransition(
                  opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                  child: child,
                );
              },
              transitionDuration: Duration(milliseconds: 500),
            ));

          }
        }
        // else if(_currentIndex==1){
        //   if(validator.searchValidator){
        //     validator.searchValidator = false;
        //     Navigator.pushAndRemoveUntil(context,PageRouteBuilder(
        //
        //       pageBuilder: (c, a1, a2) => BottomNavigationScreen(index:1),
        //       transitionsBuilder: (context, animation, secondaryAnimation, child) {
        //         return FadeTransition(
        //           opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
        //           child: child,
        //         );
        //       },
        //       transitionDuration: Duration(milliseconds: 500),
        //     ),(Route<dynamic> route) => false);
        //
        //   }else{
        //     Navigator.pushReplacement(context,PageRouteBuilder(
        //
        //       pageBuilder: (c, a1, a2) => BottomNavigationScreen(),
        //       transitionsBuilder: (context, animation, secondaryAnimation, child) {
        //         return FadeTransition(
        //           opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
        //           child: child,
        //         );
        //       },
        //       transitionDuration: Duration(milliseconds: 500),
        //     ));
        //
        //   }
        //
        // }else if(_currentIndex==2){
        //
        //   if(validator.searchValidator){
        //     validator.searchValidator = false;
        //     Navigator.pushReplacement(context,PageRouteBuilder(
        //
        //       pageBuilder: (c, a1, a2) => BottomNavigationScreen(index:2),
        //       transitionsBuilder: (context, animation, secondaryAnimation, child) {
        //         return FadeTransition(
        //           opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
        //           child: child,
        //         );
        //       },
        //       transitionDuration: Duration(milliseconds: 500),
        //     ));
        //   }else{
        //     Navigator.pushReplacement(context,PageRouteBuilder(
        //
        //       pageBuilder: (c, a1, a2) => BottomNavigationScreen(),
        //       transitionsBuilder: (context, animation, secondaryAnimation, child) {
        //         return FadeTransition(
        //           opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
        //           child: child,
        //         );
        //       },
        //       transitionDuration: Duration(milliseconds: 500),
        //     ));
        //
        //   }
        //
        // }
        else{
          Navigator.pushReplacement(context,PageRouteBuilder(

            pageBuilder: (c, a1, a2) => BottomNavigationScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                child: child,
              );
            },
            transitionDuration: Duration(milliseconds: 500),
          ));
        }

        return false;

      },
      child: Scaffold(
          body: _children[_currentIndex],
          bottomNavigationBar: ConvexAppBar(
            backgroundColor: CustomColors.white,
            items: [
              TabItem(
                icon: Container(
                    height: 30,
                    width: 30,
                    child: Image.asset('assets/icons/home_icon.png',color: _currentIndex==0?CustomColors.MainColor:CustomColors.black.withOpacity(0.6),)),
              ),
              TabItem(

                icon: Container(
                    height: 30,
                    width: 30,
                    child: Image.asset('assets/icons/search_icon.png',color: _currentIndex==1?CustomColors.MainColor:CustomColors.black.withOpacity(0.6),)),
              ),
              TabItem(
                icon: Container(
                    height: 30,
                    width: 30,
                    child: Image.asset('assets/icons/Menu.png',color: _currentIndex==2?CustomColors.MainColor:CustomColors.black.withOpacity(0.6),)),
              ),

              TabItem(
                icon: Container(
                    height: 30,
                    width: 30,
                    child: Image.asset('assets/icons/cart_icon.png',color: _currentIndex==3?CustomColors.MainColor:CustomColors.black.withOpacity(0.6),)),
              ),
              TabItem(
                icon: Container(
                    height: 30,
                    width: 30,
                    child: Image.asset('assets/icons/profile_icon.png',color: _currentIndex==4?CustomColors.MainColor:CustomColors.black.withOpacity(0.6),)),
              ),



            ],
            onTap: (index) {
              validator.searchValidator = false;

              if(userProvider.user==null){
                if(index == 3|| index==4){
                  Navigator.pushReplacement(context,PageRouteBuilder(

                    pageBuilder: (c, a1, a2) => WelcomeScreen(),
                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                      return FadeTransition(
                        opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                        child: child,
                      );
                    },
                    transitionDuration: Duration(milliseconds: 500),
                  ));

                }else{
                  setState(() => _currentIndex = index);
                }
              }else{
                setState(() => _currentIndex = index);
              }

            },
            color: CustomColors.offWhite,
            initialActiveIndex: _currentIndex,

          )
      ),
    );
  }
}
