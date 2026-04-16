import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:lili_store/models/profile_model.dart';
import 'package:lili_store/providers/model_hud.dart';
import 'package:lili_store/providers/user_provider.dart';
import 'package:lili_store/screens/bottom_navigation_screen.dart';
import 'package:lili_store/utils/colors.dart';
import 'package:lili_store/utils/constants.dart';
import 'package:lili_store/utils/service.dart';
import 'package:lili_store/widgets/DimensionDialog.dart';
import 'package:lili_store/widgets/custom_button.dart';
import 'package:lili_store/widgets/custom_text_field.dart';
import 'package:provider/provider.dart';

class SizeRecommendationsDialog extends StatefulWidget {
  const SizeRecommendationsDialog({Key? key,}) : super(key: key);
  @override
  _SizeRecommendationsDialogState createState() => _SizeRecommendationsDialogState();
}

class _SizeRecommendationsDialogState extends State<SizeRecommendationsDialog> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.black.withOpacity(0.2),
      body: Container(
        color: CustomColors.black.withOpacity(0.2),

        child: Column(
          children: [
            Expanded(child: GestureDetector(
                onTap: (){
                  Navigator.pop(context);
                },
                child: Container(color: CustomColors.black.withOpacity(0.1),))),
            Container(
              color: CustomColors.black.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Container(
                  padding: const EdgeInsets.all(8.0),

                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      color: CustomColors.MainColor,
                      // image: DecorationImage(
                      //     image: AssetImage('assets/images/patern_lili.png'),
                      //     fit: BoxFit.cover
                      // ),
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
                      Row(
                        children: [
                          GestureDetector(
                            onTap: (){
                              Navigator.pop(context);
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Icon(Icons.close,color: CustomColors.white,),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Container(
                          //     height: 50,
                          //     width: 50,
                          //     child: Image.asset('assets/track_icons/shipped_icon.png')),
                          // SizedBox(width: 20,),
                          Text('Size Chart',style: TextStyle(fontSize: 16,color: CustomColors.white,fontWeight: FontWeight.w600),),
                        ],
                      ),
                      SizedBox(
                        height: 16,
                      ),
                      Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: CustomColors.white,
                          borderRadius: BorderRadius.circular(12)
                        ),
                        child: Row(
                          children: [
                          Expanded(child: Container(
                            alignment: Alignment.center,
                            child: Text('size',style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500),),)),
                          Expanded(child: Container(
                            alignment: Alignment.center,
                            child: Text('Bust',style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500),),)),
                          Expanded(child: Container(
                            alignment: Alignment.center,
                            child: Text('Waist',style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500),),)),
                          Expanded(child: Container(
                            alignment: Alignment.center,
                            child: Text('Hips',style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500),),)),
                        ],
                        ),
                      ),
                      SizedBox(
                        height: 8,
                      ),
                      Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: CustomColors.white,
                          borderRadius: BorderRadius.circular(12)
                        ),
                        child: Row(
                          children: [
                          Expanded(child: Container(
                            alignment: Alignment.center,
                            child: Text('XS',style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500),),)),
                          Expanded(child: Container(
                            alignment: Alignment.center,
                            child: Text('75- 82.5',style: TextStyle(fontSize: 14,),),)),
                          Expanded(child: Container(
                            alignment: Alignment.center,
                            child: Text('59.5-66',style: TextStyle(fontSize: 14,),),)),
                          Expanded(child: Container(
                            alignment: Alignment.center,
                            child: Text('83.5-90',style: TextStyle(fontSize: 14,),),)),
                        ],
                        ),
                      ),
                      SizedBox(
                        height: 8,
                      ),
                      Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                            color: CustomColors.white,
                            borderRadius: BorderRadius.circular(12)
                        ),
                        child: Row(
                          children: [
                            Expanded(child: Container(
                              alignment: Alignment.center,
                              child: Text('Small',style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500),),)),
                            Expanded(child: Container(
                              alignment: Alignment.center,
                              child: Text('82.5-90',style: TextStyle(fontSize: 14,),),)),
                            Expanded(child: Container(
                              alignment: Alignment.center,
                              child: Text('66-73.5',style: TextStyle(fontSize: 14,),),)),
                            Expanded(child: Container(
                              alignment: Alignment.center,
                              child: Text('90- 97.5',style: TextStyle(fontSize: 14,),),)),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 8,
                      ),
                      Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                            color: CustomColors.white,
                            borderRadius: BorderRadius.circular(12)
                        ),
                        child: Row(
                          children: [
                            Expanded(child: Container(
                              alignment: Alignment.center,
                              child: Text('Medium',style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500),),)),
                            Expanded(child: Container(
                              alignment: Alignment.center,
                              child: Text('90-96.5',style: TextStyle(fontSize: 14,),),)),
                            Expanded(child: Container(
                              alignment: Alignment.center,
                              child: Text('73.5-80',style: TextStyle(fontSize: 14,),),)),
                            Expanded(child: Container(
                              alignment: Alignment.center,
                              child: Text('97.5-104',style: TextStyle(fontSize: 14,),),)),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 8,
                      ),
                      Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                            color: CustomColors.white,
                            borderRadius: BorderRadius.circular(12)
                        ),
                        child: Row(
                          children: [
                            Expanded(child: Container(
                              alignment: Alignment.center,
                              child: Text('Large',style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500),),)),
                            Expanded(child: Container(
                              alignment: Alignment.center,
                              child: Text('96.5-104',style: TextStyle(fontSize: 14,),),)),
                            Expanded(child: Container(
                              alignment: Alignment.center,
                              child: Text('80- 87.6',style: TextStyle(fontSize: 14,),),)),
                            Expanded(child: Container(
                              alignment: Alignment.center,
                              child: Text('104-111.5',style: TextStyle(fontSize: 14,),),)),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 16,
                      )
                    ],
                  ),
                ),
              ),
            ),
            Expanded(child: GestureDetector(
                onTap: (){
                  Navigator.pop(context);
                },
                child: Container(color: CustomColors.black.withOpacity(0.1),))),          ],
        ),
      ),
    );
  }



}
