import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:lili_store/models/menu_model.dart';
import 'package:lili_store/screens/details_screen.dart';
import 'package:lili_store/screens/menu_item_screen.dart';
import 'package:lili_store/utils/colors.dart';
import 'package:lili_store/widgets/decoration_styles.dart';

class ProductMenuScreen extends StatefulWidget {
  const ProductMenuScreen({Key? key}) : super(key: key);

  @override
  State<ProductMenuScreen> createState() => _ProductMenuScreenState();
}

class _ProductMenuScreenState extends State<ProductMenuScreen> with SingleTickerProviderStateMixin {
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

        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          //menu title
          // Center(
          //   child: Padding(
          //     padding: const EdgeInsets.all(6.0),
          //     child: Text('Menu',
          //         style: TextStyle(fontSize: 20,fontWeight: FontWeight.w500,color: CustomColors.MainColor)),
          //   ),
          // ),
          // //menu
          // GestureDetector(
          //   onTap: (){
          //     setState(() {
          //       category=112;
          //     });
          //   },
          //   child: Padding(
          //     padding: const EdgeInsets.all(6.0),
          //     child: Text('Best sellers',
          //         style: TextStyle(fontSize: 12,fontWeight: FontWeight.w500)),
          //   ),
          // ),
          // for(int i = 0;i<menuModel!.categories.length;i++)
            // GestureDetector(
            //   onTap: (){
            //     setState(() {
            //       category = menuModel!.categories[i].id;
            //     });
            //   },
            //   // child: Padding(
            //   //   padding: const EdgeInsets.all(6.0),
            //   //   child: Text(menuModel!.categories[i].name,
            //   //       style: TextStyle(fontSize: 12,fontWeight: FontWeight.w500)),
            //   // ),
            // ),
          //recently view
          SizedBox(height: 48,),
          Center(
            child: Text('MENU',style: TextStyle(fontSize: 18,color: CustomColors.white,fontWeight: FontWeight.w500),textAlign: TextAlign.center,),
          ),
          for(int i = 0;i<menuModel!.categories.length;i++)

            Column(
              children: [
                SizedBox(height: 12,),
                GestureDetector(
                  onTap: (){
                            Navigator.push(context,PageRouteBuilder(
                              pageBuilder: (c, a1, a2) => DetailsScreen(),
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
                    height: 100,
                      child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          flex: 1,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10,horizontal: 0.0),
                            child: Container(
                              child: Image.asset(menuModel!.products[i].images[0],width: 150,height: 150,fit: BoxFit.fill,),
                            ),),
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
                Container(
                  height: 1,
                  width: MediaQuery.of(context).size.width,
                  decoration: BoxDecoration(
                    color: CustomColors.white
                  ),
                )
              ],
            ),
        ],
            ),
      )
    );
  }
}
