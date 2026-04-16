import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lili_store/models/menu_model.dart';
import 'package:lili_store/screens/menu_item_screen.dart';
import 'package:lili_store/utils/colors.dart';
import 'package:lili_store/widgets/custom_button.dart';
import 'package:tflite/tflite.dart';
import 'package:image_picker/image_picker.dart';

class YoloScreen extends StatefulWidget {
  const YoloScreen({super.key});

  @override
  _YoloScreenState createState() => _YoloScreenState();
}

class _YoloScreenState extends State<YoloScreen> {
  bool _loading = true;
  late File _image;
  List? _output;
  List? _outputColor;
  final picker = ImagePicker(); //allows us to pick image from gallery or camera

  MenuModel? menuModel;
  Future loadData() async {
    var data = await rootBundle.loadString("assets/product_menu.json");
    menuModel = MenuModel.fromJson(json.decode(data));
    setState(() {
    });
  }


  @override
  void initState() {
    //initS is the first function that is executed by default when this class is called
    super.initState();
    loadModel().then((value) {
      setState(() {});

    });


    loadData();
  }

  @override
  void dispose() {
    //dis function disposes and clears our memory
    super.dispose();
    Tflite.close();
  }

  classifyImage(File image) async {
    //this function runs the model on the image
    var output = await Tflite.detectObjectOnImage(
      path: image.path,
      model: 'YOLO',
        imageMean: 0.0,
        imageStd: 255.0,
        threshold: 0.3,       // defaults to 0.1
        numResultsPerClass: 2,// defaults to 5
        blockSize: 32,        // defaults to 32
        numBoxesPerBlock: 5,  // defaults to 5
        asynch: true
    );
    setState(() {
      _output = output!;
      _loading = false;
    });
    print(_output![0]);

    // loadModelColors().then((value) {
    //   setState(() {});
    //   print(1221);
    //   classifyImageColor(image);
    // });
  }

  classifyImageColor(File image) async {
    //this function runs the model on the image
    var output = await Tflite.runModelOnImage(
      path: image.path,
      numResults: 10, //the amout of categories our neural network can predict (here no. of animals)
      threshold: 0.5,
      imageMean: 127.5,
      imageStd: 127.5,
    );
    setState(() {
      _outputColor = output!;
      _loading = false;
    });
    loadModel().then((value) {
      setState(() {});

    });

  }

  loadModel() async {
    //this function loads our model
    try{
    await Tflite.loadModel(
      model: 'assets/color_model/best-fp16.tflite',
      labels: 'assets/color_model/labels.txt',
    );
    }catch (e){
      print(222);
      print(e.toString());
    }
  }

  pickImage() async {
    //this function to grab the image from camera
    var image = await picker.pickImage(source: ImageSource.camera);
    if (image == null) return null;

    setState(() {
      _image = File(image.path);
    });
    classifyImage(_image);
    // Navigator.pop(context);
  }

  pickGalleryImage() async {
    //this function to grab the image from gallery
    var image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return null;

    setState(() {
      _image = File(image.path);
    });
    classifyImage(_image);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          'Clothes Classification',style: TextStyle(color: CustomColors.black),
        ),
      ),
      body: Container(
        color: CustomColors.white,
        alignment: Alignment.center,
        child: Column(
          children: [
            SizedBox(height: 12,),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  _loading== true?Container(
                    height: MediaQuery.of(context).size.width * 0.5,
                    width: MediaQuery.of(context).size.width * 0.5,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        color: CustomColors.offWhite.withOpacity(0.2)
                    ),
                    child: Icon(Icons.image_outlined,color: CustomColors.offWhite,size: 40,),
                  ):
                  Container(
                    height: MediaQuery.of(context).size.width * 0.5,
                    width: MediaQuery.of(context).size.width * 0.5,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: Image.file(
                        _image,
                        fit: BoxFit.fill,
                      ),
                    ),
                  ),
                  Expanded(
                    child: CustomButton(
                        onPressed: (){
                          _onAlertPress();
                        },
                        text: 'Scan'),
                  )
                ],
              ),
            ),
            Divider(
              height: 25,
              thickness: 1,
            ),
            // ignore: unnecessary_null_comparison
            if(_loading!=true)
              _output != null
                  ? _output!.isEmpty?Text(
                _output!.isEmpty?'No Item matches':'The cloth is: ${_output![0]["label"]}',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              )
                  : Column(
                children: [
                  Text(_output![0]["label"]),
                  if(_outputColor!=null)
                    if(_outputColor!.isNotEmpty)
                      Text(_outputColor![0]["label"]),


                  //         Row(
                  //           children: [
                  //             Padding(
                  //               padding: const EdgeInsets.all(8.0),
                  //               child: Text('Related to',style: TextStyle(fontSize: 14,color: CustomColors.black,fontWeight: FontWeight.w500),),
                  //             ),
                  //           ],
                  //         ),
                  //         Padding(
                  //   padding: const EdgeInsets.all(8.0),
                  //   child: GestureDetector(
                  //         onTap: (){
                  //
                  //           Navigator.push(context,PageRouteBuilder(
                  //
                  //             pageBuilder: (c, a1, a2) => MenuItemScreen(product:menuModel!.products.firstWhere((element) => element.title==_output[0]["label"]),menuModel: menuModel,),
                  //             transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  //               return FadeTransition(
                  //                 opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                  //                 child: child,
                  //               );
                  //             },
                  //             transitionDuration: Duration(milliseconds: 300),
                  //           ));
                  //
                  //         },
                  //         child: Container(
                  //           height: 100,
                  //           decoration: BoxDecoration(
                  //             color: Colors.white,
                  //             borderRadius: BorderRadius.circular(10),
                  //
                  //             boxShadow: [
                  //               BoxShadow(
                  //                 color: Colors.grey.withOpacity(0.5),
                  //                 spreadRadius: 0,
                  //                 blurRadius: 2,
                  //                 offset: Offset(0, 1), // changes position of shadow
                  //               ),
                  //             ],
                  //           ),
                  //           child: Row(
                  //             crossAxisAlignment: CrossAxisAlignment.center,
                  //             children: [
                  //               Expanded(
                  //                 child: Padding(
                  //                   padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                  //                   child: Container(
                  //
                  //                     child: ClipRRect(
                  //                       borderRadius: BorderRadius.circular(10),
                  //                       child: Image.asset(menuModel!.products.firstWhere((element) => element.title==_output[0]["label"]).images[0]),
                  //                     ),
                  //                   ),),
                  //               ),
                  //               Expanded(
                  //                 flex: 2,
                  //                 child: Padding(
                  //                   padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                  //                   child: Column(
                  //                     crossAxisAlignment: CrossAxisAlignment.start,
                  //                     mainAxisAlignment: MainAxisAlignment.start,
                  //
                  //                     children: [
                  //                       Container(child: Text(menuModel!.products.firstWhere((element) => element.title==_output[0]["label"]).title,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,fontWeight: FontWeight.bold,)),),
                  //                       SizedBox(height: 4,),
                  //                       Container(child: Text(menuModel!.products.firstWhere((element) => element.title==_output[0]["label"]).dimensions.toString(),style: TextStyle(fontSize: 10,fontWeight: FontWeight.w600,color: CustomColors.MainColor,)),),
                  //                     ],
                  //                   ),
                  //                 ),
                  //               ),
                  //             ],),
                  //         ),
                  //   ),
                  // ),
                  //         Row(
                  //           children: [
                  //             Padding(
                  //               padding: const EdgeInsets.all(8.0),
                  //               child: Text('Matching',style: TextStyle(fontSize: 14,color: CustomColors.black,fontWeight: FontWeight.w500),),
                  //             ),
                  //           ],
                  //         ),
                  //         SizedBox(
                  //           height: 180,
                  //           child: ListView.builder(
                  //             scrollDirection: Axis.horizontal,
                  //             itemCount: menuModel!.products.firstWhere((element) => element.title==_output[0]["label"]).matchingProduct.length,
                  //             itemBuilder: (context,index) {
                  //               return Padding(
                  //                 padding: const EdgeInsets.all(8.0),
                  //                 child: GestureDetector(
                  //                   onTap: (){
                  //
                  //                     Navigator.push(context,PageRouteBuilder(
                  //
                  //                       pageBuilder: (c, a1, a2) => MenuItemScreen(product:menuModel!.products.firstWhere((element) => element.id==menuModel!.products.firstWhere((element) => element.title==_output[0]["label"]).matchingProduct[index]),menuModel: menuModel,),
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
                  //                     height: 160,
                  //                     width: 120,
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
                  //                         Padding(
                  //                           padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                  //                           child: Container(
                  //                             height: 140,
                  //                             child: ClipRRect(
                  //                               borderRadius: BorderRadius.circular(10),
                  //                               child: Image.asset(menuModel!.products.firstWhere((element) => element.id==menuModel!.products.firstWhere((element) => element.title==_output[0]["label"]).matchingProduct[index]).images[0]),
                  //                             ),
                  //                           ),),
                  //                         Padding(
                  //                           padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                  //                           child: Column(
                  //                             crossAxisAlignment: CrossAxisAlignment.start,
                  //                             mainAxisAlignment: MainAxisAlignment.start,
                  //                             children: [
                  //
                  //                             ],
                  //                           ),
                  //                         ),
                  //                       ],),
                  //                   ),
                  //                 ),
                  //               );
                  //             }
                  //           ),
                  //         ),

                ],
              )
                  : Container(),

          ],
        ),
      ),
    );
  }

  void _onAlertPress() async {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return CupertinoAlertDialog(
            actions: [
              CupertinoDialogAction(
                isDefaultAction: true,
                child: Column(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Icon(Icons.image),
                    ),
                    Text('Gallery'),
                  ],
                ),
                onPressed: pickGalleryImage,
              ),
              CupertinoDialogAction(
                isDefaultAction: true,
                child: Column(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Icon(Icons.camera_alt_outlined),
                    ),
                    Text('Take Photo'),
                  ],
                ),
                onPressed: pickImage,
              ),
            ],
          );
        });
  }

}
