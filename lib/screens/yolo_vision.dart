import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:io' as io;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_vision/flutter_vision.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lili_store/models/menu_model.dart';
import 'package:lili_store/utils/colors.dart';
import 'package:lili_store/widgets/custom_button.dart';
import 'package:image/image.dart' as img;
import 'dart:ui' as ui;

import 'package:palette_generator/palette_generator.dart';


class YoloVision extends StatefulWidget {
  const YoloVision({Key? key}) : super(key: key);

  @override
  State<YoloVision> createState() => _YoloVisionState();
}

class _YoloVisionState extends State<YoloVision> {
  FlutterVision vision = FlutterVision();
  bool _loading = true;
  late File _image;
  List? _output;
  List? _outputColor;

  double? _imageWidth;
  double? _imageHeight;
  bool? _busy = false;
  List? _recognitions;
  List<Widget>? views = [];

  final picker = ImagePicker();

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
    vision.closeYoloModel();
  }

  MenuModel? menuModel;
  Future loadData() async {
    var data = await rootBundle.loadString("assets/product_menu.json");
    menuModel = MenuModel.fromJson(json.decode(data));
    setState(() {});
  }

  loadModel() async {
    try{
      await vision.loadYoloModel(
          labels: 'assets/labels.txt',
          modelPath: 'assets/best-fp16.tflite',
          modelVersion: "yolov5",
          numThreads: 1,
          useGpu: false).then((value) => print("model loaded"));
    } catch (e) {
      print("Failed to load the model");
      print(e.toString());
    }
  }

  image_output(image,byte) async{
    final result = await vision.yoloOnImage(
        bytesList: byte,
        imageHeight: image.height,
        imageWidth: image.width,
        iouThreshold: 0.8,
        confThreshold: 0.4,
        classThreshold: 0.7);
    return result;
  }

  camera_output(cameraImage) async{
    final result = await vision.yoloOnFrame(
        bytesList: cameraImage.planes.map((plane) => plane.bytes).toList(),
        imageHeight: cameraImage.height,
        imageWidth: cameraImage.width,
        iouThreshold: 0.4,
        confThreshold: 0.4,
        classThreshold: 0.5);
    return result;
  }

  pickImage() async {
    //this function to grab the image from camera
    var image = await picker.pickImage(source: ImageSource.camera);
    if (image == null) return;
    setState(() {
      _busy = true;
      _image = File(image.path);
    });
    var res=camera_output(_image);
    print(res);
    Navigator.pop(context);

    views = await classifyImage();

    // Navigator.pop(context);
  }

  pickGalleryImage() async {
    //this function to grab the image from gallery
    var image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    setState(() {
      _busy = true;
      _image = File(image.path);

    });
    Navigator.pop(context);
    views = await classifyImage();

    setState(() {

    });
    // Navigator.pop(context);
  }

  Future<List<Widget>?> classifyImage() async {
    List<Widget>  widgets = [];
    setState(() {
      _loading = false;
    });
    final img.Image? i = img.decodeImage(imageToByteListUint8(_image));
    var res = await image_output(i,imageToByteListUint8(_image));
    print(res.length);
    print(res);  //[{box: [80.1781005859375, 37.40983581542969, 229.7254638671875, 235.29388427734375, 0.7955854535102844], tag: skirt}]
    if (res is List<Map<String, dynamic>>) {
      // Convert box coordinates to CustomPaint format
      List<Widget> boxes = res.map((box) {
        return Positioned(
          left: box['box'][0],
          top: box['box'][1],
          width: box['box'][2] - box['box'][0],
          height: box['box'][3] - box['box'][1],
          child: Container(
            decoration: BoxDecoration(
              // border: Border.all(
              //   color: Colors.red,
              //   width: 2,
              // ),
            ),
          ),
        );
      }).toList();
    // Crop the detected object from the input image
      var detectedObject;
      for(int x=0;x<res.length;x++){
        var detectedObject = img.copyCrop(
          i!,
          res[x]['box'][0].toInt(),
          res[x]['box'][1].toInt(),
          (res[x]['box'][2] - res[x]['box'][0]).toInt(),
          (res[x]['box'][3] - res[x]['box'][1]).toInt(),
        );

        detectedObject = img.copyCrop(
          i,
          res[x]['box'][0].toInt(),
          res[x]['box'][1].toInt(),
          (res[x]['box'][2] - res[0]['box'][0]).toInt(),
          (res[x]['box'][3] - res[0]['box'][1]).toInt(),
        );

        // Convert cropped image to color palette
        final ui.Image uiImage = await loadImageFromMemory(
          Uint8List.fromList(img.encodePng(detectedObject)),
        );
        final PaletteGenerator paletteGenerator = await PaletteGenerator.fromImage(uiImage);

        // Get most dominant color from color palette
        final Color dominantColor = paletteGenerator.dominantColor!.color;

        // Display detected object and its dominant color
        widgets.add(Stack(
          children: [
            Image.memory(
              Uint8List.fromList(img.encodePng(detectedObject)),
            ),
            ...boxes,
            Positioned(
              left: 30,
              top: 20,
              child: Container(
                padding: EdgeInsets.all(4),
                color: Colors.black.withOpacity(0.7),
                child: Text(
                  res[x]['tag'],
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 30,
              top: 50,
              child: Container(
                width: 40,
                height: 20,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white),
                  color: dominantColor,
                ),
              ),
            ),
          ],
        )) ;
      }

    }
    return widgets;

  }

  Future<ui.Image> loadImageFromMemory(Uint8List imageData) async {
    final Completer<ui.Image> completer = Completer();
    final ui.Codec codec = await ui.instantiateImageCodec(imageData);
    final ui.FrameInfo frameInfo = await codec.getNextFrame();
    completer.complete(frameInfo.image);
    return completer.future;
  }

  Uint8List imageToByteListUint8(File file) {
    List<int> imageBytes = file.readAsBytesSync();
    return Uint8List.fromList(imageBytes);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          'Clothes Classification',
          style: TextStyle(color: CustomColors.black),
        ),
      ),
      body: Container(
        color: CustomColors.white,
        alignment: Alignment.center,
        child: Column(
          children: [
            SizedBox(
              height: 12,
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  _loading == true
                      ? Container(
                    height: MediaQuery.of(context).size.width * 0.5,
                    width: MediaQuery.of(context).size.width * 0.5,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        color: CustomColors.offWhite.withOpacity(0.2)),
                    child: Icon(
                      Icons.image_outlined,
                      color: CustomColors.offWhite,
                      size: 40,
                    ),
                  )
                      : Container(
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
                        onPressed: () {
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
            Container(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.width,
                child: views!.length!=0?Container(
                  height: 180,
                  child:ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for(int i=0;i<views!.length;i++)
                        views![i]
                  ],),
                ):SizedBox()),
            if (_loading != true)
              _output != null
                  ? _output!.isEmpty
                  ? Text(
                _output!.isEmpty
                    ? 'No Item matches'
                    : 'The cloth is: ${_output![0]["label"]}',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              )
                  : Column(
                children: [
                  Text(_output![0]["label"]),
                  if (_outputColor != null)
                    if (_outputColor!.isNotEmpty)
                      Text(_outputColor![0]["label"]),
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
