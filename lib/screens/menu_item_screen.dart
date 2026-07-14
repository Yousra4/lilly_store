import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:lili_store/models/cart_model.dart';
import 'package:lili_store/models/menu_model.dart';
import 'package:lili_store/providers/user_provider.dart';
import 'package:lili_store/screens/welcome_screen.dart';
import 'package:lili_store/utils/HexColor.dart';
import 'package:lili_store/utils/colors.dart';
import 'package:lili_store/utils/service.dart';
import 'package:lili_store/widgets/custom_button.dart';
import 'package:lili_store/widgets/size_recommendations.dart';
import 'package:provider/provider.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';

class MenuItemScreen extends StatefulWidget {
  final Product? product;
  final MenuModel? menuModel;
  const MenuItemScreen({Key? key,this.product,this.menuModel}) : super(key: key);

  @override
  State<MenuItemScreen> createState() => _MenuItemScreenState();
}

class _MenuItemScreenState extends State<MenuItemScreen> {
  ServiceController serviceController = ServiceController();
  bool sizeChoice = false;
  String? sizeValue;
  PanelController panelController = PanelController();
  CartModel? cartModel;
  Future loadData() async {
    await serviceController.loadCardFromSharedPref();
    cartModel = serviceController.cartModel;
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    // if(userProvider.user!=null){
    //   if(userProvider.user!.size!=null) {
    //     sizeValue = userProvider.user!.size!;
    //   }
    // }
    setState(() {

    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadData();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    return Scaffold(
      body: SlidingUpPanel(
        minHeight: sizeChoice?311:120,
        maxHeight: 500,
        backdropEnabled: true,
        controller: panelController,
        onPanelOpened: (){
          setState(() {
            sizeChoice = false;
          });
        },
        borderRadius: BorderRadius.only(topLeft: Radius.circular(10),topRight: Radius.circular(10),),
        panel: Column(
          children: [
            sizeChoice?
                Container(
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: (){
                          showSizeDialog(context);
                        },
                        child: Container(
                          color: CustomColors.offWhite.withOpacity(.2),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.vertical_align_center),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text('Size chart',style: TextStyle(fontSize: 14 ,fontWeight: FontWeight.w500),),
                              ),
                            ],
                          ),
                        ),
                      ),
                      for(int i=0;i<widget.product!.dimensions.length;i++)
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GestureDetector(
                              onTap: (){
                                setState(() {
                                  sizeValue = widget.product!.dimensions[i];
                                  sizeChoice = false;
                                });
                              },
                              child: Container(
                                color: sizeValue == widget.product!.dimensions[i]?CustomColors.offWhite.withOpacity(.1):Colors.white,
                                child: Row(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(widget.product!.dimensions[i],style: TextStyle(fontSize: 16,fontWeight: FontWeight.w500),),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Divider(height: 1,)
                          ],
                        ),
                    ],
                  ),
                )
                :SizedBox(),
            Expanded(
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: NeverScrollableScrollPhysics(),
                children: [
                  Column(
                    children: [
                      SizedBox(height: 12,),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical:1.0,horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Container(
                                    alignment: Alignment.centerLeft,
                                    child: Text(widget.product!.title,style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500,color: CustomColors.MainColor),)),
                                ),
                                Container(
                                  alignment: Alignment.centerLeft,
                                  child: Text(widget.product!.price,style: TextStyle(fontSize: 14,fontWeight: FontWeight.w600,color: CustomColors.black),)),
                              ],
                            ),],),),
                            SizedBox(height: 5,),
                            Container(
                              height: 1,
                              decoration: BoxDecoration(
                                color: Colors.black
                              ),
                            ),
                            Row(
                              children: [
                                Row(
                                  children: [
                                    SizedBox(width: 12,),
                                    for(int i=0;i<widget.product!.colors.length;i++)
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          height: 25,
                                          width: 25,
                                          decoration: BoxDecoration(
                                              color: getColorVal(widget.product!.colors[i]),
                                              borderRadius: BorderRadius.circular(100),
                                            border: Border.all(
                                              color: HexColor("#dadada"),
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 5,),
                                      ],
                                    ),
                                    SizedBox(width: 8,),
                                  ],
                                ),
                                Container(
                                  height: 50,
                                  width: 1,
                                  decoration: BoxDecoration(
                                      color: Colors.black
                                  ),
                                ),
                                Expanded(
                                  child: Container(
                                    width: MediaQuery.of(context).size.width/4,
                                    child: GestureDetector(
                                      onTap: (){
                                        setState(() {
                                          sizeChoice = !sizeChoice;
                                          panelController.close();
                                        });
                                      },
                                      child: Container(
                                        color: Colors.white,
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            SizedBox(width: 8,),
                                            Text(sizeValue!=null?sizeValue!:"Sizes",style: TextStyle(fontSize: 14,fontWeight: FontWeight.bold),),

                                            // Expanded(
                                            //   child: DropdownButton<String>(
                                            //     // Initial Value
                                            //     value: sizeValue,
                                            //       borderRadius:BorderRadius.circular(12),
                                            //     hint: Text(sizeValue!=null?sizeValue!:widget.product!.dimensions.toString()),
                                            //     // Down Arrow Icon
                                            //     icon: const Icon(Icons.keyboard_arrow_down),
                                            //     isExpanded: true,
                                            //     underline: SizedBox(),
                                            //     alignment: Alignment.center,
                                            //     // Array list of items
                                            //     items: widget.product!.dimensions.map((String items) {
                                            //       return DropdownMenuItem(
                                            //         value: items,
                                            //         child: Text(items),
                                            //       );
                                            //     }).toList(),
                                            //     // After selecting the desired option,it will
                                            //     // change button value to selected value
                                            //     onChanged: (String? newValue) {
                                            //       setState(() {
                                            //         sizeValue = newValue!;
                                            //       });
                                            //     },
                                            //
                                            //   ),
                                            // ),
                                            // Expanded(child: Text(widget.product!.dimensions.toString(),style: TextStyle(fontSize: 14,fontWeight: FontWeight.w400,),)),
                                            Container(
                                              child: Icon(Icons.keyboard_arrow_down),
                                            ),


                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: (){
                                    if(userProvider.user!=null){
                                      if(sizeValue!=null) {
                                        if (cartModel != null) {
                                          if (cartModel!.products.contains(
                                              widget.product!.id)) {
                                            _success();
                                          } else {
                                            cartModel!.products.add(
                                                widget.product!.id);
                                            cartModel!.quantity.add(1);
                                            cartModel!.sizes.add(sizeValue!);
                                            serviceController
                                                .saveCardToSharedPref(
                                                cartModelToJson(cartModel!));
                                            _success();
                                          }
                                        } else {
                                          cartModel = CartModel(
                                              products: [widget.product!.id],
                                              quantity: [1],
                                              sizes: [sizeValue!],
                                              orderStatus: "pending");
                                          serviceController
                                              .saveCardToSharedPref(
                                              cartModelToJson(cartModel!));
                                          _success();
                                        }
                                      }else{
                                        Fluttertoast.showToast(
                                            msg: "Please Choose size first",
                                            toastLength: Toast.LENGTH_SHORT,
                                            gravity: ToastGravity.CENTER,
                                            timeInSecForIosWeb: 1,
                                            backgroundColor: CustomColors.MainColor,
                                            textColor: Colors.white,
                                            fontSize: 14.0
                                        );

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
                                  child:
                                  Container(
                                    height: 50,
                                    width: MediaQuery.of(context).size.width/4,
                                    decoration: BoxDecoration(
                                        color: CustomColors.MainColor
                                    ),
                                    child: Align(
                                      alignment: Alignment.center,
                                      child: Text("Add",style: TextStyle(color: Colors.white,
                                          fontSize: 20,fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              height: 1,
                              decoration: BoxDecoration(
                                  color: Colors.black
                              ),
                            ),
                      SizedBox(height: 10,),
                      Align(
                        alignment: Alignment.topLeft,
                        child: Padding(
                            padding: const EdgeInsets.symmetric(vertical:2.0,horizontal: 5),
                            child: Text("Category",style: TextStyle(fontSize: 16,fontWeight: FontWeight.w500,color: CustomColors.MainColor)),),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical:5.0,horizontal: 5),
                        child: Container(
                            alignment: Alignment.centerLeft,
                            child: Text(widget.menuModel!.categories!.firstWhere((element) => element.id == widget.product!.category).name,style: TextStyle(fontSize: 12,),)),
                      ),
                      Align(
                        alignment: Alignment.topLeft,
                        child: Padding(
                            padding: const EdgeInsets.symmetric(vertical:2.0,horizontal: 5),
                            child: Text("Description",style: TextStyle(fontSize: 16,fontWeight: FontWeight.w500,color: CustomColors.MainColor)),),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical:5.0,horizontal: 5),
                        child: Container(
                            alignment: Alignment.centerLeft,
                            child: Text(widget.product!.description,style: TextStyle(fontSize: 12,),)),
                      ),
                      SizedBox(height: 10,),
                      // Align(
                      //   alignment: Alignment.topLeft,
                      //   child: Padding(
                      //     padding: const EdgeInsets.symmetric(vertical:2.0,horizontal: 5),
                      //     child: Text("Body Shapes",style: TextStyle(fontSize: 16,fontWeight: FontWeight.w500,color: CustomColors.MainColor)),),
                      // ),
                      // Padding(
                      //   padding: const EdgeInsets.symmetric(vertical:5.0,horizontal: 5),
                      //   child: Container(
                      //       alignment: Alignment.centerLeft,
                      //       child: Text(widget.product!.shapes.toString(),style: TextStyle(fontSize: 12,),)),
                      // ),
                      SizedBox(height: 5,),
                      // Row(
                      //   children: [
                      //     Padding(
                      //       padding: const EdgeInsets.symmetric(horizontal:10.0,vertical: 1),
                      //       child: Container(
                      //         padding: const EdgeInsets.symmetric(horizontal:8.0),
                      //         alignment: Alignment.centerLeft,
                      //         child: Text(widget.product!.enName!,style: TextStyle(fontSize: 16,fontWeight: FontWeight.w500,)),),
                      //     ),
                      //     Expanded(
                      //         child: Container()
                      //     ),
                      //
                      //   ],
                      // ),
                      // SizedBox(height: 12,),
                      // Padding(
                      //   padding: const EdgeInsets.symmetric(horizontal:10.0,vertical: 1),
                      //   child: Container(
                      //       alignment: Alignment.centerLeft,
                      //       padding: const EdgeInsets.symmetric(horizontal:8.0),
                      //       child: Text(widget.product!.relatedProducts[0].toString(),style: TextStyle(fontSize: 16,fontWeight: FontWeight.bold,color: HexColor("#232323"),),)),
                      // ),
                      // SizedBox(height: 32,),
                      Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(5),
                            child: Text('Related items',style: TextStyle(fontSize: 16,fontWeight: FontWeight.w500,color: CustomColors.MainColor),),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 180,
                        child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: widget.menuModel!.products.firstWhere((element) => element == widget.product!).relatedProducts.length,
                            itemBuilder: (context,index) {
                              return Stack(
                                children: [
                                  GestureDetector(
                                    onTap: (){

                                      Navigator.pushReplacement(context,PageRouteBuilder(

                                        pageBuilder: (c, a1, a2) =>
                                            MenuItemScreen(product:widget.menuModel!.products.firstWhere((element) => element.id == widget.menuModel!.products.firstWhere((element) => element == widget.product!).relatedProducts[index]),menuModel: widget.menuModel,),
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
                                      height: 176,
                                      width: 120,
                                      decoration: BoxDecoration(
                                        // color: Colors.white,
                                        borderRadius: BorderRadius.circular(10),

                                        // boxShadow: [
                                        //   BoxShadow(
                                        //     color: Colors.grey.withOpacity(0.5),
                                        //     spreadRadius: 0,
                                        //     blurRadius: 2,
                                        //     offset: Offset(0, 1), // changes position of shadow
                                        //   ),
                                        // ],
                                      ),
                                      child: SingleChildScrollView(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                                              child: Stack(
                                                children:[
                                                  Container(
                                                  height: 140,
                                                  child:
                                                  ClipRRect(
                                                    borderRadius: BorderRadius.circular(10),
                                                    child: Image.asset(widget.menuModel!.products.firstWhere((element) =>
                                                    element.id==widget.menuModel!.products.firstWhere((element) =>
                                                    element== widget.product!).relatedProducts[index]).images[0],fit: BoxFit.fill,),
                                                  ),
                                                  ),
                                                  Positioned(
                                                    bottom: 20,
                                                    left: 40,
                                                    child: GestureDetector(
                                                      onTap: (){
                                                        Navigator.push(context,PageRouteBuilder(
                                        
                                                          pageBuilder: (c, a1, a2) => MenuItemScreen(product:widget.menuModel!.products.firstWhere((element) => element.id == widget.menuModel!.products.firstWhere((element) => element == widget.product!).relatedProducts[index]),menuModel: widget.menuModel,),
                                                          transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                                            return FadeTransition(
                                                              opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                                              child: child,
                                                            );
                                                          },
                                                          transitionDuration: Duration(milliseconds: 300),
                                                        ));
                                                        if(userProvider.user!=null){
                                                          if(cartModel!=null){
                                                          if(cartModel!.products.contains(widget.menuModel!.products.firstWhere((element) => element.id == widget.menuModel!.products.firstWhere((element) => element == widget.product!).relatedProducts[index]).id)){
                                                            _success();
                                                          }else{
                                                            cartModel!.products.add(widget.menuModel!.products.firstWhere((element) => element.id == widget.menuModel!.products.firstWhere((element) => element == widget.product!).relatedProducts[index]).id);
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
                                                              cartModel = CartModel(products: [widget.menuModel!.products.firstWhere((element) => element.id == widget.menuModel!.products.firstWhere((element) => element == widget.product!).relatedProducts[index]).id],quantity: [1],sizes: [userProvider.user!.size!], orderStatus: "pending");
                                                            }else{
                                                              cartModel = CartModel(products: [widget.menuModel!.products.firstWhere((element) => element.id == widget.menuModel!.products.firstWhere((element) => element == widget.product!).relatedProducts[index]).id],quantity: [1],sizes: ['XS'], orderStatus: "pending");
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
                                                  Container(child: Text(widget.menuModel!.products.firstWhere((element) =>
                                                  element.id==widget.menuModel!.products.firstWhere((element) =>
                                                  element== widget.product!).relatedProducts[index]).title,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,fontWeight: FontWeight.w400,color: CustomColors.black)),),
                                        
                                                ],
                                              ),
                                            ),
                                          ],),
                                      ),
                                    ),
                                  ),

                                ],
                              );
                            }
                        ),
                      ),

                      SizedBox(height: 10,),
    //               CustomButton(onPressed: ()async{
    // if(userProvider.user!=null){
    //
    // if(cartModel!=null){
    //                   if(cartModel!.products.contains(widget.product!.id)){
    //                     _success();
    //                     Navigator.pop(context);
    //                   }else{
    //                     cartModel!.products.add(widget.product!.id);
    //                     cartModel!.quantity.add(1);
    //                     serviceController.saveCardToSharedPref(cartModelToJson(cartModel!));
    //                     _success();
    //                     Navigator.pop(context);
    //                   }
    //                 }else{
    //                   cartModel = CartModel(products: [widget.product!.id],quantity: [1], orderStatus: "pending");
    //                   serviceController.saveCardToSharedPref(cartModelToJson(cartModel!));
    //                   _success();
    //                   Navigator.pop(context);
    //                 }
    // }else{
    //   Navigator.pushReplacement(context,PageRouteBuilder(
    //
    //       pageBuilder: (c, a1, a2) => WelcomeScreen(),
    //       transitionsBuilder: (context, animation, secondaryAnimation, child) {
    //         return FadeTransition(
    //           opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
    //           child: child,
    //         );
    //       },
    //       transitionDuration: Duration(milliseconds: 500),
    //   ));
    // }
    //
    //               },text: 'Add to cart'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        body: Scaffold(
          body:  Container(
              child:
              CarouselSlider(
                options: CarouselOptions(
                    height: MediaQuery.of(context).size.height,
                    aspectRatio: 1,
                    viewportFraction: 1
                ),
                items: widget.product!.images.map((i) {
                  return Builder(
                    builder: (BuildContext context) {
                      return Stack(
                        children:[
                          GestureDetector(
                            onTap: (){
                              setState(() {
                                sizeChoice = false;
                              });
                            },
                            child: Container(
                              height: MediaQuery.of(context).size.height,
                              margin: EdgeInsets.symmetric(horizontal: 1.0),
                              child: Image.asset(i,fit: BoxFit.cover,),
                            ),
                          ),
                          Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 30),
                                child: GestureDetector(
                                  onTap: (){
                                    Navigator.pop(context);
                                  },
                                  child: CustomBack(),),
                              ),
                            ],
                          ),

                        ]
                      );
                    },
                  );
                }).toList(),
              )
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
        fontSize: 14.0
    );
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


  getColorVal(String color){
    if(color == "Red"){
      return Colors.red;
    }else if(color == "Green"){
      return Colors.green;
    }else if(color == "Ivory"){
      return Colors.white;
    }else if(color == "White"){
      return Colors.white;
    }else if(color == "Black"){
      return Colors.black;
    }else if(color == "Kashmiri"){
      return Colors.redAccent;
    }else if(color == "White"){
      return Colors.white;
    }else if(color == "Blue"){
      return Colors.blue;
    }else if(color == "Mint Green"){
      return Colors.greenAccent;
    }else if(color == "Purple"){
      return Colors.purple;
    }else if(color == "Pink"){
      return Colors.pinkAccent;
    }else if(color == "Orange"){
      return Colors.orange;
    }else if(color == "Jeans"){
      return HexColor("#b8e2f2");
    }else if(color == "Brown"){
      return Colors.brown;
    }else if(color == "Olive"){
      return HexColor("#808000");
    }else if(color == "Coffee"){
      return HexColor("#6F4E37");
    }else if(color == "Beige"){
      return HexColor("#F5F5DC");
    }else if(color == "Baby blue"){
      return HexColor("#88e2f2");
    }else if(color == "Burgundy"){
      return HexColor("#800020");
    }

  }

}
