import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lili_store/utils/yolo_flutter_vision.dart';

class TfliteHome extends StatefulWidget {
  @override
  _TfliteHomeState createState() => _TfliteHomeState();
}

class _TfliteHomeState extends State<TfliteHome> {
  File? _image;

  double? _imageWidth;
  double? _imageHeight;
  bool _busy = false;

  List? _recognitions;

  final _yolo = YoloFlutterVisionRunner();

  @override
  void initState() {
    super.initState();
    _busy = true;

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
    try {
      await _yolo.load(
        modelPath: 'assets/best-fp16.tflite',
        labelsPath: 'assets/labels.txt',
      );
    } on PlatformException {
      print('Failed to load the model');
    }
  }

  Future<void> selectFromImagePicker() async {
    XFile? image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image == null) return;
    setState(() {
      _busy = true;
    });
    predictImage(File(image.path));
  }

  Future<void> predictImage(File image) async {
    await ssdMobileNet(image);

    FileImage(image).resolve(ImageConfiguration()).addListener(
      ImageStreamListener((ImageInfo info, bool _) {
        setState(() {
          _imageWidth = info.image.width.toDouble();
          _imageHeight = info.image.height.toDouble();
        });
      }),
    );

    setState(() {
      _image = image;
      _busy = false;
    });
  }

  Future<void> ssdMobileNet(File image) async {
    final recognitions = await _yolo.detectOnImage(
      image,
      confThreshold: 0.5,
      iouThreshold: 0.5,
      classThreshold: 0.5,
    );
    print(125);
    setState(() {
      _recognitions = recognitions;
    });
  }

  List<Widget> renderBoxes(Size screen) {
    if (_recognitions == null) return [];

    return _recognitions!.map((re) {
      if (re['confidenceInClass'] < 0.5) return Container();

      var rect = Rect.fromLTWH(
        re['rect']['x'],
        re['rect']['y'],
        re['rect']['w'],
        re['rect']['h'],
      );

      return Positioned(
        left: rect.left * screen.width,
        top: rect.top * screen.height,
        width: rect.width * screen.width,
        height: rect.height * screen.height,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: Colors.red,
              width: 3,
            ),
          ),
          child: Text(
            '${re['detectedClass']} ${(re['confidenceInClass'] * 100).toStringAsFixed(0)}%',
            style: TextStyle(
              background: Paint()..color = Colors.red,
              color: Colors.white,
              fontSize: 15,
            ),
          ),
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    List<Widget> stackChildren = [];

    stackChildren.add(Positioned(
      top: 0.0,
      left: 0.0,
      width: size.width,
      child: _image == null
          ? Text('No Image Selected')
          : Image.file(_image!),
    ));

    stackChildren.addAll(renderBoxes(size));

    if (_busy) {
      stackChildren.add(Center(
        child: CircularProgressIndicator(),
      ));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Object detetction'),
        backgroundColor: Colors.red,
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.image),
        backgroundColor: Colors.red,
        tooltip: 'Pick Image from gallery',
        onPressed: selectFromImagePicker,
      ),
      body: Stack(
        children: stackChildren,
      ),
    );
  }
}
