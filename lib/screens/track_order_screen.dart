import 'package:another_stepper/another_stepper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:lili_store/models/cart_model.dart';
import 'package:lili_store/screens/bottom_navigation_screen.dart';
import 'package:lili_store/utils/HexColor.dart';
import 'package:lili_store/utils/colors.dart';
import 'package:lili_store/utils/service.dart';
import 'package:lili_store/widgets/custom_button.dart';
import 'package:lili_store/widgets/decoration_styles.dart';

class TrackOrder extends StatefulWidget {
  const TrackOrder({Key? key}) : super(key: key);

  @override
  State<TrackOrder> createState() => _TrackOrderState();
}

class _TrackOrderState extends State<TrackOrder> {
  ServiceController serviceController = ServiceController();
  bool _loading = true;

  CartModel? cartModel;
  Future loadData() async {
    await serviceController.loadTrackFromSharedPref();
    setState(() {
      _loading = false;
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadData();
  }

  List<StepperData> stepperData = [
    StepperData(
        title: StepperText(
          "Requested",

        ),
        subtitle: StepperText("Your order has been placed"),
        iconWidget: Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
              color: CustomColors.MainColor,
              borderRadius: BorderRadius.all(Radius.circular(30))),
          child: const Icon(Icons.check_circle, color: Colors.white),
        )
    ),
    StepperData(
        title: StepperText("Confirmed"),
        subtitle: StepperText("Your order is being confirmed"),
        iconWidget: Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
              color: CustomColors.offWhite,
              borderRadius: BorderRadius.all(Radius.circular(30))),
          child: const Icon(Icons.check_circle, color: Colors.white),
        )
    ),
    StepperData(
        title: StepperText("Shipped"),
        subtitle: StepperText("Your order is being shipped"),
        iconWidget: Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
              color: CustomColors.offWhite,
              borderRadius: BorderRadius.all(Radius.circular(30))),
          child: const Icon(Icons.check_circle, color: Colors.white),
        )
    ),
    StepperData(
        title: StepperText("Out for delivery"),
        subtitle: StepperText(
            "Our delivery executive is on the way to deliver your item"),
        iconWidget: Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
              color: CustomColors.offWhite,
              borderRadius: BorderRadius.all(Radius.circular(30))),
          child: const Icon(Icons.check_circle, color: Colors.white),
        )
    ),
    StepperData(
      title: StepperText("Delivered",
          ),
        iconWidget: Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
              color: CustomColors.offWhite,
              borderRadius: BorderRadius.all(Radius.circular(30))),
          child: const Icon(Icons.check_circle, color: Colors.white),
        )

    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.SecondColor,

      body: Container(
        decoration: decorationBackground,
        child: _loading?Center(child:  SpinKitPulse(
          color: CustomColors.MainColor,
        )):
        Container(
        //   height: MediaQuery.of(context).size.height,
        //   width: MediaQuery.of(context).size.width,
        //   color: CustomColors.MainColor,
        //   child:Image.asset('assets/images/track.png',fit: BoxFit.cover,),
          child: Column(
            children: [
              SizedBox(height: 36,),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                      onTap: (){
                          Navigator.pop(context);

                      },
                      child: CustomBack()),
                  Container(
                    child: Text('Checkout',style: TextStyle(fontSize: 16,fontWeight: FontWeight.w500,color: Colors.white),),
                  ),
                  SizedBox(
                    width: 60,
                  ),
                ],
              ),

              Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5,horizontal: 20),
                    child: Text("Date : ${DateTime.now().year}/${DateTime.now().month}/${DateTime.now().day}",
                      style: TextStyle(color: CustomColors.white, fontSize: 12),),
                  ),
                ],
              ),
              Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5,horizontal: 20),
                    child: Text("Order ID: 232${DateTime.now().day.toString().padLeft(2,'0')}",
                      style: TextStyle(color: CustomColors.white,fontWeight: FontWeight.w500, fontSize: 12),),
                  ),
                ],
              ),
              Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5,horizontal: 20),
                    child: Text("ETA : 2 Days",
                      style: TextStyle(color: CustomColors.white, fontSize: 12),),
                  ),
                ],
              ),

              Padding(
                padding: const EdgeInsets.all(8.0),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height*.5,
                  child: Row(
                    children: [
                      Image.asset('assets/track_icons/track_line.png'),
                      SizedBox(
                        width: 12,
                      ),

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                        Row(
                          children: [
                            Container(
                              height: 36,
                              width: 36,
                              child: Image.asset('assets/track_icons/requested_icon.png') ,
                            ),
                            SizedBox(width: 12,),
                            Text('Requested',style: TextStyle(fontSize: 14,color: CustomColors.white,fontWeight: FontWeight.w500),)
                          ],
                        ),
                        Expanded(child: Container()),
                        Row(
                          children: [
                            Container(
                              height: 36,
                              width: 36,
                              child: Image.asset('assets/track_icons/confirmed.png') ,
                            ),
                            SizedBox(width: 12,),
                            Text('Confirmed',style: TextStyle(fontSize: 14,color: CustomColors.white,fontWeight: FontWeight.w500),)
                          ],
                        ),
                        Expanded(child: Container()),
                        Row(
                          children: [
                            Container(
                              height: 36,
                              width: 36,
                              child: Image.asset('assets/track_icons/shipped_icon.png') ,
                            ),
                            SizedBox(width: 12,),
                            Text('Shipped',style: TextStyle(fontSize: 14,color: CustomColors.white,fontWeight: FontWeight.w500),)
                          ],
                        ),
                        Expanded(child: Container()),
                        Row(
                          children: [
                            Container(
                              height: 36,
                              width: 36,
                              child: Image.asset('assets/track_icons/out_for_delivery_icon.png') ,
                            ),
                            SizedBox(width: 12,),
                            Text('Out for delivery',style: TextStyle(fontSize: 14,color: CustomColors.white,fontWeight: FontWeight.w500),)
                          ],
                        ),
                        Expanded(child: Container()),
                        Row(
                          children: [
                            Container(
                              height: 36,
                              width: 36,
                              child: Image.asset('assets/track_icons/delivered_icon.png') ,
                            ),
                            SizedBox(width: 12,),
                            Text('Delivered',style: TextStyle(fontSize: 14,color: CustomColors.white,fontWeight: FontWeight.w500),)
                          ],
                        ),
                      ],)
                    ],
                  ),
                ),
              ),
              // Padding(
              //   padding: const EdgeInsets.all(12.0),
              //   child: AnotherStepper(
              //     stepperList: stepperData,
              //     stepperDirection: Axis.vertical,
              //   ),
              // )
              Padding(
                padding: const EdgeInsets.symmetric(horizontal:32.0,vertical: 16),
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
                    height: 48,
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
    );
  }
}
