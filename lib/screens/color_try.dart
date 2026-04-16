// import 'dart:io';
//
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_pytorch/flutter_pytorch.dart';
// import 'package:flutter_pytorch/pigeon.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:tflite_flutter/tflite_flutter.dart';
//
// class ColorTry extends StatefulWidget {
//   @override
//   _ColorTryState createState() => _ColorTryState();
// }
//
// class _ColorTryState extends State<ColorTry> {
//   File? _imageFile;
//   ModelObjectDetection? _objectModel;
//   String? _imagePrediction;
//   List? _prediction;
//   File? _image;
//   ImagePicker _picker = ImagePicker();
//   bool objectDetection = false;
//   List<ResultObjectDetection?> objDetect = [];
//
//   @override
//   void initState() {
//     super.initState();
//     loadModel();
//   }
//
//   Future loadModel() async {
//     String pathObjectDetectionModel = "assets/models/best.torchscript";
//     try {
//       print(1112);
//       _objectModel = await FlutterPytorch.loadObjectDetectionModel(
//         //Remeber here 80 value represents number of classes for custom model it will be different don't forget to change this.
//           pathObjectDetectionModel, 80, 640, 640,
//           labelPath: "assets/labels/labels.txt");
//       print(1113);
//
//     } catch (e) {
//       if (e is PlatformException) {
//         print("only supported for android, Error is $e");
//       } else {
//         print("Error is $e");
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Image Classification'),
//       ),
//       body: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               //Image with Detections....
//               Expanded(
//                 child: Container(
//                   height: 150,
//                   width: 300,
//                   child: objDetect.isNotEmpty
//                       ? _image == null
//                       ? Text('No image selected.')
//                       : _objectModel!.renderBoxesOnImage(_image!, objDetect)
//                       : _image == null
//                       ? Text('No image selected.')
//                       : Image.file(_image!),
//                 ),
//               ),
//               Center(
//                 child: Visibility(
//                   visible: _imagePrediction != null,
//                   child: Text("$_imagePrediction"),
//                 ),
//               ),
//               //Button to click pic
//               ElevatedButton(
//                 onPressed: () {
//                   runObjectDetection();
//                 },
//                 child: const Icon(Icons.camera),
//               )
//             ],
//           )),
//
//     );
//   }
//
//   // Finally create a object detection function to get the inferences of the image detected:
//   Future runObjectDetection() async {
//     //pick an image
//
//     final XFile? image = await _picker.pickImage(
//         source: ImageSource.gallery, maxWidth: 200, maxHeight: 200);
//     print(1332);
//     Uint8List imageAsBytes = await File(image!.path).readAsBytes();
//     print(1333);
//     objDetect = await _objectModel!.getImagePrediction(
//         imageAsBytes,
//         minimumScore: 0.1,
//         IOUThershold: 0.3);
//     print(1333);
//
//     objDetect.forEach((element) {
//       print({
//         "score": element?.score,
//         "className": element?.className,
//         "class": element?.classIndex,
//         "rect": {
//           "left": element?.rect.left,
//           "top": element?.rect.top,
//           "width": element?.rect.width,
//           "height": element?.rect.height,
//           "right": element?.rect.right,
//           "bottom": element?.rect.bottom,
//         },
//       });
//     });
//     setState(() {
//       _image = File(image!.path);
//     });
//   }
//
// }
