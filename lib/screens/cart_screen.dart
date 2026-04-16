import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:lili_store/models/cart_model.dart';
import 'package:lili_store/models/menu_model.dart';
import 'package:lili_store/providers/user_provider.dart';
import 'package:lili_store/screens/bottom_navigation_screen.dart';
import 'package:lili_store/screens/checkout_screen.dart';
import 'package:lili_store/screens/menu_item_screen.dart';
import 'package:lili_store/screens/welcome_screen.dart';
import 'package:lili_store/utils/HexColor.dart';
import 'package:lili_store/utils/colors.dart';
import 'package:lili_store/utils/service.dart';
import 'package:lili_store/widgets/custom_button.dart';
import 'package:lili_store/widgets/decoration_styles.dart';
import 'package:provider/provider.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({Key? key}) : super(key: key);

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  ServiceController serviceController = ServiceController();
  MenuModel? menuModel;
  bool _loading = true;
  String? uShape;

  CartModel? cartModel;
  Future loadData() async {
    await serviceController.loadCardFromSharedPref();
    cartModel = serviceController.cartModel;
    var data = await rootBundle.loadString("assets/product_menu.json");
    menuModel = MenuModel.fromJson(json.decode(data));
    setState(() {
      _loading = false;
    });
  }
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadData();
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


  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: CustomColors.SecondColor,
      body: Container(
        decoration: decorationBackground,
        child: _loading?Center(child:  SpinKitPulse(
          color: CustomColors.MainColor,
        )):Container(
          child:  cartModel!=null && cartModel!.products.isNotEmpty?Column(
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
                      padding: const EdgeInsets.all(8.0),
                      child: Text('CART',
                          style: TextStyle(fontSize: 16,fontWeight: FontWeight.w500,color: CustomColors.white)),
                    ),
                  ),
                  SizedBox(
                    width: 70,
                  )
                ],
              ),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: cartModel!.products.length,
                  physics: BouncingScrollPhysics(),
                  itemBuilder: (context,index){
                    return Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),

                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Container(
                                  height: 150,
                                  width: 100,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),

                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.only(topLeft:Radius.circular(12),bottomLeft:Radius.circular(12)),
                                    child: Image.asset(
                                      menuModel!.products.firstWhere((element) => element.id==cartModel!.products[index]).images[0],fit: BoxFit.cover,),
                                  ),
                                ),
                                SizedBox(width: 8,),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(4.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          children: [
                                            Container(child: Text(menuModel!.products.firstWhere((element) => element.id==cartModel!.products[index]).title,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,fontWeight: FontWeight.w400,color: CustomColors.white)),),
                                          ],
                                        ),
                                        Container(child: Text('Size : ${cartModel!.sizes[index]}',style: TextStyle(fontSize: 12,fontWeight: FontWeight.w400,color: CustomColors.white,)),),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          children: [
                                            GestureDetector(
                                              onTap:(){
                                                setState(() {
                                                  cartModel!.quantity[index]= cartModel!.quantity[index]+1;
                                                });
                                                serviceController.saveCardToSharedPref(cartModelToJson(cartModel!));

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
                                                child: Icon(Icons.add,color: CustomColors.white,size: 16,),
                                              ),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.all(8.0),
                                              child: Text(cartModel!.quantity[index].toString(),style: TextStyle(color: CustomColors.white),),
                                            ),
                                            GestureDetector(
                                              onTap: (){
                                                if(cartModel!.quantity[index]>1){
                                                setState(() {
                                                  cartModel!.quantity[index]= cartModel!.quantity[index]-1;
                                                });
                                                serviceController.saveCardToSharedPref(cartModelToJson(cartModel!));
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
                                                child: Icon(Icons.remove,color: CustomColors.white,size: 16,),
                                              ),
                                            ),
                                          ],
                                        ),
                                        GestureDetector(
                                          onTap: (){
                                            setState(() {
                                              cartModel!.products.removeAt(index);
                                            });
                                            serviceController.saveCardToSharedPref(cartModelToJson(cartModel!));
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.all(8.0),
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(25),
                                              color: CustomColors.MainColor,
                                              border: Border.all(color: CustomColors.white)
                                            ),
                                            child: Text('Remove',style: TextStyle(color: CustomColors.white),),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );

                  },

                ),
              ),
              Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text('Last viewed',style: TextStyle(fontSize: 14,color: CustomColors.white,fontWeight: FontWeight.w500),),
                  ),
                ],
              ),
              SizedBox(
                height: 200,
                child: ListView.builder(
                  itemCount: menuModel!.products.length,
                  physics: BouncingScrollPhysics(),
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (context,index){
                    if(uShape!=null){
                      if(menuModel!.products[index].shapes.contains(uShape)){
                        return SizedBox(
                          width: 132,
                          child: Column(
                            children: [
                              Expanded(
                                child: Stack(
                                  children: [
                                    GestureDetector(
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
                                        )).then((value) => loadData());

                                      },
                                      child: Container(
                                        width: 132,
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

                                                  child: ClipRRect(
                                                    borderRadius: BorderRadius.circular(25),
                                                    child: Image.asset(menuModel!.products[index].images[0],fit: BoxFit.fill,),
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
                                        onTap:(){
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
                                            loadData();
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
                                          child: Icon(Icons.add,color: CustomColors.white,size: 16,),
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
                        );
                      }else{
                        return SizedBox();
                      }
                    }else{
                      return SizedBox(
                        width: 132,
                        child: Column(
                          children: [
                            Expanded(
                              child: Stack(
                                children: [
                                  GestureDetector(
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
                                      )).then((value) => loadData());

                                    },
                                    child: Container(
                                      width: 132,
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

                                                child: ClipRRect(
                                                  borderRadius: BorderRadius.circular(25),
                                                  child: Image.asset(menuModel!.products[index].images[0],fit: BoxFit.fill,),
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
                                      onTap:(){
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
                                        child: Icon(Icons.add,color: CustomColors.white,size: 16,),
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
                      );

                    }
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: CustomButton(onPressed: ()async{
                  cartModel!.orderStatus = "Requested";
                  serviceController.saveTrackToSharedPref(cartModelToJson(cartModel!));
                  Navigator.push(context,PageRouteBuilder(

                    pageBuilder: (c, a1, a2) => CheckoutScreen(),
                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                      return FadeTransition(
                        opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                        child: child,
                      );
                    },
                    transitionDuration: Duration(milliseconds: 300),
                  ))
                      .then((value) => loadData());

                },text: 'Checkout'),
              ),
              SizedBox(height: 12,)

            ],
          ):
          Column(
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
                      padding: const EdgeInsets.all(8.0),
                      child: Text('CART',
                          style: TextStyle(fontSize: 16,fontWeight: FontWeight.w500,color: CustomColors.white)),
                    ),
                  ),
                  SizedBox(
                    width: 70,
                  )
                ],
              ),
              Expanded(
                child: Container(
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Center(child:Text('Your cart is empty',style: TextStyle(color: CustomColors.white),),),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal:52.0,vertical: 16),
                        child: GestureDetector(
                          onTap: (){
                            Navigator.pushAndRemoveUntil(context,
                                PageRouteBuilder(

                                  pageBuilder: (c, a1, a2) => BottomNavigationScreen(),
                                  transitionsBuilder: (context, animation, secondaryAnimation,
                                      child) {
                                    return FadeTransition(
                                      opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                      child: child,
                                    );
                                  },
                                  transitionDuration: Duration(milliseconds: 500),
                                ),(Route<dynamic> route) => false
                            );

                          },
                          child: Container(
                            height: 42,
                            decoration: BoxDecoration(
                                border: Border.all(color: Colors.white,width: 1),
                                borderRadius: BorderRadius.circular(30),
                                color: CustomColors.MainColor
                            ),
                            child: Align(
                                alignment: Alignment.center,
                                child: Text('CONTINUE SHOPPING',style: TextStyle(color: Colors.white),)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _success() {
    Fluttertoast.showToast(
        msg: "Item added to cart successfully",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.CENTER,
        timeInSecForIosWeb: 1,
        backgroundColor: CustomColors.MainColor,
        textColor: Colors.white,
        fontSize: 16.0
    );
  }

}
