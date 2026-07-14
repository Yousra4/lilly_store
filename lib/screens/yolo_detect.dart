import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lili_store/models/menu_model.dart';
import 'package:lili_store/utils/colors.dart';
import 'package:lili_store/utils/yolo_flutter_vision.dart';
import 'package:lili_store/widgets/custom_button.dart';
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
  final picker = ImagePicker();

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
    loadModel().then((value) {
      setState(() {});
    });

    loadData();
  }

  @override
  void dispose() {
    _yolo.close();
    super.dispose();
  }

  Future<void> classifyImage(File image) async {
    final output = await _yolo.detectOnImage(
      image,
      confThreshold: 0.3,
      iouThreshold: 0.45,
      classThreshold: 0.25,
    );
    setState(() {
      _output = output;
      _loading = false;
    });
    if (_output != null && _output!.isNotEmpty) {
      print(_output![0]);
    }
  }

  Future<void> loadModel() async {
    try {
      await _yolo.load(
        modelPath: 'assets/color_model/best-fp16.tflite',
        labelsPath: 'assets/color_model/labels.txt',
      );
    } catch (e) {
      print(222);
      print(e.toString());
    }
  }

  Future<void> pickImage() async {
    var image = await picker.pickImage(source: ImageSource.camera);
    if (image == null) return;

    setState(() {
      _image = File(image.path);
    });
    classifyImage(_image);
  }

  Future<void> pickGalleryImage() async {
    var image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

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
            if (_loading != true)
              _output != null
                  ? (_output!.isEmpty
                      ? Text(
                          'No Item matches',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          ),
                        )
                      : Column(
                          children: [
                            Text(_output![0]['label']?.toString() ?? ''),
                            if (_outputColor != null &&
                                _outputColor!.isNotEmpty)
                              Text(_outputColor![0]['label'].toString()),
                          ],
                        ))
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
