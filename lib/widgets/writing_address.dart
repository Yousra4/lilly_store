import 'package:flutter/material.dart';

import 'package:flutter/material.dart';
import 'package:lili_store/utils/colors.dart';
import 'package:lili_store/widgets/custom_button.dart';
import 'package:lili_store/widgets/custom_text_field.dart';
import 'package:video_player/video_player.dart';

class WritingAddressPopup extends StatefulWidget {
  final String? text;
  const WritingAddressPopup({Key? key,this.text}) : super(key: key);

  @override
  State<WritingAddressPopup> createState() => _WritingAddressPopupState();
}

class _WritingAddressPopupState extends State<WritingAddressPopup> {
  String address='';

  @override
  void initState() {

    super.initState();

    if(widget.text!=null){
      address = widget.text!;
    }
  }

  @override
  void dispose() {
    super.dispose();
  }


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
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Container(
                padding: const EdgeInsets.all(8.0),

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
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Text('Write your address',style: TextStyle(fontSize: 14,fontWeight: FontWeight.w400,color: CustomColors.MainColor),),
                    ),

                    CustomTextField(
                      hint: 'Address',
                      initialValue: address,
                      onClick: (val){
                        setState(() {
                          address = val!;
                        });
                      },
                    ),

                    SizedBox(
                      height: 16,
                    ),

                    CustomButton(
                        text: 'Save',
                      color: address==''?CustomColors.grey:null,
                      onPressed: (){
                          if(address!=''){
                            Navigator.pop(context,address);
                          }
                      },
                    ),
                    SizedBox(
                      height: 16,
                    ),
                  ],
                ),
              ),
            ),
            Expanded(child: GestureDetector(
                onTap: (){
                  Navigator.pop(context);
                },
                child: Container(color: CustomColors.black.withOpacity(0.01),))),          ],
        ),
      ),
    );
  }
}


