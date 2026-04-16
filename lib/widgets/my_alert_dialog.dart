import 'package:flutter/material.dart';
import 'package:lili_store/utils/colors.dart';


class MyAlertDialog extends StatefulWidget {
  final String? text;
  const MyAlertDialog({Key? key,this.text}) : super(key: key);

  @override
  State<MyAlertDialog> createState() => _MyAlertDialogState();
}

class _MyAlertDialogState extends State<MyAlertDialog> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.black.withOpacity(0.1),
      body: Container(
        color: CustomColors.black.withOpacity(0.1),
        child: Column(
          children: [
            Expanded(child: GestureDetector(
                onTap: (){
                  Navigator.pop(context);
                },
                child: Container(color: CustomColors.black.withOpacity(0.1),))),
            Container(
              color: CustomColors.black.withOpacity(0.1),
              width: MediaQuery.of(context).size.width,
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Container(
                  padding: const EdgeInsets.all(16.0),

                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      color: CustomColors.white,
                      boxShadow: [
                        BoxShadow(
                            blurRadius: 2,
                            offset: Offset(0,1),
                            color: CustomColors.black.withOpacity(0.2)
                        ),
                      ]
                  ),
                  child: Column(
                    children: [
                      Container(
                        child: Icon(
                          Icons.info_outline,size: 40, color: CustomColors.MainColor,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text('Alert',style: TextStyle(fontSize: 18,fontWeight: FontWeight.w600,color: CustomColors.black),),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(widget.text!,textAlign: TextAlign.center,style: TextStyle(fontSize: 16,fontWeight: FontWeight.w400,color: CustomColors.black),),
                      ),
                      SizedBox(
                        height: 16,
                      ),
                      // Padding(
                      //   padding: const EdgeInsets.symmetric(horizontal:16.0),
                      //   child: Row(
                      //     children: [
                      //       Expanded(
                      //         child: GestureDetector(
                      //           onTap: (){
                      //             Navigator.pop(context);
                      //           },
                      //           child: Container(
                      //             height: 36,
                      //             decoration: BoxDecoration(
                      //                 border: Border.all(color: CustomColors.MainColor,width: 1),
                      //                 borderRadius: BorderRadius.circular(30)
                      //             ),
                      //             child: Align(
                      //                 alignment: Alignment.center,
                      //                 child: Text('Cancel',style: TextStyle(color: CustomColors.MainColor),)),
                      //           ),
                      //         ),
                      //       ),
                      //       Padding(padding: EdgeInsets.only(left: 5,right: 5)),
                      //       Expanded(
                      //         child: GestureDetector(
                      //           onTap: (){
                      //             Navigator.pop(context,true);
                      //
                      //           },
                      //           child: Container(
                      //             height: 36,
                      //             decoration: BoxDecoration(
                      //                 border: Border.all(color: Colors.white,width: 1),
                      //                 borderRadius: BorderRadius.circular(30),
                      //                 color: CustomColors.MainColor
                      //             ),
                      //             child: Align(
                      //                 alignment: Alignment.center,
                      //                 child: Text('Continue any way',style: TextStyle(color: Colors.white),)),
                      //           ),
                      //         ),
                      //       ),
                      //     ],
                      //   ),
                      // ),
                    ],
                  ),

                ),
              ),
            ),
            Expanded(child: GestureDetector(
                onTap: (){
                  Navigator.pop(context);
                },
                child: Container(color: CustomColors.black.withOpacity(0.1),))),
          ],
        ),
      ),
    );
  }
}
