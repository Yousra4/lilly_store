import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:lili_store/models/cart_model.dart';
import 'package:lili_store/models/menu_model.dart';
import 'package:lili_store/providers/user_provider.dart';
import 'package:lili_store/providers/validator_provider.dart';
import 'package:lili_store/screens/menu_item_screen.dart';
import 'package:lili_store/screens/welcome_screen.dart';
import 'package:lili_store/utils/colors.dart';
import 'package:lili_store/utils/service.dart';
import 'package:lili_store/widgets/custom_button.dart';
import 'package:lili_store/widgets/decoration_styles.dart';
import 'package:provider/provider.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({Key? key}) : super(key: key);

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> with SingleTickerProviderStateMixin {
  MenuModel? menuModel;
  bool _loading = true;
  int category = 111;
  ServiceController serviceController = ServiceController();
  CartModel? cartModel;
  String? uShape;

  Future loadCartData() async {
    await serviceController.loadCardFromSharedPref();
    cartModel = serviceController.cartModel;
    setState(() {

    });
  }



  Future loadData() async {
    var data = await rootBundle.loadString("assets/product_menu.json");
    menuModel = MenuModel.fromJson(json.decode(data));
    setState(() {
      _loading = false;
    });
  }

  getShape(){
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    if(userProvider.user!=null){
      if(userProvider.user!.shape!=null){
        if(userProvider.user!.shape=="Rectangle"){
          uShape = "rectangle";
        }else if(userProvider.user!.shape=="Pear"){
          uShape = "pear";

        }else if(userProvider.user!.shape=="Inverted Triangle"){
          uShape = "inverted triangle";
        }else if(userProvider.user!.shape=="Hourglass"){
          uShape = "hour-glass";
        }else if(userProvider.user!.shape=="Apple"){
          uShape = "apple";
        }
      }
      setState(() {

      });
    }
  }


  TabController? _tabController;
  ScrollController? _scrollController;
  bool? fixedScroll;


  void _success() {
    Fluttertoast.showToast(
        msg: "Item added to cart successfully",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.CENTER,
        timeInSecForIosWeb: 1,
        backgroundColor: CustomColors.MainColor,
        textColor: Colors.white,
        fontSize: 14.0
    );
  }

  @override
  void initState() {
    // TODO: implement initState
    _scrollController = ScrollController();
    _scrollController!.addListener(_scrollListener);
    _tabController = TabController(length: 6, vsync: this);
    _tabController!.addListener(_smoothScrollToTop);

    super.initState();
    loadData();
    loadCartData();
    final validator = Provider.of<ValidatorProvider>(context, listen: false);
    validator.addListener(() {
      if(validator.searchValidator == false){
        category = 111;
        setState(() {

        });

      }
    });
    getShape();

  }

  @override
  void dispose() {
    _tabController!.dispose();
    _scrollController!.dispose();
    super.dispose();
  }

  _scrollListener() {
    if (fixedScroll!=null) {
      _scrollController!.jumpTo(0);
    }
  }

  _smoothScrollToTop() {
    _scrollController!.animateTo(
      0,
      duration: Duration(microseconds: 300),
      curve: Curves.ease,
    );

    setState(() {
      fixedScroll = _tabController!.index == 3;
    });
  }


  @override
  Widget build(BuildContext context) {
    final validator = Provider.of<ValidatorProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    return WillPopScope(
      onWillPop: (){
        if(category != 111){
          setState(() {
            category = 111;
            validator.searchValidator = false;
          });
          return Future.value(false);
        }else{
          return Future.value(true);
        }
      },
      child: Container(
        color: CustomColors.SecondColor,
        child: _loading?Center(child:  SpinKitPulse(
          color: CustomColors.MainColor,
        )):Scaffold(
          backgroundColor: CustomColors.SecondColor,

          body:Container(
            decoration: decorationBackground,
            child: category == 111?Container(
                child:Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    SizedBox(height: 40,),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: EdgeInsets.all(4),
                          width: 60,
                          alignment: Alignment.center,
                          child: Image.asset('assets/icons/logo.png'),
                        ),
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(6.0),
                            child: Text('Menu',
                                style: TextStyle(fontSize: 16,fontWeight: FontWeight.w500,color: CustomColors.white)),
                          ),
                        ),
                        SizedBox(
                          width: 70,

                        )
                      ],
                    ),



                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.fromLTRB(8, 2, 8, 16),

                        physics: BouncingScrollPhysics(),
                        children: [
                          for(int i = 0;i<menuModel!.categories.length;i++)
                            Column(
                              children: [
                                GestureDetector(
                                  onTap: (){
                                    setState(() {
                                      category = menuModel!.categories[i].id;
                                      validator.searchValidator = true;
                                    });
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(6.0),
                                    child: Container(
                                      height: 100,
                                      color: CustomColors.SecondColor.withOpacity(0.001),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            flex: 1,
                                            child: Padding(
                                              padding: const EdgeInsets.symmetric(vertical: 10,horizontal: 0.0),
                                              child: ClipRRect(
                                                borderRadius: BorderRadius.circular(16),
                                                child: Image.asset(menuModel!.products.firstWhere((element) => element.category == menuModel!.categories[i].id!).images[0],width: 150,height: 150,fit: BoxFit.cover,),
                                              ),),
                                          ),
                                          SizedBox(
                                            width: 12,
                                          ),
                                          Expanded(
                                            flex: 3,
                                            child: Padding(
                                              padding: const EdgeInsets.symmetric(vertical: 20,horizontal: 0.0),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Container(child: Text(menuModel!.categories[i].name,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 16,fontWeight: FontWeight.bold,color: CustomColors.white)),),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                Divider(
                                  color: CustomColors.white,
                                )
                              ],
                            ),

                        ],
                      ),
                    )



                    // Row(
                    //   children: [
                    //     Padding(
                    //       padding: const EdgeInsets.all(8.0),
                    //       child: Text('Recently viewed',style: TextStyle(fontSize: 14,color: CustomColors.black,fontWeight: FontWeight.w500),),
                    //     ),
                    //   ],
                    // ),
                    // SizedBox(
                    //   height: 180,
                    //   child: ListView.builder(
                    //     itemCount: menuModel!.products.length,
                    //     physics: BouncingScrollPhysics(),
                    //     scrollDirection: Axis.horizontal,
                    //     itemBuilder: (context,index){
                    //       return Padding(
                    //         padding: const EdgeInsets.all(8.0),
                    //         child: GestureDetector(
                    //           onTap: (){
                    //
                    //             Navigator.push(context,PageRouteBuilder(
                    //
                    //               pageBuilder: (c, a1, a2) => MenuItemScreen(product:menuModel!.products[index],menuModel: menuModel,),
                    //               transitionsBuilder: (context, animation, secondaryAnimation, child) {
                    //                 return FadeTransition(
                    //                   opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                    //                   child: child,
                    //                 );
                    //               },
                    //               transitionDuration: Duration(milliseconds: 300),
                    //             )).then((value) => loadData());
                    //
                    //           },
                    //           child: Container(
                    //             width: 135,
                    //             decoration: BoxDecoration(
                    //               color: Colors.white,
                    //               borderRadius: BorderRadius.circular(10),
                    //
                    //               boxShadow: [
                    //                 BoxShadow(
                    //                   color: Colors.grey.withOpacity(0.5),
                    //                   spreadRadius: 0,
                    //                   blurRadius: 2,
                    //                   offset: Offset(0, 1), // changes position of shadow
                    //                 ),
                    //               ],
                    //             ),
                    //             child: Column(
                    //               crossAxisAlignment: CrossAxisAlignment.center,
                    //               children: [
                    //                 Expanded(
                    //                   child: Padding(
                    //                     padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                    //                     child: Container(
                    //
                    //                       child: ClipRRect(
                    //                         borderRadius: BorderRadius.circular(10),
                    //                         child: Image.asset(menuModel!.products[index].images[0]),
                    //                       ),
                    //                     ),),
                    //                 ),
                    //                 Padding(
                    //                   padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                    //                   child: Column(
                    //                     crossAxisAlignment: CrossAxisAlignment.start,
                    //                     mainAxisAlignment: MainAxisAlignment.start,
                    //
                    //                     children: [
                    //                       Container(child: Text(menuModel!.products[index].title,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,fontWeight: FontWeight.bold,)),),
                    //                       SizedBox(height: 4,),
                    //                       Container(child: Text(menuModel!.products[index].dimensions.toString(),style: TextStyle(fontSize: 10,fontWeight: FontWeight.w600,color: CustomColors.MainColor,)),),
                    //                     ],
                    //                   ),
                    //                 ),
                    //               ],),
                    //           ),
                    //         ),
                    //       );
                    //     },
                    //   ),
                    // ),
                    // Row(
                    //   children: [
                    //     Padding(
                    //       padding: const EdgeInsets.all(8.0),
                    //       child: Text('Suggestions',style: TextStyle(fontSize: 14,color: CustomColors.black,fontWeight: FontWeight.w500),),
                    //     ),
                    //   ],
                    // ),
                    // SizedBox(
                    //   height: 180,
                    //   child: ListView.builder(
                    //     itemCount: menuModel!.products.length,
                    //     physics: BouncingScrollPhysics(),
                    //     scrollDirection: Axis.horizontal,
                    //     itemBuilder: (context,index){
                    //       return Padding(
                    //         padding: const EdgeInsets.all(8.0),
                    //         child: GestureDetector(
                    //           onTap: (){
                    //
                    //             Navigator.push(context,PageRouteBuilder(
                    //
                    //               pageBuilder: (c, a1, a2) => MenuItemScreen(product:menuModel!.products[index],menuModel: menuModel,),
                    //               transitionsBuilder: (context, animation, secondaryAnimation, child) {
                    //                 return FadeTransition(
                    //                   opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                    //                   child: child,
                    //                 );
                    //               },
                    //               transitionDuration: Duration(milliseconds: 300),
                    //             )).then((value) => loadData());
                    //
                    //           },
                    //           child: Container(
                    //             width: 135,
                    //             decoration: BoxDecoration(
                    //               color: Colors.white,
                    //               borderRadius: BorderRadius.circular(10),
                    //
                    //               boxShadow: [
                    //                 BoxShadow(
                    //                   color: Colors.grey.withOpacity(0.5),
                    //                   spreadRadius: 0,
                    //                   blurRadius: 2,
                    //                   offset: Offset(0, 1), // changes position of shadow
                    //                 ),
                    //               ],
                    //             ),
                    //             child: Column(
                    //               crossAxisAlignment: CrossAxisAlignment.center,
                    //               children: [
                    //                 Expanded(
                    //                   child: Padding(
                    //                     padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                    //                     child: Container(
                    //
                    //                       child: ClipRRect(
                    //                         borderRadius: BorderRadius.circular(10),
                    //                         child: Image.asset(menuModel!.products[index].images[0]),
                    //                       ),
                    //                     ),),
                    //                 ),
                    //                 Padding(
                    //                   padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                    //                   child: Column(
                    //                     crossAxisAlignment: CrossAxisAlignment.start,
                    //                     mainAxisAlignment: MainAxisAlignment.start,
                    //
                    //                     children: [
                    //                       Container(child: Text(menuModel!.products[index].title,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,fontWeight: FontWeight.bold,)),),
                    //                       SizedBox(height: 4,),
                    //                       Container(child: Text(menuModel!.products[index].dimensions.toString(),style: TextStyle(fontSize: 10,fontWeight: FontWeight.w600,color: CustomColors.MainColor,)),),
                    //                     ],
                    //                   ),
                    //                 ),
                    //               ],),
                    //           ),
                    //         ),
                    //       );
                    //     },
                    //   ),
                    // ),

                  ],
                )
            ):category != 112?Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(height: 32,),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                        onTap: (){
                          setState(() {
                            category=111;
                          });
                        },
                        child: CustomBack()),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(6.0),
                        child: Text(menuModel!.categories.firstWhere((element) => element.id==category).name,
                            style: TextStyle(fontSize: 16,fontWeight: FontWeight.w500,color: CustomColors.white)),
                      ),
                    ),
                    SizedBox(width: 60,),
                  ],
                ),

                Expanded(
                  child: uShape!=null?GridView(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 1.0,
                        mainAxisSpacing: 1.0,
                        childAspectRatio: 0.8

                    ),
                    physics: BouncingScrollPhysics(),
                    padding: EdgeInsets.zero,
                    children: [
                      for(int index=0;index<menuModel!.products.length;index++)
                        if(menuModel!.products[index].category == category)
                          if(menuModel!.products[index].shapes.contains(uShape))
                            SizedBox(
                              width: 156,
                              child: Column(
                                children: [
                                  Expanded(
                                    child: Stack(
                                      children: [
                                        GestureDetector(
                                          onTap: (){
//
                                            Navigator.push(context,PageRouteBuilder(

                                              pageBuilder: (c, a1, a2) => MenuItemScreen(product:menuModel!.products[index],menuModel: menuModel,),
                                              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                                return FadeTransition(
                                                  opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                                  child: child,
                                                );
                                              },
                                              transitionDuration: Duration(milliseconds: 300),
                                            ));
                                          },
                                          child: Container(
                                            width: 156,
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.center,
                                              children: [
                                                Expanded(
                                                  child: Padding(
                                                    padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                                                    child: Container(
                                                      width: 150,

                                                      child: ClipRRect(
                                                        borderRadius: BorderRadius.circular(25),
                                                        child: Image.asset(menuModel!.products[index].images[0],fit: BoxFit.cover,),
                                                      ),
                                                    ),),
                                                ),
                                              ],),
                                          ),
                                        ),
                                        Positioned(
                                          bottom: 20,
                                          left: 58,
                                          child: GestureDetector(
                                            onTap: (){
                                              if(userProvider.user!=null){

                                                if(cartModel!=null){
                                                  if(cartModel!.products.contains(menuModel!.products[index].id)){
                                                    _success();
                                                  }else{
                                                    cartModel!.products.add(menuModel!.products[index].id);
                                                    cartModel!.quantity.add(1);
                                                    if(userProvider.user!.size!=null){
                                                      cartModel!.sizes.add(userProvider.user!.size!);
                                                    }else{
                                                      cartModel!.sizes.add('XS');
                                                    }
                                                    serviceController.saveCardToSharedPref(cartModelToJson(cartModel!));
                                                    _success();
                                                  }
                                                }else{
                                                  if(userProvider.user!.size!=null){
                                                    cartModel = CartModel(products: [menuModel!.products[index].id],quantity: [1],sizes: [userProvider.user!.size!], orderStatus: "pending");
                                                  }else{
                                                    cartModel = CartModel(products: [menuModel!.products[index].id],quantity: [1],sizes: ['XS'], orderStatus: "pending");
                                                  }                                                  serviceController.saveCardToSharedPref(cartModelToJson(cartModel!));
                                                  _success();
                                                }
                                              }else{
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
                                              }

                                            },
                                            child: Container(
                                              height: 24,
                                              width: 24,
                                              decoration: BoxDecoration(
                                                  borderRadius: BorderRadius.circular(12),
                                                  color: CustomColors.MainColor,
                                                  border: Border.all(color: CustomColors.white)
                                              ),
                                              alignment: Alignment.center,
                                              child: const Icon(Icons.add,color: CustomColors.white,size: 16,),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.start,

                                      children: [
                                        Container(child: Text(menuModel!.products[index].title,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,fontWeight: FontWeight.w400,color: CustomColors.white)),),
                                      ],
                                    ),
                                  ),

                                ],
                              ),
                            ),

                          // Padding(
                          //   padding: const EdgeInsets.all(8.0),
                          //   child: GestureDetector(
                          //     onTap: (){
                          //
                          //       Navigator.push(context,PageRouteBuilder(
                          //
                          //         pageBuilder: (c, a1, a2) => MenuItemScreen(product:menuModel!.products[index],menuModel: menuModel,),
                          //         transitionsBuilder: (context, animation, secondaryAnimation, child) {
                          //           return FadeTransition(
                          //             opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                          //             child: child,
                          //           );
                          //         },
                          //         transitionDuration: Duration(milliseconds: 300),
                          //       ));
                          //
                          //     },
                          //     child: Container(
                          //       decoration: BoxDecoration(
                          //         color: Colors.white,
                          //         borderRadius: BorderRadius.circular(10),
                          //
                          //         boxShadow: [
                          //           BoxShadow(
                          //             color: Colors.grey.withOpacity(0.5),
                          //             spreadRadius: 0,
                          //             blurRadius: 2,
                          //             offset: Offset(0, 1), // changes position of shadow
                          //           ),
                          //         ],
                          //       ),
                          //       child: Column(
                          //         crossAxisAlignment: CrossAxisAlignment.center,
                          //         children: [
                          //           Expanded(
                          //             child: Padding(
                          //               padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                          //               child: Container(
                          //
                          //                 child: ClipRRect(
                          //                   borderRadius: BorderRadius.circular(10),
                          //                   child: Image.asset(menuModel!.products[index].images[0]),
                          //                 ),
                          //               ),),
                          //           ),
                          //           Padding(
                          //             padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                          //             child: Column(
                          //               crossAxisAlignment: CrossAxisAlignment.start,
                          //               mainAxisAlignment: MainAxisAlignment.start,
                          //
                          //               children: [
                          //                 Container(child: Text(menuModel!.products[index].title,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,fontWeight: FontWeight.bold,)),),
                          //                 SizedBox(height: 4,),
                          //                 Container(child: Text(menuModel!.products[index].dimensions.toString(),style: TextStyle(fontSize: 10,fontWeight: FontWeight.w600,color: CustomColors.MainColor,)),),
                          //               ],
                          //             ),
                          //           ),
                          //         ],),
                          //     ),
                          //   ),
                          // )

                    ],

                  ):GridView(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 1.0,
                        mainAxisSpacing: 1.0,
                        childAspectRatio: 0.8

                    ),
                    physics: BouncingScrollPhysics(),
                    padding: EdgeInsets.zero,
                    children: [
                      for(int index=0;index<menuModel!.products.length;index++)
                        if(menuModel!.products[index].category == category)
                          SizedBox(
                            width: 156,
                            child: Column(
                              children: [
                                Expanded(
                                  child: Stack(
                                    children: [
                                      GestureDetector(
                                        onTap: (){
//
                                                Navigator.push(context,PageRouteBuilder(

                                                  pageBuilder: (c, a1, a2) => MenuItemScreen(product:menuModel!.products[index],menuModel: menuModel,),
                                                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                                    return FadeTransition(
                                                      opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                                      child: child,
                                                    );
                                                  },
                                                  transitionDuration: Duration(milliseconds: 300),
                                                ));
                                        },
                                        child: Container(
                                          width: 156,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                              Expanded(
                                                child: Padding(
                                                  padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                                                  child: Container(
                                                    width: 150,

                                                    child: ClipRRect(
                                                      borderRadius: BorderRadius.circular(25),
                                                      child: Image.asset(menuModel!.products[index].images[0],fit: BoxFit.cover,),
                                                    ),
                                                  ),),
                                              ),
                                            ],),
                                        ),
                                      ),
                                      Positioned(
                                        bottom: 20,
                                        left: 58,
                                        child: GestureDetector(
                                          onTap: (){
                                            if(userProvider.user!=null){

                                              if(cartModel!=null){
                                              if(cartModel!.products.contains(menuModel!.products[index].id)){
                                                _success();
                                              }else{
                                                cartModel!.products.add(menuModel!.products[index].id);
                                                cartModel!.quantity.add(1);
                                                if(userProvider.user!.size!=null){
                                                  cartModel!.sizes.add(userProvider.user!.size!);
                                                }else{
                                                  cartModel!.sizes.add('XS');
                                                }
                                                serviceController.saveCardToSharedPref(cartModelToJson(cartModel!));
                                                _success();
                                              }
                                            }else{
                                                if(userProvider.user!.size!=null){
                                                  cartModel = CartModel(products: [menuModel!.products[index].id],quantity: [1],sizes: [userProvider.user!.size!], orderStatus: "pending");
                                                }else{
                                                  cartModel = CartModel(products: [menuModel!.products[index].id],quantity: [1],sizes: ['XS'], orderStatus: "pending");
                                                }
                                                serviceController.saveCardToSharedPref(cartModelToJson(cartModel!));
                                              _success();
                                            }
                                            }else{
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
                                            }

                                          },
                                          child: Container(
                                            height: 24,
                                            width: 24,
                                            decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(12),
                                                color: CustomColors.MainColor,
                                                border: Border.all(color: CustomColors.white)
                                            ),
                                            alignment: Alignment.center,
                                            child: const Icon(Icons.add,color: CustomColors.white,size: 16,),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.start,

                                    children: [
                                      Container(child: Text(menuModel!.products[index].title,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,fontWeight: FontWeight.w400,color: CustomColors.white)),),
                                    ],
                                  ),
                                ),

                              ],
                            ),
                          ),

                          // Padding(
                          //   padding: const EdgeInsets.all(8.0),
                          //   child: GestureDetector(
                          //     onTap: (){
                          //
                          //       Navigator.push(context,PageRouteBuilder(
                          //
                          //         pageBuilder: (c, a1, a2) => MenuItemScreen(product:menuModel!.products[index],menuModel: menuModel,),
                          //         transitionsBuilder: (context, animation, secondaryAnimation, child) {
                          //           return FadeTransition(
                          //             opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                          //             child: child,
                          //           );
                          //         },
                          //         transitionDuration: Duration(milliseconds: 300),
                          //       ));
                          //
                          //     },
                          //     child: Container(
                          //       decoration: BoxDecoration(
                          //         color: Colors.white,
                          //         borderRadius: BorderRadius.circular(10),
                          //
                          //         boxShadow: [
                          //           BoxShadow(
                          //             color: Colors.grey.withOpacity(0.5),
                          //             spreadRadius: 0,
                          //             blurRadius: 2,
                          //             offset: Offset(0, 1), // changes position of shadow
                          //           ),
                          //         ],
                          //       ),
                          //       child: Column(
                          //         crossAxisAlignment: CrossAxisAlignment.center,
                          //         children: [
                          //           Expanded(
                          //             child: Padding(
                          //               padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                          //               child: Container(
                          //
                          //                 child: ClipRRect(
                          //                   borderRadius: BorderRadius.circular(10),
                          //                   child: Image.asset(menuModel!.products[index].images[0]),
                          //                 ),
                          //               ),),
                          //           ),
                          //           Padding(
                          //             padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                          //             child: Column(
                          //               crossAxisAlignment: CrossAxisAlignment.start,
                          //               mainAxisAlignment: MainAxisAlignment.start,
                          //
                          //               children: [
                          //                 Container(child: Text(menuModel!.products[index].title,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,fontWeight: FontWeight.bold,)),),
                          //                 SizedBox(height: 4,),
                          //                 Container(child: Text(menuModel!.products[index].dimensions.toString(),style: TextStyle(fontSize: 10,fontWeight: FontWeight.w600,color: CustomColors.MainColor,)),),
                          //               ],
                          //             ),
                          //           ),
                          //         ],),
                          //     ),
                          //   ),
                          // )

                    ],

                  ),
                ),
              ],
            ):
            Column(
              children: [

                Expanded(
                  child: Container(
                    height: 300,
                    child: TabBarView(
                        controller: _tabController,
                        children: [


                          MediaQuery.removePadding(
                            context: context,
                            removeTop: true,

                            child: GridView.builder(
                              itemCount: menuModel!.products.length,
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 5.0,
                                  mainAxisSpacing: 5.0,
                                  childAspectRatio: 0.8

                              ),
                              physics: BouncingScrollPhysics(),
                              itemBuilder: (context,index){
                                return Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: GestureDetector(
                                    onTap: (){

                                      Navigator.push(context,PageRouteBuilder(

                                        pageBuilder: (c, a1, a2) => MenuItemScreen(product:menuModel!.products[index],menuModel: menuModel,),
                                        transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                          return FadeTransition(
                                            opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                            child: child,
                                          );
                                        },
                                        transitionDuration: Duration(milliseconds: 300),
                                      ));

                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(10),

                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.grey.withOpacity(0.5),
                                            spreadRadius: 0,
                                            blurRadius: 2,
                                            offset: Offset(0, 1), // changes position of shadow
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            child: Padding(
                                              padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                                              child: Container(

                                                child: ClipRRect(
                                                  borderRadius: BorderRadius.circular(10),
                                                  child: Image.asset(menuModel!.products[index].images[0]),
                                                ),
                                              ),),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              mainAxisAlignment: MainAxisAlignment.start,

                                              children: [
                                                Container(child: Text(menuModel!.products[index].title,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,fontWeight: FontWeight.bold,)),),
                                                SizedBox(height: 4,),
                                                Container(child: Text(menuModel!.products[index].dimensions.toString(),style: TextStyle(fontSize: 10,fontWeight: FontWeight.w600,color: CustomColors.MainColor,)),),
                                              ],
                                            ),
                                          ),
                                        ],),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),

                          for(int item = 0;item<menuModel!.categories.length;item++)
                            MediaQuery.removePadding(
                              context: context,
                              removeTop: true,
                              child: GridView(
                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 5.0,
                                    mainAxisSpacing: 5.0,
                                    childAspectRatio: 0.8

                                ),
                                physics: BouncingScrollPhysics(),
                                children: [
                                  for(int index=0;index<menuModel!.products.length;index++)
                                    if(menuModel!.products[index].category == menuModel!.categories[item].id)
                                      if(menuModel!.products[index].shapes.contains(uShape))
                                        Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: GestureDetector(
                                          onTap: (){

                                            Navigator.push(context,PageRouteBuilder(

                                              pageBuilder: (c, a1, a2) => MenuItemScreen(product:menuModel!.products[index],menuModel: menuModel,),
                                              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                                return FadeTransition(
                                                  opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                                  child: child,
                                                );
                                              },
                                              transitionDuration: Duration(milliseconds: 300),
                                            ));

                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(10),

                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.grey.withOpacity(0.5),
                                                  spreadRadius: 0,
                                                  blurRadius: 2,
                                                  offset: Offset(0, 1), // changes position of shadow
                                                ),
                                              ],
                                            ),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.center,
                                              children: [
                                                Expanded(
                                                  child: Padding(
                                                    padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                                                    child: Container(

                                                      child: ClipRRect(
                                                        borderRadius: BorderRadius.circular(10),
                                                        child: Image.asset(menuModel!.products[index].images[0]),
                                                      ),
                                                    ),),
                                                ),
                                                Padding(
                                                  padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    mainAxisAlignment: MainAxisAlignment.start,

                                                    children: [
                                                      Container(child: Text(menuModel!.products[index].title,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,fontWeight: FontWeight.bold,)),),
                                                      SizedBox(height: 4,),
                                                      Container(child: Text(menuModel!.products[index].dimensions.toString(),style: TextStyle(fontSize: 10,fontWeight: FontWeight.w600,color: CustomColors.MainColor,)),),
                                                    ],
                                                  ),
                                                ),
                                              ],),
                                          ),
                                        ),
                                      )

                                ],

                              ),
                            ),

                        ]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


}
