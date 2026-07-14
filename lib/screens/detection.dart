import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lili_store/models/menu_model.dart';
import 'package:lili_store/utils/yolo_flutter_vision.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  File? _image;
  final picker = ImagePicker();

  List? _recognitions;
  bool _busy = true;
  double? _imageWidth;
  double? _imageHeight;

  MenuModel? menuModel;

  final _yolo = YoloFlutterVisionRunner();

  Future<void> loadData() async {
    var data = await rootBundle.loadString('assets/product_menu.json');
    menuModel = MenuModel.fromJson(json.decode(data));
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    loadData();
    loadModel().then((val) {
      setState(() {
        _busy = false;
      });
    });
  }

  @override
  void dispose() {
    _yolo.close();
    super.dispose();
  }

  Future<void> loadModel() async {
    await _yolo.load(
      modelPath: 'assets/best-fp16.tflite',
      labelsPath: 'assets/labels.txt',
    );
  }

  Future<void> detectObject(File image) async {
    print(1221221);
    final recognitions = await _yolo.detectOnImage(
      image,
      confThreshold: 0.3,
      iouThreshold: 0.45,
      classThreshold: 0.25,
    );
    print(2323554);
    FileImage(image)
        .resolve(ImageConfiguration())
        .addListener(ImageStreamListener((ImageInfo info, bool _) {
      setState(() {
        _imageWidth = info.image.width.toDouble();
        _imageHeight = info.image.height.toDouble();
      });
    }));
    setState(() {
      _recognitions = recognitions;
    });
  }

  List<Widget> renderBoxes(Size screen) {
    if (_recognitions == null) return [];
    if (_imageWidth == null || _imageHeight == null) return [];

    double factorX = screen.width;
    double factorY = screen.width * _imageHeight! / _imageWidth!;

    Color blue = Colors.blue;

    return _recognitions!.map((re) {
      return Container(
        child: Positioned(
            left: re['rect']['x'] * factorX,
            top: re['rect']['y'] * factorY,
            width: re['rect']['w'] * factorX,
            height: re['rect']['h'] * factorY,
            child: ((re['confidenceInClass'] > 0.50))
                ? Container(
                    decoration: BoxDecoration(
                        border: Border.all(
                      color: blue,
                      width: 3,
                    )),
                    child: Text(
                      '${re['detectedClass']} ${(re['confidenceInClass'] * 100).toStringAsFixed(0)}%',
                      style: TextStyle(
                        background: Paint()..color = blue,
                        color: Colors.white,
                        fontSize: 15,
                      ),
                    ),
                  )
                : Container()),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    List<Widget> stackChildren = [];

    stackChildren.add(Positioned(
      child: _image == null
          ? Container(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text('Please Select an Image'),
                ],
              ),
            )
          : Container(
              child: Image.file(_image!),
            ),
    ));

    stackChildren.addAll(renderBoxes(size));

    if (_busy) {
      stackChildren.add(
          Center(
        child: CircularProgressIndicator(),
      ));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Object Detector'),
      ),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: <Widget>[
          FloatingActionButton(
            heroTag: 'Fltbtn2',
            child: Icon(Icons.camera_alt),
            onPressed: getImageFromCamera,
          ),
          SizedBox(
            width: 10,
          ),
          FloatingActionButton(
            heroTag: 'Fltbtn1',
            child: Icon(Icons.photo),
            onPressed: getImageFromGallery,
          ),
        ],
      ),
      body: Container(
        alignment: Alignment.center,
        child: Stack(
          children: stackChildren,
        ),
      ),
    );
  }

  Future<void> getImageFromCamera() async {
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    setState(() {
      if (pickedFile != null) {
        _image = File(pickedFile.path);
      } else {
        print('No image Selected');
      }
    });
    if (_image != null) detectObject(_image!);
  }

  Future<void> getImageFromGallery() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    setState(() {
      if (pickedFile != null) {
        _image = File(pickedFile.path);
      } else {
        print('No image Selected');
      }
    });
    if (_image != null) detectObject(_image!);
  }
}
