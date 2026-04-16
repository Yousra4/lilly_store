import 'package:flutter/material.dart';
import 'package:lili_store/utils/colors.dart';

class CameraWidgetPopup extends StatefulWidget {
  final VoidCallback? pickGalleryImage;
  final VoidCallback? pickImage;
  const CameraWidgetPopup({Key? key,this.pickGalleryImage,this.pickImage}) : super(key: key);

  @override
  State<CameraWidgetPopup> createState() => _CameraWidgetPopupState();
}

class _CameraWidgetPopupState extends State<CameraWidgetPopup> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.black.withOpacity(0.2),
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
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal:32.0),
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
                        padding: const EdgeInsets.all(8.0),
                        child: GestureDetector(
                          onTap: widget.pickGalleryImage,
                          child: Container(
                            decoration: BoxDecoration(
                              color: CustomColors.white,
                              borderRadius: BorderRadius.circular(25),
                              border: Border.all(
                                  color: CustomColors.MainColor
                              ),
                            ),
                            child: Row(
                              children: <Widget>[
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Container(
                                    height: 24,
                                    width: 24,
                                    child: Image.asset('assets/checkout_icons/gallery_icon.png'),
                                  ),
                                ),
                                Text('Gallery'),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: GestureDetector(
                          onTap: widget.pickImage,
                          child: Container(
                            decoration: BoxDecoration(
                              color: CustomColors.white,
                              borderRadius: BorderRadius.circular(25),
                              border: Border.all(
                                  color: CustomColors.MainColor
                              ),
                            ),
                            child: Row(
                              children: <Widget>[
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Container(
                                    height: 24,
                                    width: 24,
                                    child: Image.asset('assets/checkout_icons/camera_icon.png'),
                                  ),
                                ),
                                Text('Camera'),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: GestureDetector(
                          onTap: (){
                            Navigator.pop(context);

                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: CustomColors.white,
                              borderRadius: BorderRadius.circular(25),
                              border: Border.all(
                                  color: CustomColors.MainColor
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Container(
                                    height: 24,

                                  ),
                                ),
                                Text('Cancel'),
                              ],
                            ),
                          ),
                        ),
                      ),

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
