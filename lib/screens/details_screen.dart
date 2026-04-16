import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:lili_store/models/menu_model.dart';
import 'package:lili_store/screens/menu_item_screen.dart';
import 'package:lili_store/utils/colors.dart';
import 'package:lili_store/widgets/custom_button.dart';
import 'package:lili_store/widgets/decoration_styles.dart';

class DetailsScreen extends StatefulWidget {
  const DetailsScreen({Key? key}) : super(key: key);

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> with SingleTickerProviderStateMixin {
  MenuModel? menuModel;
  bool _loading = true;
  int category = 111;


  Future loadData() async {
    var data = await rootBundle.loadString("assets/product_menu.json");
    menuModel = MenuModel.fromJson(json.decode(data));
    setState(() {
      _loading = false;
    });
  }


  TabController? _tabController;
  ScrollController? _scrollController;
  bool? fixedScroll;




  @override
  void initState() {
    // TODO: implement initState
    _scrollController = ScrollController();
    _scrollController!.addListener(_scrollListener);
    _tabController = TabController(length: 6, vsync: this);
    _tabController!.addListener(_smoothScrollToTop);

    super.initState();
    loadData();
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
    return _loading?Center(child:  SpinKitPulse(
      color: CustomColors.MainColor,
    )):Scaffold(
        body:
        // category == 111?
        Container(
          decoration: decorationBackground,
          child: ListView(
              padding: EdgeInsets.all(16),
              children:[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    SizedBox(height: 24,),

                    GestureDetector(
                      onTap: (){
                        Navigator.pop(context);
                      },
                      child: CustomBack(),),
                    for(int i = 0;i<menuModel!.products.length;i++)
                      SizedBox(
                        child:
                        GestureDetector(
                          onTap: (){
                            Navigator.push(context,PageRouteBuilder(
                              pageBuilder: (c, a1, a2) =>  MenuItemScreen(product:menuModel!.products[i],menuModel: menuModel,),
                              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                return FadeTransition(
                                  opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                  child: child,
                                );
                              },
                              transitionDuration: Duration(milliseconds: 300),
                            )).then((value) => loadData());
                          },
                          child: GridView.count(
                            crossAxisCount: 2,
                            crossAxisSpacing: 25.0,
                            mainAxisSpacing: 20.0,
                            childAspectRatio:0.6,
                            children: List.generate(menuModel!.products.length, (i) {
                              return Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: Colors.white,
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
                                  children: [
                                      Expanded(
                                        flex:5,
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(10),
                                          child: Image.asset(menuModel!.products[i].images[0],width: 200,
                                            height: 200,
                                            fit: BoxFit.fill,),
                                        ),
                                      ),
                                      Expanded(
                                        flex:1,
                                        child:Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Container(
                                            child: Text(menuModel!.products[i].title,
                                                   overflow: TextOverflow.ellipsis,
                                                   style: TextStyle(fontSize: 14,
                                                   fontWeight: FontWeight.bold,)),),
                                        ),),
                                      Expanded(
                                        flex:1,
                                        child: Container(
                                            height:100,
                                            child: Text(menuModel!.products[i].dimensions.toString(),
                                                    style: TextStyle(fontSize: 10,fontWeight: FontWeight.w600,
                                                    color: CustomColors.MainColor,)),),
                                      ),
                                  ],
                                ),
                              );
                            }),
                          ),
                      ),
                    ),
                  ],
                )
              ]
          ),
        )
      //     :
      // category == 112?Container(
      //   padding: EdgeInsets.all(8),
      //   child: Column(
      //     crossAxisAlignment: CrossAxisAlignment.start,
      //     mainAxisAlignment: MainAxisAlignment.start,
      //     children: [
      //       SizedBox(height: 32,),
      //
      //       Row(
      //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //         children: [
      //           BackButton(onPressed: (){
      //             setState(() {
      //               category=111;
      //             });
      //             },),
      //           Center(
      //             child: Padding(
      //               padding: const EdgeInsets.all(6.0),
      //               child: Text('Best seller',
      //                   style: TextStyle(fontSize: 16,fontWeight: FontWeight.w500,color: CustomColors.MainColor)),
      //             ),
      //           ),
      //           SizedBox(width: 60,),
      //         ],
      //       ),
      //
      //       Expanded(
      //         child: GridView(
      //           padding: EdgeInsets.zero,
      //           gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
      //               crossAxisCount: 2,
      //               crossAxisSpacing: 5.0,
      //               mainAxisSpacing: 5.0,
      //               childAspectRatio: 0.8
      //
      //           ),
      //           physics: BouncingScrollPhysics(),
      //           children: [
      //             for(int index=0;index<menuModel!.products.length;index++)
      //                 Padding(
      //                   padding: const EdgeInsets.all(8.0),
      //                   child: GestureDetector(
      //                     onTap: (){
      //
      //                       Navigator.push(context,PageRouteBuilder(
      //
      //                         pageBuilder: (c, a1, a2) => MenuItemScreen(product:menuModel!.products[index],menuModel: menuModel,),
      //                         transitionsBuilder: (context, animation, secondaryAnimation, child) {
      //                           return FadeTransition(
      //                             opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
      //                             child: child,
      //                           );
      //                         },
      //                         transitionDuration: Duration(milliseconds: 300),
      //                       ));
      //
      //                     },
      //                     child: Container(
      //                       decoration: BoxDecoration(
      //                         color: Colors.white,
      //                         borderRadius: BorderRadius.circular(10),
      //
      //                         boxShadow: [
      //                           BoxShadow(
      //                             color: Colors.grey.withOpacity(0.5),
      //                             spreadRadius: 0,
      //                             blurRadius: 2,
      //                             offset: Offset(0, 1), // changes position of shadow
      //                           ),
      //                         ],
      //                       ),
      //                       child: Column(
      //                         crossAxisAlignment: CrossAxisAlignment.center,
      //                         children: [
      //                           Expanded(
      //                             child: Padding(
      //                               padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
      //                               child: Container(
      //
      //                                 child: ClipRRect(
      //                                   borderRadius: BorderRadius.circular(10),
      //                                   child: Image.asset(menuModel!.products[index].images[0]),
      //                                 ),
      //                               ),),
      //                           ),
      //                           Padding(
      //                             padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
      //                             child: Column(
      //                               crossAxisAlignment: CrossAxisAlignment.start,
      //                               mainAxisAlignment: MainAxisAlignment.start,
      //
      //                               children: [
      //                                 Container(child: Text(menuModel!.products[index].title,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,fontWeight: FontWeight.bold,)),),
      //                                 SizedBox(height: 4,),
      //                                 Container(child: Text(menuModel!.products[index].dimensions.toString(),style: TextStyle(fontSize: 10,fontWeight: FontWeight.w600,color: CustomColors.MainColor,)),),
      //                               ],
      //                             ),
      //                           ),
      //                         ],),
      //                     ),
      //                   ),
      //                 )
      //
      //           ],
      //
      //         ),
      //       ),
      //     ],
      //   ),
      // ):category != 112?
      // Column(
      //   crossAxisAlignment: CrossAxisAlignment.start,
      //   mainAxisAlignment: MainAxisAlignment.start,
      //   children: [
      //     SizedBox(height: 32,),
      //     Row(
      //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //       children: [
      //         BackButton(
      //           onPressed: (){
      //             setState(() {
      //               category=111;
      //             });
      //         },),
      //         Center(
      //           child: Padding(
      //             padding: const EdgeInsets.all(6.0),
      //             child: Text(menuModel!.categories.firstWhere((element) => element.id==category).name,
      //                 style: TextStyle(fontSize: 16,fontWeight: FontWeight.w500,color: CustomColors.MainColor)),
      //           ),
      //         ),
      //         SizedBox(width: 60,),
      //       ],
      //     ),
      //
      //     Expanded(
      //       child: GridView(
      //         gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
      //             crossAxisCount: 2,
      //             crossAxisSpacing: 5.0,
      //             mainAxisSpacing: 5.0,
      //             childAspectRatio: 0.8
      //
      //         ),
      //         physics: BouncingScrollPhysics(),
      //         padding: EdgeInsets.zero,
      //         children: [
      //           for(int index=0;index<menuModel!.products.length;index++)
      //             if(menuModel!.products[index].category == category)
      //               Padding(
      //                 padding: const EdgeInsets.all(8.0),
      //                 child: GestureDetector(
      //                   onTap: (){
      //
      //                     Navigator.push(context,PageRouteBuilder(
      //
      //                       pageBuilder: (c, a1, a2) => MenuItemScreen(product:menuModel!.products[index],menuModel: menuModel,),
      //                       transitionsBuilder: (context, animation, secondaryAnimation, child) {
      //                         return FadeTransition(
      //                           opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
      //                           child: child,
      //                         );
      //                       },
      //                       transitionDuration: Duration(milliseconds: 300),
      //                     ));
      //
      //                   },
      //                   child: Container(
      //                     decoration: BoxDecoration(
      //                       color: Colors.white,
      //                       borderRadius: BorderRadius.circular(10),
      //
      //                       boxShadow: [
      //                         BoxShadow(
      //                           color: Colors.grey.withOpacity(0.5),
      //                           spreadRadius: 0,
      //                           blurRadius: 2,
      //                           offset: Offset(0, 1), // changes position of shadow
      //                         ),
      //                       ],
      //                     ),
      //                     child: Column(
      //                       crossAxisAlignment: CrossAxisAlignment.center,
      //                       children: [
      //                         Expanded(
      //                           child: Padding(
      //                             padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
      //                             child: Container(
      //
      //                               child: ClipRRect(
      //                                 borderRadius: BorderRadius.circular(10),
      //                                 child: Image.asset(menuModel!.products[index].images[0]),
      //                               ),
      //                             ),),
      //                         ),
      //                         Padding(
      //                           padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
      //                           child: Column(
      //                             crossAxisAlignment: CrossAxisAlignment.start,
      //                             mainAxisAlignment: MainAxisAlignment.start,
      //
      //                             children: [
      //                               Container(child: Text(menuModel!.products[index].title,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,fontWeight: FontWeight.bold,)),),
      //                               SizedBox(height: 4,),
      //                               Container(child: Text(menuModel!.products[index].dimensions.toString(),style: TextStyle(fontSize: 10,fontWeight: FontWeight.w600,color: CustomColors.MainColor,)),),
      //                             ],
      //                           ),
      //                         ),
      //                       ],),
      //                   ),
      //                 ),
      //               )
      //
      //         ],
      //
      //       ),
      //     ),
      //   ],
      // ):
      // Column(
      //   children: [
      //
      //     Expanded(
      //       child: Container(
      //         height: 300,
      //         child: TabBarView(
      //             controller: _tabController,
      //             children: [
      //
      //
      //               MediaQuery.removePadding(
      //                 context: context,
      //                 removeTop: true,
      //
      //                 child: GridView.builder(
      //                   itemCount: menuModel!.products.length,
      //                   gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
      //                       crossAxisCount: 2,
      //                       crossAxisSpacing: 5.0,
      //                       mainAxisSpacing: 5.0,
      //                       childAspectRatio: 0.8
      //
      //                   ),
      //                   physics: BouncingScrollPhysics(),
      //                   itemBuilder: (context,index){
      //                       return Padding(
      //                         padding: const EdgeInsets.all(8.0),
      //                         child: GestureDetector(
      //                           onTap: (){
      //
      //                             Navigator.push(context,PageRouteBuilder(
      //
      //                               pageBuilder: (c, a1, a2) => MenuItemScreen(product:menuModel!.products[index],menuModel: menuModel,),
      //                               transitionsBuilder: (context, animation, secondaryAnimation, child) {
      //                                 return FadeTransition(
      //                                   opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
      //                                   child: child,
      //                                 );
      //                               },
      //                               transitionDuration: Duration(milliseconds: 300),
      //                             ));
      //
      //                           },
      //                           child: Container(
      //                             decoration: BoxDecoration(
      //                               color: Colors.white,
      //                               borderRadius: BorderRadius.circular(10),
      //
      //                               boxShadow: [
      //                                 BoxShadow(
      //                                   color: Colors.grey.withOpacity(0.5),
      //                                   spreadRadius: 0,
      //                                   blurRadius: 2,
      //                                   offset: Offset(0, 1), // changes position of shadow
      //                                 ),
      //                               ],
      //                             ),
      //                             child: Column(
      //                               crossAxisAlignment: CrossAxisAlignment.center,
      //                               children: [
      //                                 Expanded(
      //                                   child: Padding(
      //                                     padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
      //                                     child: Container(
      //
      //                                       child: ClipRRect(
      //                                         borderRadius: BorderRadius.circular(10),
      //                                         child: Image.asset(menuModel!.products[index].images[0]),
      //                                       ),
      //                                     ),),
      //                                 ),
      //                                 Padding(
      //                                   padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
      //                                   child: Column(
      //                                     crossAxisAlignment: CrossAxisAlignment.start,
      //                                     mainAxisAlignment: MainAxisAlignment.start,
      //
      //                                     children: [
      //                                       Container(child: Text(menuModel!.products[index].title,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,fontWeight: FontWeight.bold,)),),
      //                                       SizedBox(height: 4,),
      //                                       Container(child: Text(menuModel!.products[index].dimensions.toString(),style: TextStyle(fontSize: 10,fontWeight: FontWeight.w600,color: CustomColors.MainColor,)),),
      //                                     ],
      //                                   ),
      //                                 ),
      //                               ],),
      //                           ),
      //                         ),
      //                       );
      //                   },
      //                 ),
      //               ),
      //
      //               for(int item = 0;item<menuModel!.categories.length;item++)
      //                 MediaQuery.removePadding(
      //                   context: context,
      //                   removeTop: true,
      //                   child: GridView(
      //                     gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
      //                         crossAxisCount: 2,
      //                         crossAxisSpacing: 5.0,
      //                         mainAxisSpacing: 5.0,
      //                         childAspectRatio: 0.8
      //
      //                     ),
      //                     physics: BouncingScrollPhysics(),
      //                     children: [
      //                       for(int index=0;index<menuModel!.products.length;index++)
      //                         if(menuModel!.products[index].category == menuModel!.categories[item].id)
      //                           Padding(
      //                           padding: const EdgeInsets.all(8.0),
      //                           child: GestureDetector(
      //                             onTap: (){
      //
      //                               Navigator.push(context,PageRouteBuilder(
      //
      //                                 pageBuilder: (c, a1, a2) => MenuItemScreen(product:menuModel!.products[index],menuModel: menuModel,),
      //                                 transitionsBuilder: (context, animation, secondaryAnimation, child) {
      //                                   return FadeTransition(
      //                                     opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
      //                                     child: child,
      //                                   );
      //                                 },
      //                                 transitionDuration: Duration(milliseconds: 300),
      //                               ));
      //
      //                             },
      //                             child: Container(
      //                               decoration: BoxDecoration(
      //                                 color: Colors.white,
      //                                 borderRadius: BorderRadius.circular(10),
      //
      //                                 boxShadow: [
      //                                   BoxShadow(
      //                                     color: Colors.grey.withOpacity(0.5),
      //                                     spreadRadius: 0,
      //                                     blurRadius: 2,
      //                                     offset: Offset(0, 1), // changes position of shadow
      //                                   ),
      //                                 ],
      //                               ),
      //                               child: Column(
      //                                 crossAxisAlignment: CrossAxisAlignment.center,
      //                                 children: [
      //                                   Expanded(
      //                                     child: Padding(
      //                                       padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
      //                                       child: Container(
      //
      //                                         child: ClipRRect(
      //                                           borderRadius: BorderRadius.circular(10),
      //                                           child: Image.asset(menuModel!.products[index].images[0]),
      //                                         ),
      //                                       ),),
      //                                   ),
      //                                   Padding(
      //                                     padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
      //                                     child: Column(
      //                                       crossAxisAlignment: CrossAxisAlignment.start,
      //                                       mainAxisAlignment: MainAxisAlignment.start,
      //
      //                                       children: [
      //                                         Container(child: Text(menuModel!.products[index].title,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,fontWeight: FontWeight.bold,)),),
      //                                         SizedBox(height: 4,),
      //                                         Container(child: Text(menuModel!.products[index].dimensions.toString(),style: TextStyle(fontSize: 10,fontWeight: FontWeight.w600,color: CustomColors.MainColor,)),),
      //                                       ],
      //                                     ),
      //                                   ),
      //                                 ],),
      //                             ),
      //                           ),
      //                         )
      //
      //                     ],
      //
      //                   ),
      //                 ),
      //             ]),
      //       ),
      //     ),
      //   ],
      // ),
    );
  }
}
