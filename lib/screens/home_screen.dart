import 'dart:convert';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:lili_store/models/cart_model.dart';
import 'package:lili_store/models/menu_model.dart';
import 'package:lili_store/providers/user_provider.dart';
import 'package:lili_store/screens/menu_item_screen.dart';
import 'package:lili_store/screens/welcome_screen.dart';
import 'package:lili_store/utils/colors.dart';
import 'package:lili_store/utils/service.dart';
import 'package:lili_store/widgets/decoration_styles.dart';
import 'package:provider/provider.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  MenuModel? menuModel;
  bool _loading = true;
  int category = 111;
  CartModel? cartModel;
  ServiceController serviceController = ServiceController();

  Future loadCartData() async {
    await serviceController.loadCardFromSharedPref();
    cartModel = serviceController.cartModel;
    setState(() {

    });
  }


  Future loadData() async {
    var data = await rootBundle.loadString("assets/product_menu.json");
    menuModel = MenuModel.fromJson(json.decode(data));
    print(menuModel);
    setState(() {
      _loading = false;
    });
  }


  // TabController? _tabController;
  ScrollController? _scrollController;
  bool? fixedScroll;
  CarouselSliderController? carouselController;
  CarouselSliderController? carouselController2;

  String? uShape;

  @override
  void initState() {
    // TODO: implement initState
  //   _scrollController = ScrollController();
  //   _scrollController!.addListener(_scrollListener);
  //   // _tabController = TabController(length: 6, vsync: this);
  //   // _tabController!.addListener(_smoothScrollToTop);
    carouselController = CarouselSliderController();
    carouselController2 = CarouselSliderController();
    super.initState();
    loadData();
    loadCartData();
    getShape();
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

  final List<Color> colors = [
    Colors.red,
    Colors.orange,
    Colors.yellow,
    Colors.green,
    Colors.blue,
    Colors.indigo,
    Colors.purple,
  ];
  final List<String> letters = [
    "A",
    "B",
    "C",
    "D",
    "E",
    "F",
    "G",
  ];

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
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    return Container(
      decoration: decorationBackground,
      child: _loading?Center(child:  SpinKitPulse(
        color: CustomColors.MainColor,
      )):Scaffold(
          backgroundColor: Colors.orange,
          body:Stack(
          children: [
            //slider images
            Container(
              height: MediaQuery.of(context).size.height,
              width: MediaQuery.of(context).size.width,
              child: CarouselSlider( /////////////////////////////
                carouselController: carouselController,
                options: CarouselOptions(
                    autoPlay: true,
                    autoPlayInterval: Duration(seconds: 5),
                    height: MediaQuery.of(context).size.height,
                    scrollDirection: Axis.horizontal,
                    aspectRatio: 1,
                    viewportFraction: 1
                ),
                items: ['assets/images/home_slider1.png','assets/images/home_slider2.png'].map((i) {
                  return Builder(
                    builder: (BuildContext context) {
                      return Container(
                        height: MediaQuery.of(context).size.height,
                        width: MediaQuery.of(context).size.width,
                        child: Image.asset(i,fit: BoxFit.fill,),
                      );
                    },
                  );
                }).toList(),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () {
                  // Use the controller to change the current page
                  carouselController?.previousPage();
                },
                icon: Image.asset("assets/icons/Group 10170.png"),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                onPressed: () {
                  // Use the controller to change the current page
                  carouselController?.nextPage();
                },
                icon: Image.asset("assets/icons/Group 10171.png"),
              ),
            ),
            Positioned(
              bottom: 0,
              //most selling word
              child:Container(
                height: 200,
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(
                    color: CustomColors.SecondColor,
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(24),topRight: Radius.circular(24))
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5,horizontal: 20),
                      child: Text("MOST SELLING",
                        style: TextStyle(fontWeight: FontWeight.w700 ,color: CustomColors.white, fontSize: 20),),
                    ),
                    //most selling list view
                    Row(
                      children: [
                        Expanded(
                          flex:1,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: IconButton(
                              onPressed: () {
                                // Use the controller to change the current page
                                carouselController2?.previousPage();
                              },
                              icon: Image.asset("assets/icons/Group 10170.png"),
                            ),
                          ),
                        ),
                        Expanded(
                        flex: 7,
                        child:
                        SizedBox(
                          height: 150,
                          child: uShape!=null?CarouselSlider(
                            carouselController: carouselController2,
                            options: CarouselOptions(
                              autoPlay: true,
                              autoPlayInterval: Duration(seconds: 5),
                                aspectRatio: 1,
                                viewportFraction: 0.35
                            ), items: [
                              for(int i=0;i<menuModel!.products.length;i++)

                                if(menuModel!.products[i].shapes.contains(uShape))
                                  GestureDetector(
                            onTap: (){
                               Navigator.push(context,PageRouteBuilder(

                                  pageBuilder: (c, a1, a2) => MenuItemScreen(product:menuModel!.products[i],menuModel: menuModel,),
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
                              // color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Container(

                                    child: Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(10),
                                          child: Container(
                                              height: 160,
                                              child: Image.asset(menuModel!.products[i].images[0],fit: BoxFit.fill,)),
                                        ),
                                        Positioned(
                                          bottom: 20,
                                          left: 36,
                                          child: GestureDetector(
                                            onTap: (){
                                              if(userProvider.user!=null){

                                                if(cartModel!=null){
                                                  if(cartModel!.products.contains(menuModel!.products[i].id)){
                                                    _success();
                                                  }else{
                                                    cartModel!.products.add(menuModel!.products[i].id);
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
                                                    cartModel = CartModel(products: [menuModel!.products[i].id],quantity: [1],sizes: [userProvider.user!.size!], orderStatus: "pending");
                                                  }else{
                                                    cartModel = CartModel(products: [menuModel!.products[i].id],quantity: [1],sizes: ['XS'], orderStatus: "pending");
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
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.start,

                                    children: [
                                      Container(child: Text(menuModel!.products[i].title,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500,color: CustomColors.white)),),
                                      // SizedBox(height: 4,),
                                      // Container(child: Text(menuModel!.products[index].dimensions.toString(),style: TextStyle(fontSize: 10,fontWeight: FontWeight.w600,color: CustomColors.MainColor,)),),
                                    ],
                                  ),
                                ),
                              ],),
                          ),
                        )
                            ,

                          ],):CarouselSlider(
                            carouselController: carouselController2,
                            options: CarouselOptions(
                              autoPlay: true,
                              autoPlayInterval: Duration(seconds: 5),
                                aspectRatio: 1,
                                viewportFraction: 0.35
                            ), items: [
                              for(int i=0;i<menuModel!.products.length;i++)

                                GestureDetector(
                            onTap: (){
                               Navigator.push(context,PageRouteBuilder(

                                  pageBuilder: (c, a1, a2) => MenuItemScreen(product:menuModel!.products[i],menuModel: menuModel,),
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
                              // color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Container(

                                    child: Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(10),
                                          child: Container(
                                              height: 160,
                                              child: Image.asset(menuModel!.products[i].images[0],fit: BoxFit.fill,)),
                                        ),
                                        Positioned(
                                          bottom: 20,
                                          left: 36,
                                          child: GestureDetector(
                                            onTap: (){
                                              if(userProvider.user!=null){

                                                if(cartModel!=null){
                                                  if(cartModel!.products.contains(menuModel!.products[i].id)){
                                                    _success();
                                                  }else{
                                                    cartModel!.products.add(menuModel!.products[i].id);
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
                                                    cartModel = CartModel(products: [menuModel!.products[i].id],quantity: [1],sizes: [userProvider.user!.size!], orderStatus: "pending");
                                                  }else{
                                                    cartModel = CartModel(products: [menuModel!.products[i].id],quantity: [1],sizes: ['XS'], orderStatus: "pending");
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
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.start,

                                    children: [
                                      Container(child: Text(menuModel!.products[i].title,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500,color: CustomColors.white)),),
                                      // SizedBox(height: 4,),
                                      // Container(child: Text(menuModel!.products[index].dimensions.toString(),style: TextStyle(fontSize: 10,fontWeight: FontWeight.w600,color: CustomColors.MainColor,)),),
                                    ],
                                  ),
                                ),
                              ],),
                          ),
                        ),

                          ],),
                        )
                        ),
                        Expanded(
                          flex: 1,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: IconButton(
                              onPressed: () {
                                // Use the controller to change the current page

                                carouselController2?.nextPage();
                              },
                              icon: Image.asset("assets/icons/Group 10171.png"),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        )
      ),
    );
  }
}
