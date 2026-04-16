// import 'dart:async';
// import 'dart:io';
// import 'dart:typed_data';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_torch/flutter_torch.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:tflite_flutter/tflite_flutter.dart';
//
// class ObjectColorDetector extends StatefulWidget {
//   @override
//   _ObjectColorDetectorState createState() => _ObjectColorDetectorState();
// }
//
// class _ObjectColorDetectorState extends State<ObjectColorDetector> {
//   File? _image;
//   List<dynamic>? _recognitions;
//   bool _loading = false;
//
//   Future<void> _getImage(ImageSource source) async {
//     final imagePicker = ImagePicker();
//     final pickedFile = await imagePicker.getImage(source: source);
//
//     if (pickedFile != null) {
//       setState(() {
//         _image = File(pickedFile.path);
//         _loading = true;
//       });
//       _detectObjects();
//     }
//   }
//
//   // Future<void> _detectObjects() async {
//   //   // Load the TFLite model
//   //   final interpreter = await Interpreter.fromAsset('assets/models/best.pt');
//   //   final inputShape = interpreter.getInputTensor(0).shape;
//   //
//   //   // Load the image data and resize it to match the input shape of the model
//   //   final imageBytes = await _image!.readAsBytes();
//   //   final resizedBytes = Uint8List(inputShape.reduce((a, b) => a * b));
//   //   final result = await FlutterTflite.runModelOnBinary(
//   //       binary: resizedBytes, numResults: 1, asynch: true);
//   //   print(result);
//   //   setState(() {
//   //     _recognitions = result;
//   //     _loading = false;
//   //   });
//   // }
//   Future<void> _detectObjects() async {
//     // Load the TorchScript model
//     final model = await FlutterTorch.loadModel('assets/models/best.pt');
//
//     // Load the image data and resize it to match the input shape of the model
//     final imageBytes = await _image!.readAsBytes();
//     final resizedBytes = // TODO: Resize the image and convert to a Float32List
//
//     // Run the model on the resized image
//     final output = await model.execute([resizedBytes.buffer.asFloat32List()]);
//     final results = output[0];
//
//     setState(() {
//       _recognitions = results;
//       _loading = false;
//     });
//   }
//
//   Future<Uint8List> _loadTorchModel(String modelPath) async {
//     final byteData = await rootBundle.load(modelPath);
//     return byteData.buffer.asUint8List();
//   }
//
//   Future<Uint8List> _runTorchModel(Uint8List modelData, Uint8List inputData) async {
//     final outputData = await FlutterTorch.runModel(
//       model: modelData,
//       input: inputData,
//     );
//     return outputData;
//   }
//
//   Future<String> _detectColor(Uint8List imageBytes) async {
//     // Load the TorchScript model
//     final modelData = await _loadTorchModel('models/color_detection.pt');
//
//     // Preprocess the image data to match the input format expected by the model
//     final preprocessed = Uint8List.fromList([
//       for (var i = 0; i < imageBytes.length; i += 3)
//         ...imageBytes.skip(i).take(3)
//     ]);
//
//     // Run the TorchScript model
//     final outputData = await _runTorchModel(modelData, preprocessed);
//
//     // Parse the model output to get the color prediction
//     final prediction = outputData.buffer.asFloat32x4List()[0];
//     final colorIndex = prediction.x > prediction.y ? 0 : 1;
//     final colors = ['red', 'green'];
//     return colors[colorIndex];
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//         appBar: AppBar(
//           title: Text('Object Color Detector'),
//         ),
//         body: Center(
//           child: _loading
//               ? CircularProgressIndicator() : Column(
//             children: [
//               if (_image != null)
//                 Image.file(
//                   _image!,
//                   height: 300,
//                   width: double.infinity,
//                   fit: BoxFit.cover,
//                 )
//               else
//                 SizedBox(
//                   height: 300,
//                   child: Center(
//                     child: Text('No image selected'),
//                   ),
//                 ),
//               SizedBox(height: 16),
//               GestureDetector(
//                 onTap: () {
//                   _getImage(ImageSource.gallery);
//                 },
//                 child: Text('Pick Image'),
//               ),
//               SizedBox(height: 16),
//               ElevatedButton(
//                 onPressed: _detectObjects,
//                 child: Text('Detect Objects'),
//               ),
//               // if (_objectData != null)
//               // ..._objectData.map((object) => ListTile(
//               // title: Text(object['label']),
//               // subtitle: Text(object['color'].toString()),
//               // ))
//             ],
//           ),));
//   }
// }