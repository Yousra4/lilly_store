import 'dart:io';
import 'dart:math';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_vision/flutter_vision.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_cropping/image_cropping.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lili_store/models/cart_model.dart';
import 'package:lili_store/models/menu_model.dart';
import 'package:lili_store/providers/user_provider.dart';
import 'package:lili_store/providers/validator_provider.dart';
import 'package:lili_store/screens/menu_item_screen.dart';
import 'package:lili_store/screens/qr_page.dart';
import 'package:lili_store/screens/scanner_screen.dart';
import 'package:lili_store/screens/tfmodel.dart';
import 'package:lili_store/screens/welcome_screen.dart';
import 'package:lili_store/screens/yolo_detect.dart';
import 'package:lili_store/screens/yolo_vision.dart';
import 'package:lili_store/utils/HexColor.dart';
import 'package:lili_store/utils/colors.dart';
import 'package:lili_store/utils/service.dart';
import 'package:lili_store/widgets/camera_widget.dart';
import 'package:lili_store/widgets/decoration_styles.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:provider/provider.dart';
import 'package:tflite/tflite.dart';
import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:image/image.dart' as img;

import 'package:collection/collection.dart';
import 'package:colornames/colornames.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  MenuModel? menuModel;
  bool _loading = true;
  String searchText = '';
  TextEditingController _textEditingController = TextEditingController();
  int category = 0;
  List<int> categoryRelated = [];
  String? color;
  String? size;
  String? shape;
  bool? all = false;
  bool result = false;
  bool dimensionChoice= false;
  bool shapeChoice= false;

  bool scanner= false;
  List<Color> _colors = [];

  List<int> scannedProduct = [];
  List<int> filterProduct = [];
  List<int> searchProduct = [];

  List<int> products = [];
  List<String> shapeList = ["Rectangle","Pear","Inverted Triangle","Hourglass","Apple"];
  List<String> dimensionList = ["Bust","Waist","Hips","High Hips"];

  late File _image;
  List? _output;
  // List? _outputColor;
  final picker = ImagePicker(); //allows us to pick image from gallery or camera
  String? _color;
  Color? _selectedColor;

  List<Color> _scannedColor = [];
  String? _scannedCategory;
  CroppedFile? _croppedFile;

  ServiceController serviceController = ServiceController();

  CartModel? cartModel;
  String? uShape;

  FlutterVision vision = FlutterVision();


  Future loadCartData() async {
    await serviceController.loadCardFromSharedPref();
    cartModel = serviceController.cartModel;
    setState(() {

    });
  }


  Future loadData() async {
    await serviceController.loadData();
    menuModel = serviceController.menuModel;
    // var data = await rootBundle.loadString("assets/product_menu.json");
    // menuModel = MenuModel.fromJson(json.decode(data));
    setState(() {
      _loading = false;
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadModel().then((value) {
      setState(() {});

    });
    loadData();
    loadCartData();
    getShape();
    final validator = Provider.of<ValidatorProvider>(context, listen: false);
    validator.addListener(() {
      if(validator.searchValidator == false){
        result = false;
        scanner = false;
        category = 0;
        color = null;
        shape = null;
        all = false;
        setState(() {

        });

      }
    });
  }

  getShape(){
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    if(userProvider.user!=null){
      if(userProvider.user!.shape!=null){
        if(userProvider.user!.shape=="Rectangle"){
          uShape = "rectangle";
        }else if(userProvider.user!.shape=="Pear"){
          uShape = "pear";

        }else if(userProvider.user!.shape=="Inverted Triangle"){
          uShape = "inverted triangle";
        }else if(userProvider.user!.shape=="Hourglass"){
          uShape = "hour-glass";
        }else if(userProvider.user!.shape=="Apple"){
          uShape = "apple";
        }
      }
      setState(() {

      });
    }
  }


  @override
  void dispose() {
    //dis function disposes and clears our memory
    super.dispose();
    vision.closeYoloModel();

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


  Future<Widget?> classifyImage(File image,CroppedFile? pickedFile) async {

    _scannedCategory = null;
    _scannedColor = [];

    setState(() {
      _loading = false;
    });
    final img.Image? i = img.decodeImage(imageToByteListUint8(File(pickedFile!.path)));
    var res = await image_output(i,imageToByteListUint8(File(pickedFile.path)));
    print(res.length);
    // print(res);  //[{box: [80.1781005859375, 37.40983581542969, 229.7254638671875, 235.29388427734375, 0.7955854535102844], tag: skirt}]
    try{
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
      var detectedObject = img.copyCrop(
          i!,
          res[0]['box'][0].toInt(),
          res[0]['box'][1].toInt(),
          (res[0]['box'][2] - res[0]['box'][0]).toInt(),
          (res[0]['box'][3] - res[0]['box'][1]).toInt(),
        );

        detectedObject = img.copyCrop(
          i,
          res[0]['box'][0].toInt(),
          res[0]['box'][1].toInt(),
          (res[0]['box'][2] - res[0]['box'][0]).toInt(),
          (res[0]['box'][3] - res[0]['box'][1]).toInt(),
        );

        // Convert cropped image to color palette
        final ui.Image uiImage = await loadImageFromMemory(
          Uint8List.fromList(img.encodePng(detectedObject)),
        );

      final PaletteGenerator paletteGenerator = await PaletteGenerator.fromImage(uiImage);

// Get the most dominant color from the color palette
      final Color dominantColor = paletteGenerator.dominantColor?.color ?? Colors.transparent;

// Get the two most dominant colors from the color palette
      final List<Color> sortedColors = paletteGenerator.colors.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      final Color secondaryColor = sortedColors.length > 1 ? sortedColors[sortedColors.length-2] : Colors.transparent;

      print(dominantColor);
      print("secondaryColor");
      print("secondaryColor");
      print(secondaryColor);

      _scannedCategory = res[0]['tag'];
      if(dominantColor!=null){
        _scannedColor = [dominantColor];

      }
      if(secondaryColor!=null){

        _scannedColor.add(secondaryColor);

      }
      getProductScanned();

        // Display detected object and its dominant color
      // return Stack(
      //     children: [
      //       Image.memory(
      //         Uint8List.fromList(img.encodePng(detectedObject)),
      //       ),
      //       ...boxes,
      //       Positioned(
      //         left: 30,
      //         top: 20,
      //         child: Container(
      //           padding: EdgeInsets.all(4),
      //           color: Colors.black.withOpacity(0.7),
      //           child: Text(
      //             res[0]['tag'],
      //             style: TextStyle(
      //               color: Colors.white,
      //               fontWeight: FontWeight.bold,
      //             ),
      //           ),
      //         ),
      //       ),
      //       Positioned(
      //         left: 30,
      //         top: 50,
      //         child: Container(
      //           width: 40,
      //           height: 20,
      //           decoration: BoxDecoration(
      //             border: Border.all(color: Colors.white),
      //             color: dominantColor,
      //           ),
      //         ),
      //       ),
      //     ],
      //   );


    }else{
      _scannedCategory = 'No items';
    }
    }catch(e){
      _scannedCategory = 'No items';
    }

    setState(() {

    });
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



  // classifyImage(File image) async {
  //   var output = await Tflite.runModelOnImage(
  //     path: image.path,
  //     numResults: 10,
  //     threshold: 0.5,
  //     imageMean: 127.5,
  //     imageStd: 127.5,
  //   );
  //
  //   setState(() async {
  //     _output = output!;
  //     _loading = false;
  //
  //     // Obtain the bounding box coordinates of the detected object.
  //     Rect boundingBox = _output![0]['rect'];
  //
  //     // Round the bounding box coordinates to integers.
  //     Rect roundedBoundingBox = boundingBox.round();
  //
  //     // Extract the detected object from the input image.
  //     // Note that the `Image` class can be used to load images from files.
  //     // You can replace this with your own image loading code as needed.
  //     Image image = Image.file(File(image.path));
  //     ui.Image rawImage = await image.image;
  //     ui.Image croppedImage = await rawImage.cropRect(roundedBoundingBox);
  //
  //     // Use the cropped image to extract the dominant color.
  //     Color dominantColor = await getColorFromImage(croppedImage);
  //   });
  // }
  // classifyImage(File image) async {
  //   var output = await Tflite.runModelOnImage(
  //     path: image.path,
  //     numResults: 10,
  //     threshold: 0.5,
  //     imageMean: 127.5,
  //     imageStd: 127.5,
  //   );
  //
  //   // Rect boundingBox = _output![0]['rect'];
  //   //
  //   // // Round the bounding box coordinates to integers.
  //   // Rect roundedBoundingBox = boundingBox.round();
  //
  //
  //   // Extract the bounding box coordinates of the first detected object
  //   print(output![0]);
  //   final rect = Rect.fromLTWH(
  //     output![0]['rect']['x'],
  //     output[0]['rect']['y'],
  //     output[0]['rect']['w'],
  //     output[0]['rect']['h'],
  //   );
  //
  //   // Crop the image to the bounding box
  //   final bytes = await image.readAsBytes();
  //   final codec = await instantiateImageCodec(bytes);
  //   final frame = await codec.getNextFrame();
  //   final inputImage = frame.image;
  //   final croppedImage = inputImage;
  //
  //   // Compute the average color of the cropped image
  //   final imageByteData = await croppedImage.toByteData(format: ImageByteFormat.rawRgba);
  //   final imageBytes = imageByteData!.buffer.asUint8List();
  //   final imagePixels = imageBytes.buffer.asInt32List();
  //   final pixelCount = imagePixels.length;
  //   final r = List<int>.filled(pixelCount, 0);
  //   final g = List<int>.filled(pixelCount, 0);
  //   final b = List<int>.filled(pixelCount, 0);
  //   for (var i = 0; i < pixelCount; i++) {
  //     r[i] = imagePixels[i] & 0xFF;
  //     g[i] = (imagePixels[i] >> 8) & 0xFF;
  //     b[i] = (imagePixels[i] >> 16) & 0xFF;
  //   }
  //   final avgR = r.reduce((a, b) => a + b) ~/ pixelCount;
  //   final avgG = g.reduce((a, b) => a + b) ~/ pixelCount;
  //   final avgB = b.reduce((a, b) => a + b) ~/ pixelCount;
  //
  //   // Convert the average color to a hex string
  //   final color = Color.fromARGB(255, avgR, avgG, avgB);
  //   final hexColor = '#${color.value.toRadixString(16).substring(2)}';
  //
  //   print(hexColor);
  //   setState(() {
  //     _output = output;
  //     _color = hexColor;
  //     _loading = false;
  //     scanner = true;
  //   });
  // }
  //
  // Future<Codec> instantiateImageCodec(
  //     Uint8List list, {
  //       int? targetWidth,
  //       int? targetHeight,
  //       bool allowUpscaling = true,
  //     }) async {
  //   final ImmutableBuffer buffer = await ImmutableBuffer.fromUint8List(list);
  //   return instantiateImageCodecFromBuffer(
  //     buffer,
  //     targetWidth: targetWidth,
  //     targetHeight: targetHeight,
  //     allowUpscaling: allowUpscaling,
  //   );
  // }

  // classifyImage(File image,CroppedFile? pickedFile) async {
  //   scannedProduct = [];
  //
  //   //this function runs the model on the image
  //   // try {
  //     if (image != null) {
  //       var output = await Tflite.runModelOnImage(
  //         path: image.path,
  //         numResults: 10,
  //         //the amout of categories our neural network can predict (here no. of animals)
  //         threshold: 0.5,
  //         imageMean: 127.5,
  //         imageStd: 127.5,
  //         // outputType: TfliteOutputType.tensorList, // output is a list of tensors
  //
  //       );
  //       _analyzeColorsHeight(pickedFile);
  //       setState(() {
  //         _output = output!;
  //         _loading = false;
  //         scanner = true;
  //       });
  //     }
  //   // } catch(e){
  //   //   await Tflite.close();
  //   //   loadModel().then((value) {
  //   //     setState(() {});
  //   //
  //   //
  //   //     classifyImage(image, pickedFile);
  //   //   });
  //   // }
  // }

  // classifyImageColor(File image) async {
  //   //this function runs the model on the image
  //   var output = await Tflite.runModelOnImage(
  //     path: image.path,
  //     numResults: 10, //the amout of categories our neural network can predict (here no. of animals)
  //     threshold: 0.5,
  //     imageMean: 127.5,
  //     imageStd: 127.5,
  //   );
  //   setState(() {
  //     _outputColor = output!;
  //     _loading = false;
  //
  //   });
  //   loadModel().then((value) {
  //     setState(() {});
  //
  //   });
  //
  //   getProduct();
  //
  // }

  getProduct(){
    scannedProduct = [];
    categoryRelated.clear();
    _colors.clear();
    setState(() {

    });
    bool isComplimentory = false;
    Color? colorr;
    if(uShape!=null) {
      if (_output != null) {
        if (_output!.isNotEmpty) {
          if (_output![0]["label"] == "Blouse") {
            categoryRelated.add(1);
            if (_selectedColor != null) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 3 || element.category == 4 ||
                      element.category == 6 || element.category == 7 ||
                      element.category == 8) {
                    isComplimentory = false;
                    for (int i = 0; i < element.colors.length; i++) {
                      print(element.colors[i]);
                      colorr = getColorValComp(element.colors[i]);
                      print('$_selectedColor!,$colorr!');
                      print((areComplementary(_selectedColor!, colorr!)));
                      if (areComplementary(_selectedColor!, colorr!)) {
                        isComplimentory = true;
                      }
                    }

                    if (isComplimentory) {
                      scannedProduct.add(element.id);
                      print(element.id);
                    }
                  }
                }
              });

              double whitePercentage = checkColor(
                  _selectedColor!, Colors.white);
              double blackPercentage = checkColor(
                  _selectedColor!, Colors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 3 || element.category == 4 ||
                      element.category == 6 || element.category == 7 ||
                      element.category == 8) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }}
                });
              }
              else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 3 || element.category == 4 ||
                      element.category == 6 || element.category == 7 ||
                      element.category == 8) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }}
                });
              }
              else {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 3 || element.category == 4 ||
                      element.category == 6 || element.category == 7 ||
                      element.category == 8) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") ||
                          element.colors.contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }
                  }
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 4 || element.category == 6 ||
                    element.category == 7 || element.category == 8) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
                }
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 4 || element.category == 6 ||
                    element.category == 7 || element.category == 8) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }

            if (scannedProduct.isNotEmpty) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 4 || element.category == 6 ||
                    element.category == 7 || element.category == 8) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }
          }
          else if (_output![0]["label"] == "Dress") {
            categoryRelated.add(2);
            if (_selectedColor != null) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 3) {
                  isComplimentory = false;
                  for (int i = 0; i < element.colors.length; i++) {
                    print(element.colors[i]);
                    colorr = getColorValComp(element.colors[i]);
                    print('$_selectedColor!,$colorr!');
                    print((areComplementary(_selectedColor!, colorr!)));
                    if (areComplementary(_selectedColor!, colorr!)) {
                      isComplimentory = true;
                    }
                  }
                  print(112);

                  if (isComplimentory) {
                    scannedProduct.add(element.id);
                    print(element.id);
                  }
                }}
              });

              double whitePercentage = checkColor(
                  _selectedColor!, CustomColors.white);
              double blackPercentage = checkColor(
                  _selectedColor!, CustomColors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }}
                });
              }
              else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }}
                });
              } else {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") ||
                          element.colors.contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }}
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }

            if (scannedProduct.isEmpty) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }
          }
          else if (_output![0]["label"] == "Jacket") {
            categoryRelated.add(3);
            if (_selectedColor != null) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 4 || element.category == 6 ||
                    element.category == 7 || element.category == 8) {
                  isComplimentory = false;
                  for (int i = 0; i < element.colors.length; i++) {
                    print(element.colors[i]);
                    colorr = getColorValComp(element.colors[i]);
                    print('$_selectedColor!,$colorr!');
                    print((areComplementary(_selectedColor!, colorr!)));
                    if (areComplementary(_selectedColor!, colorr!)) {
                      isComplimentory = true;
                    }
                  }
                  print(112);

                  if (isComplimentory) {
                    scannedProduct.add(element.id);
                    print(element.id);
                  }
                }}
              });

              double whitePercentage = checkColor(
                  _selectedColor!, CustomColors.white);
              double blackPercentage = checkColor(
                  _selectedColor!, CustomColors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 4 || element.category == 6 ||
                      element.category == 7 || element.category == 8) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                  }
                });
              }
              else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 4 || element.category == 6 ||
                      element.category == 7 || element.category == 8) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }}
                });
              }
              else {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 4 || element.category == 6 ||
                      element.category == 7 || element.category == 8) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") ||
                          element.colors.contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }}
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 4 || element.category == 6 ||
                    element.category == 7 || element.category == 8) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 4 || element.category == 7 ||
                    element.category == 8) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }

            if (scannedProduct.isEmpty) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 4 || element.category == 6 ||
                      element.category == 7 || element.category == 8) {
                    if (element.colors.contains("Ivory")) {
                      scannedProduct.add(element.id);
                    } else if (element.colors.contains("White")) {
                      scannedProduct.add(element.id);
                    } else if (element.colors.contains("Black")) {
                      scannedProduct.add(element.id);
                    } else if (element.colors.contains("Grey")) {
                      scannedProduct.add(element.id);
                    }
                  }
                }
              });
            }
          }
          else if (_output![0]["label"] == "Jumpsuit") {
            categoryRelated.add(5);
            if (_selectedColor != null) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 3) {
                  isComplimentory = false;
                  for (int i = 0; i < element.colors.length; i++) {
                    print(element.colors[i]);
                    colorr = getColorValComp(element.colors[i]);
                    print('$_selectedColor!,$colorr!');
                    print((areComplementary(_selectedColor!, colorr!)));
                    if (areComplementary(_selectedColor!, colorr!)) {
                      isComplimentory = true;
                    }
                  }
                  print(112);

                  if (isComplimentory) {
                    scannedProduct.add(element.id);
                    print(element.id);
                  }
                }}
              });


              double whitePercentage = checkColor(
                  _selectedColor!, CustomColors.white);
              double blackPercentage = checkColor(
                  _selectedColor!, CustomColors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }}
                });
              } else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }}
                });
              } else {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") ||
                          element.colors.contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }}
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                  else if (element.colors.contains("Grey")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Jeans")) {
                    scannedProduct.add(element.id);
                  } else if (_color!.length % 2 == element.colors.length % 2) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }

            if (scannedProduct.isEmpty) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }
          }
          else if (_output![0]["label"] == "Short") {
            categoryRelated.add(6);
            if (_selectedColor != null) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 1 || element.category == 3) {
                    isComplimentory = false;
                    for (int i = 0; i < element.colors.length; i++) {
                      print(element.colors[i]);

                      colorr = getColorValComp(element.colors[i]);
                      print((areComplementary(_selectedColor!, colorr!)));
                      if (areComplementary(_selectedColor!, colorr!)) {
                        isComplimentory = true;
                      }
                    }

                    if (isComplimentory) {
                      scannedProduct.add(element.id);
                      print(element.id);
                    }
                  }
                }
              });


              double whitePercentage = checkColor(
                  _selectedColor!, CustomColors.white);
              double blackPercentage = checkColor(
                  _selectedColor!, CustomColors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                  }
                });
              } else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }}
                });
              } else {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") ||
                          element.colors.contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }}
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Grey")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }

            if (scannedProduct.isEmpty) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }
          }
          else if (_output![0]["label"] == "Skirt") {
            categoryRelated.add(7);
            if (_selectedColor != null) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 1 || element.category == 3) {
                  isComplimentory = false;
                  for (int i = 0; i < element.colors.length; i++) {
                    print(element.colors[i]);
                    colorr = getColorValComp(element.colors[i]);
                    print('$_selectedColor!,$colorr!');
                    print((areComplementary(_selectedColor!, colorr!)));
                    if (areComplementary(_selectedColor!, colorr!)) {
                      isComplimentory = true;
                    }
                  }

                  if (isComplimentory) {
                    scannedProduct.add(element.id);
                    print(element.id);
                  }
                }}
              });


              double whitePercentage = checkColor(
                  _selectedColor!, CustomColors.white);
              double blackPercentage = checkColor(
                  _selectedColor!, CustomColors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }}
                });
              } else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }}
                });
              } else {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") ||
                          element.colors.contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }}
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }
            if (scannedProduct.isEmpty) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }
          }
          else if (_output![0]["label"] == "Pants") {
            categoryRelated.add(4);
            categoryRelated.add(8);
            if (_selectedColor != null) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 1 || element.category == 3) {
                  isComplimentory = false;
                  for (int i = 0; i < element.colors.length; i++) {
                    print(element.colors[i]);
                    colorr = getColorValComp(element.colors[i]);
                    print('$_selectedColor!,$colorr!');
                    print((areComplementary(_selectedColor!, colorr!)));
                    if (areComplementary(_selectedColor!, colorr!)) {
                      isComplimentory = true;
                    }
                  }

                  if (isComplimentory) {
                    scannedProduct.add(element.id);
                    print(element.id);
                  }
                }}
              });


              double whitePercentage = checkColor(
                  _selectedColor!, CustomColors.white);
              double blackPercentage = checkColor(
                  _selectedColor!, CustomColors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }}
                });
              } else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }}
                });
              } else {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") || element.colors
                          .contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }}
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }

            if (scannedProduct.isEmpty) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }
          }
        }
      }
    }else{
      if (_output != null) {
        if (_output!.isNotEmpty) {
          if (_output![0]["label"] == "Blouse") {
            categoryRelated.add(1);
            if (_selectedColor != null) {
              menuModel!.products.forEach((element) {
                if (element.category == 3 || element.category == 4 ||
                    element.category == 6 || element.category == 7 ||
                    element.category == 8) {
                  isComplimentory = false;
                  for (int i = 0; i < element.colors.length; i++) {
                    print(element.colors[i]);
                    colorr = getColorValComp(element.colors[i]);
                    print('$_selectedColor!,$colorr!');
                    print((areComplementary(_selectedColor!, colorr!)));
                    if (areComplementary(_selectedColor!, colorr!)) {
                      isComplimentory = true;
                    }
                  }

                  if (isComplimentory) {
                    scannedProduct.add(element.id);
                    print(element.id);
                  }
                }
              });

              double whitePercentage = checkColor(
                  _selectedColor!, Colors.white);
              double blackPercentage = checkColor(
                  _selectedColor!, Colors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 3 || element.category == 4 ||
                      element.category == 6 || element.category == 7 ||
                      element.category == 8) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              }
              else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 3 || element.category == 4 ||
                      element.category == 6 || element.category == 7 ||
                      element.category == 8) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              }
              else {
                menuModel!.products.forEach((element) {
                  if (element.category == 3 || element.category == 4 ||
                      element.category == 6 || element.category == 7 ||
                      element.category == 8) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") ||
                          element.colors.contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if (element.category == 4 || element.category == 6 ||
                    element.category == 7 || element.category == 8) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if (element.category == 4 || element.category == 6 ||
                    element.category == 7 || element.category == 8) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }

            if (scannedProduct.isNotEmpty) {
              menuModel!.products.forEach((element) {
                if (element.category == 4 || element.category == 6 ||
                    element.category == 7 || element.category == 8) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
          }
          else if (_output![0]["label"] == "Dress") {
            categoryRelated.add(2);
            if (_selectedColor != null) {
              menuModel!.products.forEach((element) {
                if (element.category == 3) {
                  isComplimentory = false;
                  for (int i = 0; i < element.colors.length; i++) {
                    print(element.colors[i]);
                    colorr = getColorValComp(element.colors[i]);
                    print('$_selectedColor!,$colorr!');
                    print((areComplementary(_selectedColor!, colorr!)));
                    if (areComplementary(_selectedColor!, colorr!)) {
                      isComplimentory = true;
                    }
                  }
                  print(112);

                  if (isComplimentory) {
                    scannedProduct.add(element.id);
                    print(element.id);
                  }
                }
              });

              double whitePercentage = checkColor(
                  _selectedColor!, CustomColors.white);
              double blackPercentage = checkColor(
                  _selectedColor!, CustomColors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              }
              else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              } else {
                menuModel!.products.forEach((element) {
                  if (element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") ||
                          element.colors.contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if (element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if (element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }

            if (scannedProduct.isEmpty) {
              menuModel!.products.forEach((element) {
                if (element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
          }
          else if (_output![0]["label"] == "Jacket") {
            categoryRelated.add(3);
            if (_selectedColor != null) {
              menuModel!.products.forEach((element) {
                if (element.category == 4 || element.category == 6 ||
                    element.category == 7 || element.category == 8) {
                  isComplimentory = false;
                  for (int i = 0; i < element.colors.length; i++) {
                    print(element.colors[i]);
                    colorr = getColorValComp(element.colors[i]);
                    print('$_selectedColor!,$colorr!');
                    print((areComplementary(_selectedColor!, colorr!)));
                    if (areComplementary(_selectedColor!, colorr!)) {
                      isComplimentory = true;
                    }
                  }
                  print(112);

                  if (isComplimentory) {
                    scannedProduct.add(element.id);
                    print(element.id);
                  }
                }
              });

              double whitePercentage = checkColor(
                  _selectedColor!, CustomColors.white);
              double blackPercentage = checkColor(
                  _selectedColor!, CustomColors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 4 || element.category == 6 ||
                      element.category == 7 || element.category == 8) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              }
              else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 4 || element.category == 6 ||
                      element.category == 7 || element.category == 8) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              }
              else {
                menuModel!.products.forEach((element) {
                  if (element.category == 4 || element.category == 6 ||
                      element.category == 7 || element.category == 8) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") ||
                          element.colors.contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if (element.category == 4 || element.category == 6 ||
                    element.category == 7 || element.category == 8) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if (element.category == 4 || element.category == 7 ||
                    element.category == 8) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }

            if (scannedProduct.isEmpty) {
              menuModel!.products.forEach((element) {
                if (element.category == 4 || element.category == 6 ||
                    element.category == 7 || element.category == 8) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Grey")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
          }
          else if (_output![0]["label"] == "Jumpsuit") {
            categoryRelated.add(5);
            if (_selectedColor != null) {
              menuModel!.products.forEach((element) {
                if (element.category == 3) {
                  isComplimentory = false;
                  for (int i = 0; i < element.colors.length; i++) {
                    print(element.colors[i]);
                    colorr = getColorValComp(element.colors[i]);
                    print('$_selectedColor!,$colorr!');
                    print((areComplementary(_selectedColor!, colorr!)));
                    if (areComplementary(_selectedColor!, colorr!)) {
                      isComplimentory = true;
                    }
                  }
                  print(112);

                  if (isComplimentory) {
                    scannedProduct.add(element.id);
                    print(element.id);
                  }
                }
              });


              double whitePercentage = checkColor(
                  _selectedColor!, CustomColors.white);
              double blackPercentage = checkColor(
                  _selectedColor!, CustomColors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              } else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              } else {
                menuModel!.products.forEach((element) {
                  if (element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") ||
                          element.colors.contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if (element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if (element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                  else if (element.colors.contains("Grey")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Jeans")) {
                    scannedProduct.add(element.id);
                  } else if (_color!.length % 2 == element.colors.length % 2) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }

            if (scannedProduct.isEmpty) {
              menuModel!.products.forEach((element) {
                if (element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
          }
          else if (_output![0]["label"] == "Short") {
            categoryRelated.add(6);
            if (_selectedColor != null) {
              menuModel!.products.forEach((element) {
                if (element.category == 1 || element.category == 3) {
                  isComplimentory = false;
                  for (int i = 0; i < element.colors.length; i++) {
                    print(element.colors[i]);

                    colorr = getColorValComp(element.colors[i]);
                    print((areComplementary(_selectedColor!, colorr!)));
                    if (areComplementary(_selectedColor!, colorr!)) {
                      isComplimentory = true;
                    }
                  }

                  if (isComplimentory) {
                    scannedProduct.add(element.id);
                    print(element.id);
                  }
                }
              });


              double whitePercentage = checkColor(
                  _selectedColor!, CustomColors.white);
              double blackPercentage = checkColor(
                  _selectedColor!, CustomColors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              } else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              } else {
                menuModel!.products.forEach((element) {
                  if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") ||
                          element.colors.contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Grey")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }

            if (scannedProduct.isEmpty) {
              menuModel!.products.forEach((element) {
                if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
          }
          else if (_output![0]["label"] == "Skirt") {
            categoryRelated.add(7);
            if (_selectedColor != null) {
              menuModel!.products.forEach((element) {
                if (element.category == 1 || element.category == 3) {
                  isComplimentory = false;
                  for (int i = 0; i < element.colors.length; i++) {
                    print(element.colors[i]);
                    colorr = getColorValComp(element.colors[i]);
                    print('$_selectedColor!,$colorr!');
                    print((areComplementary(_selectedColor!, colorr!)));
                    if (areComplementary(_selectedColor!, colorr!)) {
                      isComplimentory = true;
                    }
                  }

                  if (isComplimentory) {
                    scannedProduct.add(element.id);
                    print(element.id);
                  }
                }
              });


              double whitePercentage = checkColor(
                  _selectedColor!, CustomColors.white);
              double blackPercentage = checkColor(
                  _selectedColor!, CustomColors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              } else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              } else {
                menuModel!.products.forEach((element) {
                  if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") ||
                          element.colors.contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
            if (scannedProduct.isEmpty) {
              menuModel!.products.forEach((element) {
                if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
          }
          else if (_output![0]["label"] == "Pants") {
            categoryRelated.add(4);
            categoryRelated.add(8);
            if (_selectedColor != null) {
              menuModel!.products.forEach((element) {
                if (element.category == 1 || element.category == 3) {
                  isComplimentory = false;
                  for (int i = 0; i < element.colors.length; i++) {
                    print(element.colors[i]);
                    colorr = getColorValComp(element.colors[i]);
                    print('$_selectedColor!,$colorr!');
                    print((areComplementary(_selectedColor!, colorr!)));
                    if (areComplementary(_selectedColor!, colorr!)) {
                      isComplimentory = true;
                    }
                  }

                  if (isComplimentory) {
                    scannedProduct.add(element.id);
                    print(element.id);
                  }
                }
              });


              double whitePercentage = checkColor(
                  _selectedColor!, CustomColors.white);
              double blackPercentage = checkColor(
                  _selectedColor!, CustomColors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              } else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              } else {
                menuModel!.products.forEach((element) {
                  if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") || element.colors
                          .contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }

            if (scannedProduct.isEmpty) {
              menuModel!.products.forEach((element) {
                if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
          }
        }
      }

    }

    final validator = Provider.of<ValidatorProvider>(context, listen: false);
    validator.searchValidator = true;

    setState(() {

    });

  }
  getProductScanned(){
    scannedProduct = [];
    categoryRelated.clear();
    _colors.clear();
    setState(() {

    });
    bool isComplimentory = false;
    Color? colorr;
    if(uShape!=null) {
      if (_scannedCategory != null) {
          if (_scannedCategory == "Blouse") {
            categoryRelated.add(1);
            if (_scannedColor.isNotEmpty) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 3 || element.category == 4 ||
                      element.category == 6 || element.category == 7 ||
                      element.category == 8) {
                    isComplimentory = false;
                    for (int i = 0; i < element.colors.length; i++) {
                      print(element.colors[i]);
                      colorr = getColorValComp(element.colors[i]);
                      print('$_scannedColor!,$colorr!');
                      print((areComplementary(_scannedColor[0], colorr!)));
                      if (areComplementary(_scannedColor[0], colorr!)) {
                        isComplimentory = true;
                      }
                    }

                    if (isComplimentory) {
                      scannedProduct.add(element.id);
                      print(element.id);
                    }
                  }
                }
              });

              double whitePercentage = checkColor(
                  _scannedColor[0], Colors.white);
              double blackPercentage = checkColor(
                  _scannedColor[0], Colors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 3 || element.category == 4 ||
                      element.category == 6 || element.category == 7 ||
                      element.category == 8) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }}
                });
              }
              else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 3 || element.category == 4 ||
                      element.category == 6 || element.category == 7 ||
                      element.category == 8) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }}
                });
              }
              else {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 3 || element.category == 4 ||
                      element.category == 6 || element.category == 7 ||
                      element.category == 8) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") ||
                          element.colors.contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }
                  }
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 4 || element.category == 6 ||
                    element.category == 7 || element.category == 8) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
                }
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 4 || element.category == 6 ||
                    element.category == 7 || element.category == 8) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }

            if (scannedProduct.isNotEmpty) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 4 || element.category == 6 ||
                    element.category == 7 || element.category == 8) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }
          }
          else if (_scannedCategory == "Dress") {
            categoryRelated.add(2);
            if (_scannedColor.isNotEmpty) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 3) {
                  isComplimentory = false;
                  for (int i = 0; i < element.colors.length; i++) {
                    print(element.colors[i]);
                    colorr = getColorValComp(element.colors[i]);
                    print('$_scannedColor[0],$colorr!');
                    print((areComplementary(_scannedColor[0], colorr!)));
                    if (areComplementary(_scannedColor[0], colorr!)) {
                      isComplimentory = true;
                    }
                  }
                  print(112);

                  if (isComplimentory) {
                    scannedProduct.add(element.id);
                    print(element.id);
                  }
                }}
              });

              double whitePercentage = checkColor(
                  _scannedColor[0], CustomColors.white);
              double blackPercentage = checkColor(
                  _scannedColor[0], CustomColors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }}
                });
              }
              else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }}
                });
              } else {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") ||
                          element.colors.contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }}
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }

            if (scannedProduct.isEmpty) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }
          }
          else if (_scannedCategory == "Jacket") {
            categoryRelated.add(3);
            if (_scannedColor.isNotEmpty) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 4 || element.category == 6 ||
                    element.category == 7 || element.category == 8) {
                  isComplimentory = false;
                  for (int i = 0; i < element.colors.length; i++) {
                    print(element.colors[i]);
                    colorr = getColorValComp(element.colors[i]);
                    print('$_scannedColor[0],$colorr!');
                    print((areComplementary(_scannedColor[0], colorr!)));
                    if (areComplementary(_scannedColor[0], colorr!)) {
                      isComplimentory = true;
                    }
                  }
                  print(112);

                  if (isComplimentory) {
                    scannedProduct.add(element.id);
                    print(element.id);
                  }
                }}
              });

              double whitePercentage = checkColor(
                  _scannedColor[0], CustomColors.white);
              double blackPercentage = checkColor(
                  _scannedColor[0], CustomColors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 4 || element.category == 6 ||
                      element.category == 7 || element.category == 8) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                  }
                });
              }
              else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 4 || element.category == 6 ||
                      element.category == 7 || element.category == 8) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }}
                });
              }
              else {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 4 || element.category == 6 ||
                      element.category == 7 || element.category == 8) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") ||
                          element.colors.contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }}
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 4 || element.category == 6 ||
                    element.category == 7 || element.category == 8) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 4 || element.category == 7 ||
                    element.category == 8) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }

            if (scannedProduct.isEmpty) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 4 || element.category == 6 ||
                      element.category == 7 || element.category == 8) {
                    if (element.colors.contains("Ivory")) {
                      scannedProduct.add(element.id);
                    } else if (element.colors.contains("White")) {
                      scannedProduct.add(element.id);
                    } else if (element.colors.contains("Black")) {
                      scannedProduct.add(element.id);
                    } else if (element.colors.contains("Grey")) {
                      scannedProduct.add(element.id);
                    }
                  }
                }
              });
            }
          }
          else if (_scannedCategory == "Jumpsuit") {
            categoryRelated.add(5);
            if (_scannedColor.isNotEmpty) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 3) {
                  isComplimentory = false;
                  for (int i = 0; i < element.colors.length; i++) {
                    print(element.colors[i]);
                    colorr = getColorValComp(element.colors[i]);
                    print('$_scannedColor[0],$colorr!');
                    print((areComplementary(_scannedColor[0], colorr!)));
                    if (areComplementary(_scannedColor[0], colorr!)) {
                      isComplimentory = true;
                    }
                  }
                  print(112);

                  if (isComplimentory) {
                    scannedProduct.add(element.id);
                    print(element.id);
                  }
                }}
              });


              double whitePercentage = checkColor(
                  _scannedColor[0], CustomColors.white);
              double blackPercentage = checkColor(
                  _scannedColor[0], CustomColors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }}
                });
              } else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }}
                });
              } else {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") ||
                          element.colors.contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }}
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                  else if (element.colors.contains("Grey")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Jeans")) {
                    scannedProduct.add(element.id);
                  } else if (_color!.length % 2 == element.colors.length % 2) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }

            if (scannedProduct.isEmpty) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }
          }
          else if (_scannedCategory == "Short") {
            categoryRelated.add(6);
            if (_scannedColor.isNotEmpty) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 1 || element.category == 3) {
                    isComplimentory = false;
                    for (int i = 0; i < element.colors.length; i++) {
                      print(element.colors[i]);

                      colorr = getColorValComp(element.colors[i]);
                      print((areComplementary(_scannedColor[0], colorr!)));
                      if (areComplementary(_scannedColor[0], colorr!)) {
                        isComplimentory = true;
                      }
                    }

                    if (isComplimentory) {
                      scannedProduct.add(element.id);
                      print(element.id);
                    }
                  }
                }
              });


              double whitePercentage = checkColor(
                  _scannedColor[0], CustomColors.white);
              double blackPercentage = checkColor(
                  _scannedColor[0], CustomColors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                  }
                });
              } else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }}
                });
              } else {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") ||
                          element.colors.contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }}
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Grey")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }

            if (scannedProduct.isEmpty) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }
          }
          else if (_scannedCategory == "Skirt") {
            categoryRelated.add(7);
            if (_scannedColor.isNotEmpty) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 1 || element.category == 3) {
                  isComplimentory = false;
                  for (int i = 0; i < element.colors.length; i++) {
                    print(element.colors[i]);
                    colorr = getColorValComp(element.colors[i]);
                    print('$_scannedColor[0],$colorr!');
                    print((areComplementary(_scannedColor[0], colorr!)));
                    if (areComplementary(_scannedColor[0], colorr!)) {
                      isComplimentory = true;
                    }
                  }

                  if (isComplimentory) {
                    scannedProduct.add(element.id);
                    print(element.id);
                  }
                }}
              });


              double whitePercentage = checkColor(
                  _scannedColor[0], CustomColors.white);
              double blackPercentage = checkColor(
                  _scannedColor[0], CustomColors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }}
                });
              } else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }}
                });
              } else {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") ||
                          element.colors.contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }}
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }
            if (scannedProduct.isEmpty) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }
          }
          else if (_scannedCategory == "Pants") {
            categoryRelated.add(4);
            categoryRelated.add(8);
            if (_scannedColor.isNotEmpty) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 1 || element.category == 3) {
                  isComplimentory = false;
                  for (int i = 0; i < element.colors.length; i++) {
                    print(element.colors[i]);
                    colorr = getColorValComp(element.colors[i]);
                    print('$_scannedColor[0],$colorr!');
                    print((areComplementary(_scannedColor[0], colorr!)));
                    if (areComplementary(_scannedColor[0], colorr!)) {
                      isComplimentory = true;
                    }
                  }

                  if (isComplimentory) {
                    scannedProduct.add(element.id);
                    print(element.id);
                  }
                }}
              });


              double whitePercentage = checkColor(
                  _scannedColor[0], CustomColors.white);
              double blackPercentage = checkColor(
                  _scannedColor[0], CustomColors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }}
                });
              } else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }}
                });
              } else {
                menuModel!.products.forEach((element) {
                  if(element.shapes.contains(uShape)) {
                    if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") || element.colors
                          .contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }}
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }

            if (scannedProduct.isEmpty) {
              menuModel!.products.forEach((element) {
                if(element.shapes.contains(uShape)) {
                  if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }}
              });
            }
          }

      }
    }else{
      if (_output != null) {
        if (_output!.isNotEmpty) {
          if (_scannedCategory == "Blouse") {
            categoryRelated.add(1);
            if (_scannedColor.isNotEmpty) {
              menuModel!.products.forEach((element) {
                if (element.category == 3 || element.category == 4 ||
                    element.category == 6 || element.category == 7 ||
                    element.category == 8) {
                  isComplimentory = false;
                  for (int i = 0; i < element.colors.length; i++) {
                    print(element.colors[i]);
                    colorr = getColorValComp(element.colors[i]);
                    print('$_scannedColor[0],$colorr!');
                    print((areComplementary(_scannedColor[0], colorr!)));
                    if (areComplementary(_scannedColor[0], colorr!)) {
                      isComplimentory = true;
                    }
                  }

                  if (isComplimentory) {
                    scannedProduct.add(element.id);
                    print(element.id);
                  }
                }
              });

              double whitePercentage = checkColor(
                  _scannedColor[0], Colors.white);
              double blackPercentage = checkColor(
                  _scannedColor[0], Colors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 3 || element.category == 4 ||
                      element.category == 6 || element.category == 7 ||
                      element.category == 8) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              }
              else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 3 || element.category == 4 ||
                      element.category == 6 || element.category == 7 ||
                      element.category == 8) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              }
              else {
                menuModel!.products.forEach((element) {
                  if (element.category == 3 || element.category == 4 ||
                      element.category == 6 || element.category == 7 ||
                      element.category == 8) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") ||
                          element.colors.contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if (element.category == 4 || element.category == 6 ||
                    element.category == 7 || element.category == 8) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if (element.category == 4 || element.category == 6 ||
                    element.category == 7 || element.category == 8) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }

            if (scannedProduct.isNotEmpty) {
              menuModel!.products.forEach((element) {
                if (element.category == 4 || element.category == 6 ||
                    element.category == 7 || element.category == 8) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
          }
          else if (_scannedCategory == "Dress") {
            categoryRelated.add(2);
            if (_scannedColor.isNotEmpty) {
              menuModel!.products.forEach((element) {
                if (element.category == 3) {
                  isComplimentory = false;
                  for (int i = 0; i < element.colors.length; i++) {
                    print(element.colors[i]);
                    colorr = getColorValComp(element.colors[i]);
                    print('$_scannedColor[0],$colorr!');
                    print((areComplementary(_scannedColor[0], colorr!)));
                    if (areComplementary(_scannedColor[0], colorr!)) {
                      isComplimentory = true;
                    }
                  }
                  print(112);

                  if (isComplimentory) {
                    scannedProduct.add(element.id);
                    print(element.id);
                  }
                }
              });

              double whitePercentage = checkColor(
                  _scannedColor[0], CustomColors.white);
              double blackPercentage = checkColor(
                  _scannedColor[0], CustomColors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              }
              else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              } else {
                menuModel!.products.forEach((element) {
                  if (element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") ||
                          element.colors.contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if (element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if (element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }

            if (scannedProduct.isEmpty) {
              menuModel!.products.forEach((element) {
                if (element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
          }
          else if (_scannedCategory == "Jacket") {
            categoryRelated.add(3);
            if (_scannedColor.isNotEmpty) {
              menuModel!.products.forEach((element) {
                if (element.category == 4 || element.category == 6 ||
                    element.category == 7 || element.category == 8) {
                  isComplimentory = false;
                  for (int i = 0; i < element.colors.length; i++) {
                    print(element.colors[i]);
                    colorr = getColorValComp(element.colors[i]);
                    print('$_scannedColor[0],$colorr!');
                    print((areComplementary(_scannedColor[0], colorr!)));
                    if (areComplementary(_scannedColor[0], colorr!)) {
                      isComplimentory = true;
                    }
                  }
                  print(112);

                  if (isComplimentory) {
                    scannedProduct.add(element.id);
                    print(element.id);
                  }
                }
              });

              double whitePercentage = checkColor(
                  _scannedColor[0], CustomColors.white);
              double blackPercentage = checkColor(
                  _scannedColor[0], CustomColors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 4 || element.category == 6 ||
                      element.category == 7 || element.category == 8) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              }
              else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 4 || element.category == 6 ||
                      element.category == 7 || element.category == 8) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              }
              else {
                menuModel!.products.forEach((element) {
                  if (element.category == 4 || element.category == 6 ||
                      element.category == 7 || element.category == 8) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") ||
                          element.colors.contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if (element.category == 4 || element.category == 6 ||
                    element.category == 7 || element.category == 8) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if (element.category == 4 || element.category == 7 ||
                    element.category == 8) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }

            if (scannedProduct.isEmpty) {
              menuModel!.products.forEach((element) {
                if (element.category == 4 || element.category == 6 ||
                    element.category == 7 || element.category == 8) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Grey")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
          }
          else if (_scannedCategory == "Jumpsuit") {
            categoryRelated.add(5);
            if (_scannedColor.isNotEmpty) {
              menuModel!.products.forEach((element) {
                if (element.category == 3) {
                  isComplimentory = false;
                  for (int i = 0; i < element.colors.length; i++) {
                    print(element.colors[i]);
                    colorr = getColorValComp(element.colors[i]);
                    print('$_scannedColor[0],$colorr!');
                    print((areComplementary(_scannedColor[0], colorr!)));
                    if (areComplementary(_scannedColor[0], colorr!)) {
                      isComplimentory = true;
                    }
                  }
                  print(112);

                  if (isComplimentory) {
                    scannedProduct.add(element.id);
                    print(element.id);
                  }
                }
              });


              double whitePercentage = checkColor(
                  _scannedColor[0], CustomColors.white);
              double blackPercentage = checkColor(
                  _scannedColor[0], CustomColors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              } else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              } else {
                menuModel!.products.forEach((element) {
                  if (element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") ||
                          element.colors.contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if (element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if (element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                  else if (element.colors.contains("Grey")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Jeans")) {
                    scannedProduct.add(element.id);
                  } else if (_color!.length % 2 == element.colors.length % 2) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }

            if (scannedProduct.isEmpty) {
              menuModel!.products.forEach((element) {
                if (element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
          }
          else if (_scannedCategory == "Short") {
            categoryRelated.add(6);
            if (_scannedColor.isNotEmpty) {
              menuModel!.products.forEach((element) {
                if (element.category == 1 || element.category == 3) {
                  isComplimentory = false;
                  for (int i = 0; i < element.colors.length; i++) {
                    print(element.colors[i]);

                    colorr = getColorValComp(element.colors[i]);
                    print((areComplementary(_scannedColor[0], colorr!)));
                    if (areComplementary(_scannedColor[0], colorr!)) {
                      isComplimentory = true;
                    }
                  }

                  if (isComplimentory) {
                    scannedProduct.add(element.id);
                    print(element.id);
                  }
                }
              });


              double whitePercentage = checkColor(
                  _scannedColor[0], CustomColors.white);
              double blackPercentage = checkColor(
                  _scannedColor[0], CustomColors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              } else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              } else {
                menuModel!.products.forEach((element) {
                  if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") ||
                          element.colors.contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Grey")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }

            if (scannedProduct.isEmpty) {
              menuModel!.products.forEach((element) {
                if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
          }
          else if (_scannedCategory == "Skirt") {
            categoryRelated.add(7);
            if (_scannedColor.isNotEmpty) {
              menuModel!.products.forEach((element) {
                if (element.category == 1 || element.category == 3) {
                  isComplimentory = false;
                  for (int i = 0; i < element.colors.length; i++) {
                    print(element.colors[i]);
                    colorr = getColorValComp(element.colors[i]);
                    print('$_scannedColor[0],$colorr!');
                    print((areComplementary(_scannedColor[0], colorr!)));
                    if (areComplementary(_scannedColor[0], colorr!)) {
                      isComplimentory = true;
                    }
                  }

                  if (isComplimentory) {
                    scannedProduct.add(element.id);
                    print(element.id);
                  }
                }
              });


              double whitePercentage = checkColor(
                  _scannedColor[0], CustomColors.white);
              double blackPercentage = checkColor(
                  _scannedColor[0], CustomColors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              } else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              } else {
                menuModel!.products.forEach((element) {
                  if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") ||
                          element.colors.contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
            if (scannedProduct.isEmpty) {
              menuModel!.products.forEach((element) {
                if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
          }
          else if (_scannedCategory == "Pants") {
            categoryRelated.add(4);
            categoryRelated.add(8);
            if (_scannedColor.isNotEmpty) {
              // for(int col=0;col<_scannedColor.length;col++)
              menuModel!.products.forEach((element) {
                if (element.category == 1 || element.category == 3) {
                  isComplimentory = false;
                  for (int i = 0; i < element.colors.length; i++) {
                    print(element.colors[i]);
                    colorr = getColorValComp(element.colors[i]);
                    print('$_scannedColor[0],$colorr!');
                    print((areComplementary(_scannedColor[0], colorr!)));
                    if (areComplementary(_scannedColor[0], colorr!)) {
                      isComplimentory = true;
                    }
                  }

                  if (isComplimentory) {
                    scannedProduct.add(element.id);
                    print(element.id);
                  }
                }
              });


              double whitePercentage = checkColor(
                  _scannedColor[0], CustomColors.white);
              double blackPercentage = checkColor(
                  _scannedColor[0], CustomColors.black);

              if (whitePercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              } else if (blackPercentage < 100) {
                menuModel!.products.forEach((element) {
                  if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      scannedProduct.add(element.id);
                    }
                  }
                });
              } else {
                menuModel!.products.forEach((element) {
                  if (element.category == 1 || element.category == 3) {
                    if (!scannedProduct.contains(element.id)) {
                      if (element.colors.contains("White") || element.colors
                          .contains("Black") ||
                          element.colors.contains("Grey")) {
                        scannedProduct.add(element.id);
                      }
                    }
                  }
                });
              }
            } else if (_color == null) {
              menuModel!.products.forEach((element) {
                if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
            else {
              menuModel!.products.forEach((element) {
                if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }

            if (scannedProduct.isEmpty) {
              menuModel!.products.forEach((element) {
                if (element.category == 1 || element.category == 3) {
                  if (element.colors.contains("Ivory")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("White")) {
                    scannedProduct.add(element.id);
                  } else if (element.colors.contains("Black")) {
                    scannedProduct.add(element.id);
                  }
                }
              });
            }
          }
        }
      }

    }

    final validator = Provider.of<ValidatorProvider>(context, listen: false);
    validator.searchValidator = true;

    setState(() {

    });

  }

  bool areComplementary(Color color1, Color color2) {
    HSLColor hslColor1 = HSLColor.fromColor(color1);
    HSLColor hslColor2 = HSLColor.fromColor(color2);
    double hueDifference = (hslColor1.hue - hslColor2.hue).abs() % 360.0;
    return hueDifference >= 165.0 && hueDifference <= 195.0;
  }

  // loadModel() async {
  //   //this function loads our model
  //   await Tflite.loadModel(
  //     model: 'assets/model_unquant.tflite',
  //     labels: 'assets/labels.txt',
  //   );
  // }

  loadModelColors() async {
    //this function loads our model
    await Tflite.loadModel(
      model: 'assets/color_model/model_unquant.tflite',
      labels: 'assets/color_model/labels.txt',
    );
  }

  pickImage() async {
    //this function to grab the image from camera
    var image = await picker.pickImage(source: ImageSource.camera);
    if (image == null) return null;

    setState(() {
      _image = File(image.path);
      // scanner = true;

    });

    _cropImage();

    // classifyImage(_image,image);
    if(Navigator.canPop(context)){
      Navigator.pop(context);
    }
  }

  pickGalleryImage() async {
    //this function to grab the image from gallery
    var image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return null;

    setState(() {
      _image = File(image.path);
      // scanner = true;

    });
    // classifyImage(_image,image);
    _cropImage();


    if(Navigator.canPop(context)){
      Navigator.pop(context);
    }
  }
  Uint8List? imageBytes;

  Future<void> _cropImage() async {
    if (_image != null) {
      imageBytes = await _image.readAsBytes();

      final croppedFile = await ImageCropper().cropImage(
        sourcePath: _image.path,
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 100,

        uiSettings: [
          AndroidUiSettings(
              toolbarTitle: 'Cropper',
              toolbarWidgetColor: CustomColors.MainColor,
              initAspectRatio: CropAspectRatioPreset.original,
              hideBottomControls: true,
              lockAspectRatio: false
          ),
          IOSUiSettings(
            title: 'Cropper',
          ),
          WebUiSettings(
            context: context,
            presentStyle: CropperPresentStyle.dialog,
            boundary: const CroppieBoundary(
              width: 520,
              height: 520,
            ),
            viewPort:
            const CroppieViewPort(width: 480, height: 480, type: 'circle'),
            enableExif: false,
            enableZoom: false,
            showZoomer: false,
            enableOrientation: false,
            enforceBoundary: true


          ),
        ],
      );
      // final croppedFile = await ImageCropping.cropImage(
      //     context: context,
      //     imageBytes: imageBytes!,
      //     onImageDoneListener: (data) {
      //       setState(
      //             () {
      //           imageBytes = data;
      //         },
      //       );
      //     },
      //     customAspectRatios: [
      //       CropAspectRatio(
      //         ratioX: 4,
      //         ratioY: 5,
      //       ),
      //     ],
      //     onImageStartLoading: showLoader,
      //     onImageEndLoading: hideLoader,
      //     visibleOtherAspectRatios: true,
      //     squareBorderWidth: 2,
      //     isConstrain: false,
      //     squareCircleColor: CustomColors.SecondColor,
      //     defaultTextColor: CustomColors.black,
      //     selectedTextColor: CustomColors.MainColor,
      //     colorForWhiteSpace: CustomColors.white,
      //     makeDarkerOutside: true,
      //     outputImageFormat: OutputImageFormat.jpg,
      //     encodingQuality: 10);
      if (croppedFile != null) {
        setState(() {
          _croppedFile = croppedFile;
          scanner = true;
        });
        classifyImage(File(_croppedFile!.path),_croppedFile!);
      }
    }
  }

  getResult(){
    filterProduct = [];
    if(category==0){
      if(shape == null&& color == null){
        for(int index=0;index<menuModel!.products.length;index++){
          filterProduct.add(menuModel!.products[index].id);
        }
      }else{
        if(color!=null && shape == null){
          for(int index=0;index<menuModel!.products.length;index++){
            if(color == "Red"){
              if(menuModel!.products[index].colors.contains("Red") || menuModel!.products[index].colors.contains("Burgundy")) {
                filterProduct.add(menuModel!.products[index].id);
              }
            }else if(color == "Pink"){
              if( menuModel!.products[index].colors.contains("Pink")||  menuModel!.products[index].colors.contains("Kashmiri")) {
                filterProduct.add(menuModel!.products[index].id);
              }
            }else if(color == "Brown"){
              if(menuModel!.products[index].colors.contains("Coffee") || menuModel!.products[index].colors.contains("Brown")) {
                filterProduct.add(menuModel!.products[index].id);
              }
            }else {
              if(menuModel!.products[index].colors.contains(color)) {
              filterProduct.add(menuModel!.products[index].id);
            }
            }
          }
        }
        else if(color==null && shape != null){
          for(int index=0;index<menuModel!.products.length;index++){
              if(menuModel!.products[index].shapes.contains(shape)) {
                filterProduct.add(menuModel!.products[index].id);
              }
          }
        }
        else if(shape == null && all == true){
          for(int index=0;index<menuModel!.products.length;index++){
            filterProduct.add(menuModel!.products[index].id);
          }
        }
        else{
          for(int index=0;index<menuModel!.products.length;index++){
            if(color == "Red"){
              if(menuModel!.products[index].shapes.contains(shape) && (menuModel!.products[index].colors.contains("Red") || menuModel!.products[index].colors.contains("Burgundy"))){
                filterProduct.add(menuModel!.products[index].id);
              }
            }else if(color == "Pink"){
              if( menuModel!.products[index].shapes.contains(shape) && (menuModel!.products[index].colors.contains("Pink")||  menuModel!.products[index].colors.contains("Kashmiri"))) {
                filterProduct.add(menuModel!.products[index].id);
              }
            }else if(color == "Brown"){
              if(menuModel!.products[index].shapes.contains(shape) && (menuModel!.products[index].colors.contains("Coffee") || menuModel!.products[index].colors.contains("Brown"))){
                filterProduct.add(menuModel!.products[index].id);
              }
            }else{
              if(menuModel!.products[index].shapes.contains(shape) && menuModel!.products[index].colors.contains(color)){
                filterProduct.add(menuModel!.products[index].id);
              }
            }
          }
        }

      }


    }else{
      if(shape == null&& color == null){
        for(int index=0;index<menuModel!.products.length;index++){
          if(menuModel!.products[index].category ==category){
            filterProduct.add(menuModel!.products[index].id);
          }
        }
      }else{
        if(color!=null && shape == null){
          for(int index=0;index<menuModel!.products.length;index++){
            if(menuModel!.products[index].category ==category){
              if(color == "Red"){
                if(menuModel!.products[index].colors.contains("Red") || menuModel!.products[index].colors.contains("Burgundy")) {
                  filterProduct.add(menuModel!.products[index].id);
                }
              }else if(color == "Pink"){
                if(menuModel!.products[index].colors.contains("Pink") || menuModel!.products[index].colors.contains("Kashmiri")) {
                  filterProduct.add(menuModel!.products[index].id);
                }
              }else if(color == "Brown"){
                if(menuModel!.products[index].colors.contains("Coffee") || menuModel!.products[index].colors.contains("Brown")) {
                  filterProduct.add(menuModel!.products[index].id);
                }
              }else if(menuModel!.products[index].colors.contains(color)) {
              filterProduct.add(menuModel!.products[index].id);
            }
            }
          }
        }else if(color==null && shape != null){
          for(int index=0;index<menuModel!.products.length;index++){
            if(menuModel!.products[index].category ==category){

              if(menuModel!.products[index].shapes.contains(shape)) {
              filterProduct.add(menuModel!.products[index].id);
            }
            }
          }
        }else{
          for(int index=0;index<menuModel!.products.length;index++){
            if(menuModel!.products[index].category ==category){
              if(color == "Red"){
                if(menuModel!.products[index].shapes.contains(shape) && (menuModel!.products[index].colors.contains("Red") || menuModel!.products[index].colors.contains("Burgundy"))) {
                  filterProduct.add(menuModel!.products[index].id);
                }
              }else if(color == "Pink"){
                if(menuModel!.products[index].shapes.contains(shape) && (menuModel!.products[index].colors.contains("Pink") || menuModel!.products[index].colors.contains("Kashmiri"))) {
                  filterProduct.add(menuModel!.products[index].id);
                }
              }else if(color == "Brown"){
                if(menuModel!.products[index].shapes.contains(shape) && (menuModel!.products[index].colors.contains("Coffee") || menuModel!.products[index].colors.contains("Brown"))) {
                  filterProduct.add(menuModel!.products[index].id);
                }
              }else if(menuModel!.products[index].shapes.contains(shape) && menuModel!.products[index].colors.contains(color)){
              filterProduct.add(menuModel!.products[index].id);
            }}
          }
        }

      }

    }

    final validator = Provider.of<ValidatorProvider>(context, listen: false);
    validator.searchValidator = true;

    setState(() {

    });
  }

  getSearchData(){
    searchProduct = [];
    for(int index=0;index<menuModel!.products.length;index++) {
      if (menuModel!.products[index].title.toLowerCase().contains(
          searchText.toLowerCase())){
        searchProduct.add(menuModel!.products[index].id);

        setState(() {

        });
      }
    }
    final validator = Provider.of<ValidatorProvider>(context, listen: false);
    validator.searchValidator = true;

    setState(() {

    });
  }


  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    return WillPopScope(
      onWillPop: (){
        if(scanner != false || result != false || searchText != ''){
          setState(() {
            scanner = false;
            result = false;
            searchText = '';
          });
          return Future.value(false);
        }else{
          return Future.value(true);
        }
      },
      child: Scaffold(
        backgroundColor: CustomColors.SecondColor,
        body: Container(
          decoration: decorationBackground,
          child: _loading?Center(child:  SpinKitPulse(
            color: CustomColors.MainColor,
          )):SafeArea(
            child: Column(
              children: <Widget>[
                SizedBox(height: 20,),
                //search
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(4),
                      width: 60,
                      alignment: Alignment.center,
                      child: Image.asset('assets/icons/logo.png'),
                       ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal:2,vertical: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _textEditingController,
                                style: TextStyle(fontSize: 12,color: CustomColors.black,fontWeight: FontWeight.w600),
                                onChanged: (value){
                                  setState(() {
                                    scanner = false;
                                    result = false;
                                  });

                                  searchText = value;
                                  getSearchData();
                                  setState(() {});
                                },
                                keyboardType: TextInputType.text,
                                decoration: InputDecoration(
                                  hintText: 'What Are You Searching For?',
                                  hintStyle: TextStyle(fontSize: 12,color: CustomColors.black,fontWeight: FontWeight.w400),
                                  suffixIcon: searchText==''?GestureDetector(
                                      onTap: (){
                                        scanner = false;
                                      },
                                      child: Container(
                                        height:50,
                                      width: 80,
                                      decoration: BoxDecoration(
                                        color: CustomColors.MainColor,
                                        borderRadius: BorderRadius.circular(25),
                                      ),
                                      child: Icon(Icons.search,color: CustomColors.white,))):
                                  GestureDetector(
                                      onTap: (){
                                        _textEditingController.clear();
                                        setState(() {
                                          searchText = '';
                                        });

                                        final validator = Provider.of<ValidatorProvider>(context, listen: false);
                                        validator.searchValidator = false;
                                      },
                                      child: Icon(Icons.cancel_outlined,color: CustomColors.offWhite,)),
                                  suffixIconColor: CustomColors.MainColor,
                                  fillColor: HexColor("#ffffff"),
                                  contentPadding: EdgeInsets.symmetric(vertical: 16,horizontal: 8),
                                  filled: true,
                                  enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: HexColor('#f7f7f7')),
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: HexColor('#f7f7f7')),
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  border: OutlineInputBorder(
                                    borderSide: BorderSide(color: HexColor('#f7f7f7')),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 4,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 50,),
                  ],
                ),

                //icons
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: (){
                            Navigator.push(context,PageRouteBuilder(

                              pageBuilder: (c, a1, a2) => QRPage(),
                              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                return FadeTransition(
                                  opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                  child: child,
                                );
                              },
                              transitionDuration: Duration(milliseconds: 300),
                            ));

                          },
                          child: Container(
                            padding: EdgeInsets.all(8),

                            child: Column(
                              children: [
                                Container(
                                  width:48,
                                  height:48,
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(25),
                                  border: Border.all(color: CustomColors.white),
                                  ),
                                    child: Image.asset("assets/icons/QR.png",fit: BoxFit.fill,)),
                                Text('QR',style: TextStyle(color: Colors.white))

                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12,),
                      Expanded(
                        child: GestureDetector(
                          onTap: (){
                            // Navigator.push(context,PageRouteBuilder(
                            //
                            //   pageBuilder: (c, a1, a2) => ScannerScreen(),
                            //   transitionsBuilder: (context, animation, secondaryAnimation, child) {
                            //     return FadeTransition(
                            //       opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                            //       child: child,
                            //     );
                            //   },
                            //   transitionDuration: Duration(milliseconds: 300),
                            // ));
                            result = false;
                            scanner = false;
                            final validator = Provider.of<ValidatorProvider>(context, listen: false);
                            validator.searchValidator = false;
                            category = 0;
                            color = null;
                            shape = null;
                            all = false;
                            setState(() {

                            });
                            showTutorialsDialog(context);
                          },
                          child: Container(
                            padding: EdgeInsets.all(8),
                            child: Column(
                              children: [
                                Container(
                                    width:48,
                                    height:48,
                                    padding: EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: CustomColors.white),
                                      borderRadius: BorderRadius.circular(50),
                                      boxShadow: [
                                        // BoxShadow(
                                        //   color: Colors.grey.withOpacity(0.5),
                                        //   spreadRadius: 0,
                                        //   blurRadius: 2,
                                        //   offset: Offset(0, 1), // changes position of shadow
                                        // ),
                                      ],),
                                    child: Image.asset("assets/icons/AI.png")),
                                Text('AI',style: TextStyle(color: Colors.white))

                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: (){
                            setState(() {
                              result = false;
                              scanner = false;
                              final validator = Provider.of<ValidatorProvider>(context, listen: false);
                              validator.searchValidator = false;
                            });
                          },
                          child: Container(
                            padding: EdgeInsets.all(8),
                            child: Column(
                              children: [
                                Container(
                                    width:48,
                                    height:48,
                                    padding: EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: CustomColors.white),
                                      borderRadius: BorderRadius.circular(50),
                                      // color: Colors.white,
                                      boxShadow: [
                                        // BoxShadow(
                                        //   color: Colors.grey.withOpacity(0.5),
                                        //   spreadRadius: 0,
                                        //   blurRadius: 2,
                                        //   offset: Offset(0, 1), // changes position of shadow
                                        // ),
                                      ],),
                                    child: Image.asset("assets/icons/FILTER.png")),
                                Text('Filter',style: TextStyle(color: Colors.white))

                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: scanner?
                  _scannedCategory == null?Center(child:  SpinKitPulse(
                    color: CustomColors.MainColor,
                  )):
                  Column(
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
                              height: MediaQuery.of(context).size.width * 0.3,
                              width: MediaQuery.of(context).size.width * 0.3,
                              child: ClipRRect(
                                borderRadius: BorderRadius.only(topLeft: Radius.circular(25),bottomLeft: Radius.circular(25)),
                                child: Image.file(
                                  File(_croppedFile!.path),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Expanded(
                              child: _scannedCategory != null
                                  ? _scannedCategory == null?Column(
                                    children: [
                                      Text(
                                _output!.isEmpty?'No Item matches':'The cloth is: ${_scannedCategory}',
                                style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w400,
                                ),
                              ),

                                    ],
                                  )
                                  : Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Container(child: Text('Your item seems to be a',textAlign: TextAlign.center,style: TextStyle(color: CustomColors.white,fontWeight: FontWeight.w500,fontSize: 16))),
                                  ),
                                  Text(_scannedCategory!,style: TextStyle(color: CustomColors.white,fontWeight: FontWeight.w500,fontSize: 16),),
                                  // if(_color!=null)
                                  // if(_scannedColor!.isNotEmpty)
                                  //   for(int i=0;i<_scannedColor!.length;i++)
                                  //     Container(
                                  //       height: 30,
                                  //       width: 30,
                                  //       color: _scannedColor[i],
                                  //     )


                                ],
                              )
                                  : Container(),
                            )
                          ],
                        ),
                      ),
                      Divider(
                        height: 25,
                        thickness: 1,
                      ),
                      // ignore: unnecessary_null_comparison
                      SizedBox(height: 8,),
                      if(_loading!=true)
                        _scannedCategory != null
                            ? _scannedCategory=='No items'?Text(
                          'No Item matches',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          ),
                        )
                            : Expanded(
                              child: Column(
                          children: [

                              Expanded(
                                child: scannedProduct.isNotEmpty?SingleChildScrollView(
                                  child: Column(
                                    children: [
                                      Row(
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text('Matched items',style: TextStyle(fontSize: 14,color: CustomColors.white,fontWeight: FontWeight.w500),),
                                          ),
                                        ],
                                      ),
                                      // uShape!=null?GridView(
                                      //   shrinkWrap: true,
                                      //   physics: NeverScrollableScrollPhysics(),
                                      //   padding: EdgeInsets.fromLTRB(8, 2, 8, 16),
                                      //   gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                      //       crossAxisCount: 2,
                                      //       crossAxisSpacing: 5.0,
                                      //       mainAxisSpacing: 5.0,
                                      //       childAspectRatio: 0.7
                                      //
                                      //   ),
                                      //   children: [
                                      //     for(int index=0;index<menuModel!.products.length;index++)
                                      //       if(scannedProduct.contains(menuModel!.products[index].id))
                                      //         if(menuModel!.products[index].shapes.contains(uShape))
                                      //           Padding(
                                      //           padding: const EdgeInsets.all(8.0),
                                      //           child: GestureDetector(
                                      //             onTap: (){
                                      //
                                      //               Navigator.push(context,PageRouteBuilder(
                                      //
                                      //                 pageBuilder: (c, a1, a2) => MenuItemScreen(product:menuModel!.products[index],menuModel: menuModel,),
                                      //                 transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                      //                   return FadeTransition(
                                      //                     opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                      //                     child: child,
                                      //                   );
                                      //                 },
                                      //                 transitionDuration: Duration(milliseconds: 300),
                                      //               ));
                                      //
                                      //             },
                                      //             child: Container(
                                      //               decoration: BoxDecoration(
                                      //                 // color: Colors.white,
                                      //                 borderRadius: BorderRadius.circular(10),
                                      //
                                      //                 // boxShadow: [
                                      //                 //   BoxShadow(
                                      //                 //     color: Colors.grey.withOpacity(0.5),
                                      //                 //     spreadRadius: 0,
                                      //                 //     blurRadius: 2,
                                      //                 //     offset: Offset(0, 1), // changes position of shadow
                                      //                 //   ),
                                      //                 // ],
                                      //               ),
                                      //               child: Column(
                                      //                 crossAxisAlignment: CrossAxisAlignment.center,
                                      //                 children: [
                                      //                   Expanded(
                                      //                     child: Container(
                                      //
                                      //                       child: Stack(
                                      //                         children: [
                                      //                           ClipRRect(
                                      //                             borderRadius: BorderRadius.circular(10),
                                      //                             child: Container(
                                      //
                                      //                                 height: MediaQuery.of(context).size.width,
                                      //                                 width: MediaQuery.of(context).size.width/2,
                                      //                                 child: Image.asset(menuModel!.products[index].images[0],fit: BoxFit.fill,)),
                                      //                           ),
                                      //                           Positioned(
                                      //                             bottom: 20,
                                      //                             left: MediaQuery.of(context).size.width/5,
                                      //                             child: GestureDetector(
                                      //                               onTap: (){
                                      //                                 if(userProvider.user!=null){
                                      //
                                      //                                   if(cartModel!=null){
                                      //                                   if(cartModel!.products.contains(menuModel!.products[index].id)){
                                      //                                     _success();
                                      //                                   }else{
                                      //                                     cartModel!.products.add(menuModel!.products[index].id);
                                      //                                     cartModel!.quantity.add(1);
                                      //                                     serviceController.saveCardToSharedPref(cartModelToJson(cartModel!));
                                      //                                     _success();
                                      //                                   }
                                      //                                 }else{
                                      //                                   cartModel = CartModel(products: [menuModel!.products[index].id],quantity: [1], orderStatus: "pending");
                                      //                                   serviceController.saveCardToSharedPref(cartModelToJson(cartModel!));
                                      //                                   _success();
                                      //                                 }
                                      //                                 }else{
                                      //                                   Navigator.pushReplacement(context,PageRouteBuilder(
                                      //
                                      //                                     pageBuilder: (c, a1, a2) => WelcomeScreen(),
                                      //                                     transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                      //                                       return FadeTransition(
                                      //                                         opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                      //                                         child: child,
                                      //                                       );
                                      //                                     },
                                      //                                     transitionDuration: Duration(milliseconds: 500),
                                      //                                   ));
                                      //                                 }
                                      //
                                      //                               },
                                      //                               child: Container(
                                      //                                 height: 24,
                                      //                                 width: 24,
                                      //                                 decoration: BoxDecoration(
                                      //                                     borderRadius: BorderRadius.circular(12),
                                      //                                     color: CustomColors.MainColor,
                                      //                                     border: Border.all(color: CustomColors.white)
                                      //                                 ),
                                      //                                 alignment: Alignment.center,
                                      //                                 child: const Icon(Icons.add,color: CustomColors.white,size: 16,),
                                      //                               ),
                                      //                             ),
                                      //                           ),
                                      //
                                      //                         ],
                                      //                       ),
                                      //                     ),
                                      //                   ),
                                      //                   Padding(
                                      //                     padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                                      //                     child: Column(
                                      //                       crossAxisAlignment: CrossAxisAlignment.start,
                                      //                       mainAxisAlignment: MainAxisAlignment.start,
                                      //
                                      //                       children: [
                                      //                         Container(child: Text(menuModel!.products[index].title,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500,color: CustomColors.white)),),
                                      //                       SizedBox(
                                      //                         height: 4  ,
                                      //                       ),
                                      //                           Row(
                                      //                             mainAxisSize: MainAxisSize.min,
                                      //                             children: [
                                      //                               for(int i=0;i<menuModel!.products[index].colors.length;i++)
                                      //                                 Container(
                                      //                                 height: 16,
                                      //                                 width: 16,
                                      //                                 decoration: BoxDecoration(
                                      //                                   color: getColorVal(menuModel!.products[index].colors[i]),
                                      //                                   borderRadius: BorderRadius.circular(100),
                                      //                                   border: Border.all(
                                      //                                     color: HexColor("#dadada"),
                                      //                                   ),
                                      //                                 ),
                                      //                               ),
                                      //                               SizedBox(width: 5,),
                                      //                             ],
                                      //                           ),
                                      //
                                      //                         // SizedBox(height: 4,),
                                      //                         // Container(child: Text(menuModel!.products[index].dimensions.toString(),style: TextStyle(fontSize: 10,fontWeight: FontWeight.w600,color: CustomColors.MainColor,)),),
                                      //                       ],
                                      //                     ),
                                      //                   ),
                                      //                 ],),
                                      //             ),
                                      //           ),
                                      //         )
                                      //   ],
                                      // ):
                                      GridView(
                                        shrinkWrap: true,
                                        physics: NeverScrollableScrollPhysics(),
                                        padding: EdgeInsets.fromLTRB(8, 2, 8, 16),
                                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: 2,
                                            crossAxisSpacing: 5.0,
                                            mainAxisSpacing: 5.0,
                                            childAspectRatio: 0.7

                                        ),
                                        children: [
                                          for(int index=0;index<menuModel!.products.length;index++)
                                            if(scannedProduct.contains(menuModel!.products[index].id))
                                              Padding(
                                                padding: const EdgeInsets.all(8.0),
                                                child: GestureDetector(
                                                  onTap: (){

                                                    Navigator.push(context,PageRouteBuilder(

                                                      pageBuilder: (c, a1, a2) => MenuItemScreen(product:menuModel!.products[index],menuModel: menuModel,),
                                                      transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                                        return FadeTransition(
                                                          opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                                          child: child,
                                                        );
                                                      },
                                                      transitionDuration: Duration(milliseconds: 300),
                                                    ));

                                                  },
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      // color: Colors.white,
                                                      borderRadius: BorderRadius.circular(10),

                                                      // boxShadow: [
                                                      //   BoxShadow(
                                                      //     color: Colors.grey.withOpacity(0.5),
                                                      //     spreadRadius: 0,
                                                      //     blurRadius: 2,
                                                      //     offset: Offset(0, 1), // changes position of shadow
                                                      //   ),
                                                      // ],
                                                    ),
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.center,
                                                      children: [
                                                        Expanded(
                                                          child: Container(

                                                            child: Stack(
                                                              children: [
                                                                ClipRRect(
                                                                  borderRadius: BorderRadius.circular(10),
                                                                  child: Container(

                                                                      height: MediaQuery.of(context).size.width,
                                                                      width: MediaQuery.of(context).size.width/2,
                                                                      child: Image.asset(menuModel!.products[index].images[0],fit: BoxFit.fill,)),
                                                                ),
                                                                Positioned(
                                                                  bottom: 20,
                                                                  left: MediaQuery.of(context).size.width/5,
                                                                  child: GestureDetector(
                                                                    onTap: (){
                                                                      if(userProvider.user!=null){

                                                                        if(cartModel!=null){
                                                                        if(cartModel!.products.contains(menuModel!.products[index].id)){
                                                                          _success();
                                                                        }else{
                                                                          cartModel!.products.add(menuModel!.products[index].id);
                                                                          cartModel!.quantity.add(1);
                                                                          if(userProvider.user!.size!=null){
                                                                            cartModel!.sizes.add(userProvider.user!.size!);
                                                                          }else{
                                                                            cartModel!.sizes.add('XS');
                                                                          }
                                                                          serviceController.saveCardToSharedPref(cartModelToJson(cartModel!));
                                                                          _success();
                                                                        }
                                                                      }else{
                                                                          if(userProvider.user!.size!=null){
                                                                            cartModel = CartModel(products: [menuModel!.products[index].id],quantity: [1],sizes: [userProvider.user!.size!], orderStatus: "pending");
                                                                          }else{
                                                                            cartModel = CartModel(products: [menuModel!.products[index].id],quantity: [1],sizes: ['XS'], orderStatus: "pending");
                                                                          }

                                                                        serviceController.saveCardToSharedPref(cartModelToJson(cartModel!));
                                                                        _success();
                                                                      }
                                                                      }else{
                                                                        Navigator.pushReplacement(context,PageRouteBuilder(

                                                                          pageBuilder: (c, a1, a2) => WelcomeScreen(),
                                                                          transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                                                            return FadeTransition(
                                                                              opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                                                              child: child,
                                                                            );
                                                                          },
                                                                          transitionDuration: Duration(milliseconds: 500),
                                                                        ));
                                                                      }

                                                                    },
                                                                    child: Container(
                                                                      height: 24,
                                                                      width: 24,
                                                                      decoration: BoxDecoration(
                                                                          borderRadius: BorderRadius.circular(12),
                                                                          color: CustomColors.MainColor,
                                                                          border: Border.all(color: CustomColors.white)
                                                                      ),
                                                                      alignment: Alignment.center,
                                                                      child: const Icon(Icons.add,color: CustomColors.white,size: 16,),
                                                                    ),
                                                                  ),
                                                                ),

                                                              ],
                                                            ),
                                                          ),
                                                        ),
                                                        Padding(
                                                          padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                                                          child: Column(
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            mainAxisAlignment: MainAxisAlignment.start,

                                                            children: [
                                                              Container(child: Text(menuModel!.products[index].title,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500,color: CustomColors.white)),),
                                                            SizedBox(
                                                              height: 4  ,
                                                            ),
                                                                // Row(
                                                                //   mainAxisSize: MainAxisSize.min,
                                                                //   children: [
                                                                //     for(int i=0;i<menuModel!.products[index].colors.length;i++)
                                                                //       Container(
                                                                //       height: 16,
                                                                //       width: 16,
                                                                //       decoration: BoxDecoration(
                                                                //         color: getColorVal(menuModel!.products[index].colors[i]),
                                                                //         borderRadius: BorderRadius.circular(100),
                                                                //         border: Border.all(
                                                                //           color: HexColor("#dadada"),
                                                                //         ),
                                                                //       ),
                                                                //     ),
                                                                //     SizedBox(width: 5,),
                                                                //   ],
                                                                // ),

                                                              // SizedBox(height: 4,),
                                                              // Container(child: Text(menuModel!.products[index].dimensions.toString(),style: TextStyle(fontSize: 10,fontWeight: FontWeight.w600,color: CustomColors.MainColor,)),),
                                                            ],
                                                          ),
                                                        ),
                                                      ],),
                                                  ),
                                                ),
                                              )
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text('Related to',style: TextStyle(fontSize: 14,color: CustomColors.white,fontWeight: FontWeight.w500),),
                                          ),
                                        ],
                                      ),
                                      SizedBox(
                                        height: 190,
                                        child: uShape!=null?ListView.builder(
                                            scrollDirection: Axis.horizontal,
                                            itemCount: menuModel!.products.length,
                                            itemBuilder: (context,index) {
                                              return
                                              menuModel!.products[index].shapes.contains(uShape)?
                                                categoryRelated.contains(menuModel!.products[index].category)?Padding(
                                                padding: const EdgeInsets.all(4.0),
                                                child: GestureDetector(
                                                  onTap: (){

                                                    Navigator.push(context,PageRouteBuilder(

                                                      pageBuilder: (c, a1, a2) => MenuItemScreen(product:menuModel!.products[index],menuModel: menuModel,),
                                                      transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                                        return FadeTransition(
                                                          opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                                          child: child,
                                                        );
                                                      },
                                                      transitionDuration: Duration(milliseconds: 300),
                                                    ));

                                                  },
                                                  child: Container(
                                                    height: 160,
                                                    width: 120,
                                                    decoration: BoxDecoration(
                                                      // color: Colors.white,
                                                      borderRadius: BorderRadius.circular(10),

                                                      // boxShadow: [
                                                      //   BoxShadow(
                                                      //     color: Colors.grey.withOpacity(0.5),
                                                      //     spreadRadius: 0,
                                                      //     blurRadius: 2,
                                                      //     offset: Offset(0, 1), // changes position of shadow
                                                      //   ),
                                                      // ],
                                                    ),
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.center,
                                                      children: [
                                                        Stack(
                                                          children: [
                                                            Container(
                                                              height: 140,
                                                              width: 104,
                                                              child: ClipRRect(
                                                                borderRadius: BorderRadius.circular(10),
                                                                child: Image.asset(menuModel!.products[index].images[0],fit: BoxFit.fill,),
                                                              ),
                                                            ),
                                                            Positioned(
                                                              bottom: 20,
                                                              left: 40,
                                                              child: GestureDetector(
                                                                onTap: (){
                                                                  if(userProvider.user!=null){

                                                                  if(cartModel!=null){
                                                                    if(cartModel!.products.contains(menuModel!.products[index].id)){
                                                                      _success();
                                                                    }else{
                                                                      cartModel!.products.add(menuModel!.products[index].id);
                                                                      cartModel!.quantity.add(1);
                                                                      if(userProvider.user!.size!=null){
                                                                        cartModel!.sizes.add(userProvider.user!.size!);
                                                                      }else{
                                                                        cartModel!.sizes.add('XS');
                                                                      }
                                                                      serviceController.saveCardToSharedPref(cartModelToJson(cartModel!));
                                                                      _success();
                                                                    }
                                                                  }else{
                                                                    if(userProvider.user!.size!=null){
                                                                      cartModel = CartModel(products: [menuModel!.products[index].id],quantity: [1],sizes: [userProvider.user!.size!], orderStatus: "pending");
                                                                    }else{
                                                                      cartModel = CartModel(products: [menuModel!.products[index].id],quantity: [1],sizes: ['XS'], orderStatus: "pending");
                                                                    }                                                                    serviceController.saveCardToSharedPref(cartModelToJson(cartModel!));
                                                                    _success();
                                                                  }
                                                                  }else{
                                                                    Navigator.pushReplacement(context,PageRouteBuilder(

                                                                      pageBuilder: (c, a1, a2) => WelcomeScreen(),
                                                                      transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                                                        return FadeTransition(
                                                                          opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                                                          child: child,
                                                                        );
                                                                      },
                                                                      transitionDuration: Duration(milliseconds: 500),
                                                                    ));
                                                                  }
                                                                },
                                                                child: Container(
                                                                  height: 24,
                                                                  width: 24,
                                                                  decoration: BoxDecoration(
                                                                      borderRadius: BorderRadius.circular(12),
                                                                      color: CustomColors.MainColor,
                                                                      border: Border.all(color: CustomColors.white)
                                                                  ),
                                                                  alignment: Alignment.center,
                                                                  child: const Icon(Icons.add,color: CustomColors.white,size: 16,),
                                                                ),
                                                              ),
                                                            ),

                                                          ],
                                                        ),
                                                        Padding(
                                                          padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                                                          child: Column(
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            mainAxisAlignment: MainAxisAlignment.start,
                                                            children: [
                                                              Container(child: Text(menuModel!.products[index].title,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500,color: CustomColors.white)),),

                                                            ],
                                                          ),
                                                        ),
                                                      ],),
                                                  ),
                                                ),
                                              ):SizedBox():SizedBox();
                                            }
                                        ):ListView.builder(
                                            scrollDirection: Axis.horizontal,
                                            itemCount: menuModel!.products.length,
                                            itemBuilder: (context,index) {
                                              return categoryRelated.contains(menuModel!.products[index].category)?Padding(
                                                padding: const EdgeInsets.all(4.0),
                                                child: GestureDetector(
                                                  onTap: (){

                                                    Navigator.push(context,PageRouteBuilder(

                                                      pageBuilder: (c, a1, a2) => MenuItemScreen(product:menuModel!.products[index],menuModel: menuModel,),
                                                      transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                                        return FadeTransition(
                                                          opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                                          child: child,
                                                        );
                                                      },
                                                      transitionDuration: Duration(milliseconds: 300),
                                                    ));

                                                  },
                                                  child: Container(
                                                    height: 160,
                                                    width: 120,
                                                    decoration: BoxDecoration(
                                                      // color: Colors.white,
                                                      borderRadius: BorderRadius.circular(10),

                                                      // boxShadow: [
                                                      //   BoxShadow(
                                                      //     color: Colors.grey.withOpacity(0.5),
                                                      //     spreadRadius: 0,
                                                      //     blurRadius: 2,
                                                      //     offset: Offset(0, 1), // changes position of shadow
                                                      //   ),
                                                      // ],
                                                    ),
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.center,
                                                      children: [
                                                        Stack(
                                                          children: [
                                                            Container(
                                                              height: 140,
                                                              width: 104,
                                                              child: ClipRRect(
                                                                borderRadius: BorderRadius.circular(10),
                                                                child: Image.asset(menuModel!.products[index].images[0],fit: BoxFit.fill,),
                                                              ),
                                                            ),
                                                            Positioned(
                                                              bottom: 20,
                                                              left: 40,
                                                              child: GestureDetector(
                                                                onTap: (){
                                                                  if(userProvider.user!=null){

                                                                  if(cartModel!=null){
                                                                    if(cartModel!.products.contains(menuModel!.products[index].id)){
                                                                      _success();
                                                                    }else{
                                                                      cartModel!.products.add(menuModel!.products[index].id);
                                                                      cartModel!.quantity.add(1);
                                                                      if(userProvider.user!.size!=null){
                                                                        cartModel!.sizes.add(userProvider.user!.size!);
                                                                      }else{
                                                                        cartModel!.sizes.add('XS');
                                                                      }
                                                                      serviceController.saveCardToSharedPref(cartModelToJson(cartModel!));
                                                                      _success();
                                                                    }
                                                                  }else{
                                                                    if(userProvider.user!.size!=null){
                                                                      cartModel = CartModel(products: [menuModel!.products[index].id],quantity: [1],sizes: [userProvider.user!.size!], orderStatus: "pending");
                                                                    }else{
                                                                      cartModel = CartModel(products: [menuModel!.products[index].id],quantity: [1],sizes: ['XS'], orderStatus: "pending");
                                                                    }
                                                                    serviceController.saveCardToSharedPref(cartModelToJson(cartModel!));
                                                                    _success();
                                                                  }
                                                                  }else{
                                                                    Navigator.pushReplacement(context,PageRouteBuilder(

                                                                      pageBuilder: (c, a1, a2) => WelcomeScreen(),
                                                                      transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                                                        return FadeTransition(
                                                                          opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                                                          child: child,
                                                                        );
                                                                      },
                                                                      transitionDuration: Duration(milliseconds: 500),
                                                                    ));
                                                                  }
                                                                },
                                                                child: Container(
                                                                  height: 24,
                                                                  width: 24,
                                                                  decoration: BoxDecoration(
                                                                       borderRadius: BorderRadius.circular(12),
                                                                      color: CustomColors.MainColor,
                                                                      border: Border.all(color: CustomColors.white)
                                                                  ),
                                                                  alignment: Alignment.center,
                                                                  child: const Icon(Icons.add,color: CustomColors.white,size: 16,),
                                                                ),
                                                              ),
                                                            ),

                                                          ],
                                                        ),
                                                        Padding(
                                                          padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                                                          child: Column(
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            mainAxisAlignment: MainAxisAlignment.start,
                                                            children: [
                                                              Container(child: Text(menuModel!.products[index].title,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500,color: CustomColors.white)),),

                                                            ],
                                                          ),
                                                        ),
                                                      ],),
                                                  ),
                                                ),
                                              ):SizedBox();
                                            }
                                        ),
                                      ),
                                    ],
                                  ),
                                ):Center(child:  SpinKitPulse(
                                  color: CustomColors.MainColor,
                                )),
                              ),
                            


                          ],
                        ),
                            )
                            : Container(),

                    ],
                  ):searchText==''?
                  !result?Container(
                        height: 200,
                        width: MediaQuery.of(context).size.width,
                        child:Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: ListView(
                            scrollDirection: Axis.vertical,
                            children: [
                              Container(
                                child: Text('Color',style: TextStyle(fontWeight: FontWeight.w500,color: Colors.white),),
                              ),
                              Container(
                                height: 36,
                                child: ListView(
                                  scrollDirection: Axis.horizontal,
                                  children: [
                                    GestureDetector(
                                      onTap: (){
                                        color = 'Red';
                                        setState(() {

                                        });
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(6.0),
                                        child: Container(
                                          height: 25,
                                          width: 25,
                                          decoration: BoxDecoration(
                                              color: Colors.red,
                                              border: Border.all(
                                                  color:color == 'Red'?CustomColors.black:CustomColors.white
                                              ),
                                              borderRadius: BorderRadius.circular(100)
                                          ),
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: (){
                                        color = 'Green';
                                        setState(() {

                                        });
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(6.0),
                                        child: Container(
                                          height: 25,
                                          width: 25,
                                          decoration: BoxDecoration(
                                              color: Colors.green,
                                              border: Border.all(
                                                  color:color == 'Green'?CustomColors.black:CustomColors.white
                                              ),
                                              borderRadius: BorderRadius.circular(100)
                                          ),
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: (){
                                        color = 'Blue';
                                        setState(() {

                                        });
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(6.0),
                                        child: Container(
                                          height: 25,
                                          width: 25,
                                          decoration: BoxDecoration(
                                              color: Colors.blue,
                                              border: Border.all(
                                                  color:color == 'Blue'?CustomColors.black:CustomColors.white
                                              ),
                                              borderRadius: BorderRadius.circular(100)
                                          ),
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: (){
                                        color = 'White';
                                        setState(() {

                                        });
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(6.0),
                                        child: Container(
                                          height: 25,
                                          width: 25,
                                          decoration: BoxDecoration(
                                              color: Colors.white,
                                              border: Border.all(
                                                  color:color == 'White'?CustomColors.black:CustomColors.white
                                              ),
                                              borderRadius: BorderRadius.circular(100)
                                          ),
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: (){
                                        color = 'Black';
                                        setState(() {

                                        });
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(6.0),
                                        child: Container(
                                          height: 25,
                                          width: 25,
                                          decoration: BoxDecoration(
                                              color: Colors.black,
                                              border: Border.all(
                                                  color:color == 'Black'?CustomColors.black:CustomColors.white
                                              ),
                                              borderRadius: BorderRadius.circular(100)
                                          ),
                                        ), ),
                                    ),
                                    GestureDetector(
                                      onTap: (){
                                        color = 'Grey';
                                        setState(() {

                                        });  },
                                      child: Padding(
                                        padding: const EdgeInsets.all(6.0),
                                        child: Container(
                                          height: 25,
                                          width: 25,
                                          decoration: BoxDecoration(
                                              color: Colors.grey,
                                              border: Border.all(
                                                  color:color == 'Grey'?CustomColors.black:CustomColors.white
                                              ),
                                              borderRadius: BorderRadius.circular(100)
                                          ),
                                        ),),
                                    ),
                                    // GestureDetector(
                                    //   onTap: (){
                                    //     color = 'Kashmiri';
                                    //     setState(() {
                                    //
                                    //     });  },
                                    //   child: Padding(
                                    //     padding: const EdgeInsets.all(6.0),
                                    //     child: Container(
                                    //       height: 25,
                                    //       width: 25,
                                    //       decoration: BoxDecoration(
                                    //           color: HexColor("#FFB6C1"),
                                    //           border: Border.all(
                                    //               color:color == 'Kashmiri'?CustomColors.black:CustomColors.white
                                    //           ),
                                    //           borderRadius: BorderRadius.circular(100)
                                    //       ),
                                    //     ),),
                                    // ),
                                    GestureDetector(
                                      onTap: (){
                                        color = 'Olive';
                                        setState(() {

                                        });  },
                                      child: Padding(
                                        padding: const EdgeInsets.all(6.0),
                                        child: Container(
                                          height: 25,
                                          width: 25,
                                          decoration: BoxDecoration(
                                              color: HexColor("#808000"),
                                              border: Border.all(
                                                  color:color == 'Olive'?CustomColors.black:CustomColors.white
                                              ),
                                              borderRadius: BorderRadius.circular(100)
                                          ),
                                        ),),
                                    ),
                                    GestureDetector(
                                      onTap: (){
                                        color = 'Purple';
                                        setState(() {

                                        });  },
                                      child: Padding(
                                        padding: const EdgeInsets.all(6.0),
                                        child: Container(
                                          height: 25,
                                          width: 25,
                                          decoration: BoxDecoration(
                                              color: Colors.purple,
                                              border: Border.all(
                                                  color:color == 'Purple'?CustomColors.black:CustomColors.white
                                              ),
                                              borderRadius: BorderRadius.circular(100)
                                          ),
                                        ),),
                                    ),
                                    GestureDetector(
                                      onTap: (){
                                        color = 'Orange';
                                        setState(() {

                                        });  },
                                      child: Padding(
                                        padding: const EdgeInsets.all(6.0),
                                        child: Container(
                                          height: 25,
                                          width: 25,
                                          decoration: BoxDecoration(
                                              color: Colors.orange,
                                              border: Border.all(
                                                  color:color == 'Orange'?CustomColors.black:CustomColors.white
                                              ),
                                              borderRadius: BorderRadius.circular(100)
                                          ),
                                        ),),
                                    ),
                                    // GestureDetector(
                                    //   onTap: (){
                                    //     color = 'Burgundy';
                                    //     setState(() {
                                    //
                                    //     });  },
                                    //   child: Padding(
                                    //     padding: const EdgeInsets.all(6.0),
                                    //     child: Container(
                                    //       height: 25,
                                    //       width: 25,
                                    //       decoration: BoxDecoration(
                                    //           color: HexColor("#800020"),
                                    //           border: Border.all(
                                    //               color:color == 'Burgundy'?CustomColors.black:CustomColors.white
                                    //           ),
                                    //           borderRadius: BorderRadius.circular(100)
                                    //       ),
                                    //     ),),
                                    // ),
                                    GestureDetector(
                                      onTap: (){
                                        color = 'Beige';
                                        setState(() {

                                        });  },
                                      child: Padding(
                                        padding: const EdgeInsets.all(6.0),
                                        child: Container(
                                          height: 25,
                                          width: 25,
                                          decoration: BoxDecoration(
                                              color: HexColor("#F5F5DC"),
                                              border: Border.all(
                                                  color:color == 'Beige'?CustomColors.black:CustomColors.white
                                              ),
                                              borderRadius: BorderRadius.circular(100)
                                          ),
                                        ),),
                                    ),
                                    GestureDetector(
                                      onTap: (){
                                        color = 'Mint Green';
                                        setState(() {

                                        });  },
                                      child: Padding(
                                        padding: const EdgeInsets.all(6.0),
                                        child: Container(
                                          height: 25,
                                          width: 25,
                                          decoration: BoxDecoration(
                                              color: Colors.greenAccent,
                                              border: Border.all(
                                                  color:color == 'Mint Green'?CustomColors.black:CustomColors.white
                                              ),
                                              borderRadius: BorderRadius.circular(100)
                                          ),
                                        ),),
                                    ),
                                    GestureDetector(
                                      onTap: (){
                                        color = 'Brown';
                                        setState(() {

                                        });  },
                                      child: Padding(
                                        padding: const EdgeInsets.all(6.0),
                                        child: Container(
                                          height: 25,
                                          width: 25,
                                          decoration: BoxDecoration(
                                              color: Colors.brown,
                                              border: Border.all(
                                                  color:color == 'Brown'?CustomColors.black:CustomColors.white
                                              ),
                                              borderRadius: BorderRadius.circular(100)
                                          ),
                                        ),),
                                    ),
                                    // GestureDetector(
                                    //   onTap: (){
                                    //     color = 'Coffee';
                                    //     setState(() {
                                    //
                                    //     });  },
                                    //   child: Padding(
                                    //     padding: const EdgeInsets.all(6.0),
                                    //     child: Container(
                                    //       height: 25,
                                    //       width: 25,
                                    //       decoration: BoxDecoration(
                                    //           color: HexColor("#6F4E37"),
                                    //           border: Border.all(
                                    //               color:color == 'Coffee'?CustomColors.black:CustomColors.white
                                    //           ),
                                    //           borderRadius: BorderRadius.circular(100)
                                    //       ),
                                    //     ),),
                                    // ),
                                    GestureDetector(
                                      onTap: (){
                                        color = 'Pink';
                                        setState(() {

                                        });  },
                                      child: Padding(
                                        padding: const EdgeInsets.all(6.0),
                                        child: Container(
                                          height: 25,
                                          width: 25,
                                          decoration: BoxDecoration(
                                              color: Colors.pinkAccent.withOpacity(.5),
                                              border: Border.all(
                                                  color:color == 'Pink'?CustomColors.black:CustomColors.white
                                              ),
                                              borderRadius: BorderRadius.circular(100)
                                          ),
                                        ),),
                                    ),
                                    GestureDetector(
                                      onTap: (){
                                        color = 'Baby blue';
                                        setState(() {

                                        });  },
                                      child: Padding(
                                        padding: const EdgeInsets.all(6.0),
                                        child: Container(
                                          height: 25,
                                          width: 25,
                                          decoration: BoxDecoration(
                                              color: Colors.lightBlueAccent,
                                              border: Border.all(
                                                  color:color == 'Baby blue'?CustomColors.black:CustomColors.white
                                              ),
                                              borderRadius: BorderRadius.circular(100)
                                          ),
                                        ),),
                                    ),
                                  ],
                                ),
                              ),
                              Divider(),
                              Container(
                                child: Text('Body shape',style: TextStyle(fontWeight: FontWeight.w500,color: Colors.white),),
                              ),
                              Container(
                                height: 106,
                                child: ListView(
                                  scrollDirection: Axis.horizontal,
                                  children: [
                                  GestureDetector(
                                    onTap: (){
                                      shape = null;
                                      all = true;
                                      setState(() {
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(4.0),
                                      child: Column(
                                        children: [
                                          Container(
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                  border: Border.all(color:shape == null && all == true?CustomColors.black:CustomColors.white,width: 2),
                                                  borderRadius: BorderRadius.circular(50)
                                              ),
                                              height: shape == null && all == true?64:52,
                                              width: shape == null && all == true?64:52,
                                              child: Image.asset("assets/icons/All.png",)),
                                          Text('All',
                                              style: TextStyle(fontSize: 12,color: CustomColors.white,fontWeight: FontWeight.w500)),

                                        ],
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: (){
                                      shape = 'rectangle';
                                      setState(() {
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(4.0),
                                      child: Column(
                                        children: [
                                          Container(
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                  border: Border.all(color:shape == 'rectangle'?CustomColors.black:CustomColors.white,width: 2),
                                                  borderRadius: BorderRadius.circular(50)
                                              ),
                                              height: shape == 'rectangle'?64:52,
                                              width: shape == 'rectangle'?64:52,
                                              child: Image.asset("assets/icons/rectangle_search.png",)),
                                          Text('Rectangle',
                                              style: TextStyle(fontSize: 12,color: CustomColors.white,fontWeight: FontWeight.w500)),

                                        ],
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: (){
                                      shape = 'pear';
                                      setState(() {

                                      });  },
                                    child: Padding(
                                      padding: const EdgeInsets.all(4.0),
                                      child: Column(
                                        children: [
                                          Container(
                                              decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  border: Border.all(color:shape == 'pear'?CustomColors.black:CustomColors.white,width: 2),
                                                  borderRadius: BorderRadius.circular(50)
                                              ),
                                              height: shape == 'pear'?64:52,
                                              width: shape == 'pear'?64:52,
                                              child: Image.asset("assets/icons/bear_search.png",)),
                                          Text('Pear',
                                              style: TextStyle(fontSize: 12,color: CustomColors.white,fontWeight: FontWeight.w500)),
                                        ],
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: (){
                                      shape = 'inverted triangle';
                                      setState(() {
                                      });  },
                                    child: Padding(
                                      padding: const EdgeInsets.all(4.0),
                                      child: Column(
                                        children: [
                                          Container(
                                              decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  border: Border.all(color:shape == 'inverted triangle'?CustomColors.black:CustomColors.white,width: 2),
                                                  borderRadius: BorderRadius.circular(50)
                                              ),
                                              height: shape == 'inverted triangle'?64:52,
                                              width: shape == 'inverted triangle'?64:52,
                                              child: Image.asset("assets/icons/inverted_rectangle.png",)),
                                          Container(
                                            width: 60,
                                            child: Text('Inverted triangle',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(fontSize: 12,color: CustomColors.white,fontWeight: FontWeight.w500)),
                                          ),

                                        ],
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: (){
                                      shape = 'hour-glass';
                                      setState(() {
                                      });},
                                    child: Padding(
                                      padding: const EdgeInsets.all(4.0),
                                      child: Column(
                                        children: [
                                          Container(
                                              decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  border: Border.all(color:shape == 'hour-glass'?CustomColors.black:CustomColors.white,width: 2),
                                                  borderRadius: BorderRadius.circular(50)
                                              ),
                                              height: shape == 'hour-glass'?64:52,
                                              width: shape == 'hour-glass'?64:52,
                                              child: Image.asset("assets/icons/hourglass_search.png",)),
                                          Text('Hourglass',
                                              style: TextStyle(fontSize: 12,color: CustomColors.white,fontWeight: FontWeight.w500)),
                                        ],
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: (){
                                      shape = 'apple';
                                      setState(() {
                                      });},
                                    child: Padding(
                                      padding: const EdgeInsets.all(4.0),
                                      child: Column(
                                        children: [
                                          Container(
                                              decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  border: Border.all(color:shape == 'apple'?CustomColors.black:CustomColors.white,width: 2),
                                                  borderRadius: BorderRadius.circular(50)
                                              ),
                                              child: Container(
                                                  height: shape == 'apple'?64:50,
                                                  width: shape == 'apple'?64:50,
                                                  child: Image.asset("assets/icons/hourglass_search.png",))),
                                          Text('Apple',
                                              style: TextStyle(fontSize: 12,color: CustomColors.white,fontWeight: FontWeight.w500)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],),
                              ),
                              Divider(),
                              Container(
                                child: Text('Category',style: TextStyle(fontWeight: FontWeight.w500,color: Colors.white),),
                              ),
                              SizedBox(
                                height: 40,
                                child: ListView(
                                  scrollDirection: Axis.horizontal,
                                  children: [
                                    for(int i = 0;i<menuModel!.categories.length;i++)
                                      GestureDetector(
                                        onTap: (){
                                          setState(() {
                                            category = menuModel!.categories[i].id;
                                          });
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.all(6.0),
                                          child: Container(
                                            width: 90,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: category == menuModel!.categories[i].id?CustomColors.white:null,
                                              border: Border.all(color: CustomColors.white , width: 1),
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            child: Padding(
                                              padding: const EdgeInsets.symmetric(vertical:4.0,horizontal: 6),
                                              child: Text(menuModel!.categories[i].name,
                                                  style: TextStyle(fontSize: 12,color: category == menuModel!.categories[i].id?CustomColors.MainColor:CustomColors.white,fontWeight: FontWeight.w500)),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                              ),
                              SizedBox(height: 16,),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal:16.0),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: (){
                                          setState(() {
                                            category = 0;
                                            color = null;
                                            shape = null;
                                            all = false;
                                          });
                                        },
                                        child: Container(
                                          height: 36,
                                          decoration: BoxDecoration(
                                            border: Border.all(color: Colors.white,width: 1),
                                            borderRadius: BorderRadius.circular(30)
                                          ),
                                          child: Align(
                                              alignment: Alignment.center,
                                              child: Text('Clear Filters',style: TextStyle(color: Colors.white),)),
                                        ),
                                      ),
                                    ),
                                    Padding(padding: EdgeInsets.only(left: 5,right: 5)),
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: (){

                                          if(category==0&& color==null && shape ==null){
                                            if(shape ==null&& all == true){

                                              setState(() {
                                                result = true;
                                              });
                                              getResult();
                                            }else{
                                              noResult();
                                            }


                                          }else{
                                            setState(() {
                                              result = true;
                                            });
                                            getResult();
                                            final validator = Provider.of<ValidatorProvider>(context, listen: false);
                                            validator.searchValidator = true;
                                          }

                                        },
                                        child: Container(
                                          height: 36,
                                          decoration: BoxDecoration(
                                            border: Border.all(color: Colors.white,width: 1),
                                            borderRadius: BorderRadius.circular(30),
                                            color: CustomColors.white
                                          ),
                                          child: Align(
                                              alignment: Alignment.center,
                                              child: Text('SEE RESULTS',style: TextStyle(color: CustomColors.MainColor),)),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              Divider(
                                color: CustomColors.white,
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 5,horizontal: 20),
                                child: Text("Last Viewed",
                                  style: TextStyle(fontWeight: FontWeight.bold , fontSize: 20,color: Colors.white),),
                              ),
                              SizedBox(height: 10,),
                              //most selling list view
                              SizedBox(
                                height: 200,
                                child: ListView.builder(
                                  itemCount: menuModel!.products.length,//null check operator used on a null value
                                  physics: BouncingScrollPhysics(),
                                  scrollDirection: Axis.horizontal,
                                  itemBuilder: (context,index){
                                    if(uShape!=null){
                                      if(menuModel!.products[index].shapes.contains(uShape)){
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 4.0),
                                          child: GestureDetector(
                                            onTap: (){

                                              Navigator.push(context,PageRouteBuilder(

                                                pageBuilder: (c, a1, a2) => MenuItemScreen(product:menuModel!.products[index],menuModel: menuModel,),
                                                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                                  return FadeTransition(
                                                    opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                                    child: child,
                                                  );
                                                },
                                                transitionDuration: Duration(milliseconds: 300),
                                              ));

                                            },
                                            child: Container(
                                              width: 132,
                                              decoration: BoxDecoration(
                                                // color: Colors.white,
                                                borderRadius: BorderRadius.circular(10),

                                                // boxShadow: [
                                                //   BoxShadow(
                                                //     color: Colors.grey.withOpacity(0.5),
                                                //     spreadRadius: 0,
                                                //     blurRadius: 2,
                                                //     offset: Offset(0, 1), // changes position of shadow
                                                //   ),
                                                // ],
                                              ),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                children: [
                                                  Expanded(
                                                    child: Container(

                                                      child: Stack(
                                                        children: [
                                                          ClipRRect(
                                                            borderRadius: BorderRadius.circular(10),
                                                            child: Container(
                                                                width: 124,
                                                                height: 160,
                                                                child: Image.asset(menuModel!.products[index].images[0],fit: BoxFit.fill,)),
                                                          ),
                                                          Positioned(
                                                            bottom: 20,
                                                            left: 52,
                                                            child: GestureDetector(
                                                              onTap: (){
                                                                if(userProvider.user!=null){
                                                                  if(cartModel!=null){
                                                                    if(cartModel!.products.contains(menuModel!.products[index].id)){
                                                                      _success();
                                                                    }else{
                                                                      cartModel!.products.add(menuModel!.products[index].id);
                                                                      cartModel!.quantity.add(1);
                                                                      if(userProvider.user!.size!=null){
                                                                        cartModel!.sizes.add(userProvider.user!.size!);
                                                                      }else{
                                                                        cartModel!.sizes.add('XS');
                                                                      }
                                                                      serviceController.saveCardToSharedPref(cartModelToJson(cartModel!));
                                                                      _success();
                                                                    }
                                                                  }else{
                                                                    if(userProvider.user!.size!=null){
                                                                      cartModel = CartModel(products: [menuModel!.products[index].id],quantity: [1],sizes: [userProvider.user!.size!], orderStatus: "pending");
                                                                    }else{
                                                                      cartModel = CartModel(products: [menuModel!.products[index].id],quantity: [1],sizes: ['XS'], orderStatus: "pending");
                                                                    }
                                                                    serviceController.saveCardToSharedPref(cartModelToJson(cartModel!));
                                                                    _success();
                                                                  }}else{
                                                                  Navigator.pushReplacement(context,PageRouteBuilder(

                                                                    pageBuilder: (c, a1, a2) => WelcomeScreen(),
                                                                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                                                      return FadeTransition(
                                                                        opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                                                        child: child,
                                                                      );
                                                                    },
                                                                    transitionDuration: Duration(milliseconds: 500),
                                                                  ));
                                                                }
                                                              },
                                                              child: Container(
                                                                height: 24,
                                                                width: 24,
                                                                decoration: BoxDecoration(
                                                                    borderRadius: BorderRadius.circular(12),
                                                                    color: CustomColors.MainColor,
                                                                    border: Border.all(color: CustomColors.white)
                                                                ),
                                                                alignment: Alignment.center,
                                                                child: const Icon(Icons.add,color: CustomColors.white,size: 16,),
                                                              ),
                                                            ),
                                                          ),

                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      mainAxisAlignment: MainAxisAlignment.start,

                                                      children: [
                                                        Container(child: Text(menuModel!.products[index].title,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500,color: CustomColors.white)),),
                                                        // SizedBox(height: 4,),
                                                        // Container(child: Text(menuModel!.products[index].dimensions.toString(),style: TextStyle(fontSize: 10,fontWeight: FontWeight.w600,color: CustomColors.MainColor,)),),
                                                      ],
                                                    ),
                                                  ),
                                                ],),
                                            ),
                                          ),
                                        );
                                      }else{
                                        return SizedBox();
                                      }
                                    }else{
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 4.0),
                                        child: GestureDetector(
                                          onTap: (){

                                            Navigator.push(context,PageRouteBuilder(

                                              pageBuilder: (c, a1, a2) => MenuItemScreen(product:menuModel!.products[index],menuModel: menuModel,),
                                              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                                return FadeTransition(
                                                  opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                                  child: child,
                                                );
                                              },
                                              transitionDuration: Duration(milliseconds: 300),
                                            ));

                                          },
                                          child: Container(
                                            width: 132,
                                            decoration: BoxDecoration(
                                              // color: Colors.white,
                                              borderRadius: BorderRadius.circular(10),

                                              // boxShadow: [
                                              //   BoxShadow(
                                              //     color: Colors.grey.withOpacity(0.5),
                                              //     spreadRadius: 0,
                                              //     blurRadius: 2,
                                              //     offset: Offset(0, 1), // changes position of shadow
                                              //   ),
                                              // ],
                                            ),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.center,
                                              children: [
                                                Expanded(
                                                  child: Container(

                                                    child: Stack(
                                                      children: [
                                                        ClipRRect(
                                                          borderRadius: BorderRadius.circular(10),
                                                          child: Container(
                                                              width: 124,
                                                              height: 160,
                                                              child: Image.asset(menuModel!.products[index].images[0],fit: BoxFit.fill,)),
                                                        ),
                                                        Positioned(
                                                          bottom: 20,
                                                          left: 52,
                                                          child: GestureDetector(
                                                            onTap: (){
                                                              if(userProvider.user!=null){
                                                                if(cartModel!=null){
                                                                  if(cartModel!.products.contains(menuModel!.products[index].id)){
                                                                    _success();
                                                                  }else{
                                                                    cartModel!.products.add(menuModel!.products[index].id);
                                                                    cartModel!.quantity.add(1);
                                                                    if(userProvider.user!.size!=null){
                                                                      cartModel!.sizes.add(userProvider.user!.size!);
                                                                    }else{
                                                                      cartModel!.sizes.add('XS');
                                                                    }
                                                                    serviceController.saveCardToSharedPref(cartModelToJson(cartModel!));
                                                                    _success();
                                                                  }
                                                                }else{
                                                                  if(userProvider.user!.size!=null){
                                                                    cartModel = CartModel(products: [menuModel!.products[index].id],quantity: [1],sizes: [userProvider.user!.size!], orderStatus: "pending");
                                                                  }else{
                                                                    cartModel = CartModel(products: [menuModel!.products[index].id],quantity: [1],sizes: ['XS'], orderStatus: "pending");
                                                                  }
                                                                  serviceController.saveCardToSharedPref(cartModelToJson(cartModel!));
                                                                  _success();
                                                                }}else{
                                                                Navigator.pushReplacement(context,PageRouteBuilder(

                                                                  pageBuilder: (c, a1, a2) => WelcomeScreen(),
                                                                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                                                    return FadeTransition(
                                                                      opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                                                      child: child,
                                                                    );
                                                                  },
                                                                  transitionDuration: Duration(milliseconds: 500),
                                                                ));
                                                              }
                                                            },
                                                            child: Container(
                                                              height: 24,
                                                              width: 24,
                                                              decoration: BoxDecoration(
                                                                  borderRadius: BorderRadius.circular(12),
                                                                  color: CustomColors.MainColor,
                                                                  border: Border.all(color: CustomColors.white)
                                                              ),
                                                              alignment: Alignment.center,
                                                              child: const Icon(Icons.add,color: CustomColors.white,size: 16,),
                                                            ),
                                                          ),
                                                        ),

                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                Padding(
                                                  padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    mainAxisAlignment: MainAxisAlignment.start,

                                                    children: [
                                                      Container(child: Text(menuModel!.products[index].title,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500,color: CustomColors.white)),),
                                                      // SizedBox(height: 4,),
                                                      // Container(child: Text(menuModel!.products[index].dimensions.toString(),style: TextStyle(fontSize: 10,fontWeight: FontWeight.w600,color: CustomColors.MainColor,)),),
                                                    ],
                                                  ),
                                                ),
                                              ],),
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ),

                            ],
                          ),
                        )
                      )
                    :
                  filterProduct.isEmpty?Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Container(
                        child:Text(
                          'No Item matches',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          ),
                        )
                    ),
                  ):
                  GridView(
                    padding: EdgeInsets.fromLTRB(8, 2, 8, 16),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 5.0,
                        mainAxisSpacing: 5.0,
                        childAspectRatio: 0.7

                    ),
                    children: [
                      for(int index=0;index<menuModel!.products.length;index++)
                        if(filterProduct.contains(menuModel!.products[index].id))
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: GestureDetector(
                              onTap: (){

                                Navigator.push(context,PageRouteBuilder(

                                  pageBuilder: (c, a1, a2) => MenuItemScreen(product:menuModel!.products[index],menuModel: menuModel,),
                                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                    return FadeTransition(
                                      opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                      child: child,
                                    );
                                  },
                                  transitionDuration: Duration(milliseconds: 300),
                                ));

                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  // color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),

                                  // boxShadow: [
                                  //   BoxShadow(
                                  //     color: Colors.grey.withOpacity(0.5),
                                  //     spreadRadius: 0,
                                  //     blurRadius: 2,
                                  //     offset: Offset(0, 1), // changes position of shadow
                                  //   ),
                                  // ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Container(

                                        child: Stack(
                                          children: [
                                            ClipRRect(
                                              borderRadius: BorderRadius.circular(10),
                                              child: Container(
                                                  height: MediaQuery.of(context).size.width,
                                                  width: MediaQuery.of(context).size.width/2,
                                                  child: Image.asset(menuModel!.products[index].images[0],fit: BoxFit.fill,)),
                                            ),
                                            Positioned(
                                              bottom: 20,
                                              left: MediaQuery.of(context).size.width/5,
                                              child: GestureDetector(
                                                onTap: (){
                                                  if(userProvider.user!=null){

                                                    if(cartModel!=null){
                                                    if(cartModel!.products.contains(menuModel!.products[index].id)){
                                                      _success();
                                                    }else{
                                                      cartModel!.products.add(menuModel!.products[index].id);
                                                      cartModel!.quantity.add(1);
                                                      if(userProvider.user!.size!=null){
                                                        cartModel!.sizes.add(userProvider.user!.size!);
                                                      }else{
                                                        cartModel!.sizes.add('XS');
                                                      }
                                                      serviceController.saveCardToSharedPref(cartModelToJson(cartModel!));
                                                      _success();
                                                    }
                                                  }else{
                                                      if(userProvider.user!.size!=null){
                                                        cartModel = CartModel(products: [menuModel!.products[index].id],quantity: [1],sizes: [userProvider.user!.size!], orderStatus: "pending");
                                                      }else{
                                                        cartModel = CartModel(products: [menuModel!.products[index].id],quantity: [1],sizes: ['XS'], orderStatus: "pending");
                                                      }
                                                      serviceController.saveCardToSharedPref(cartModelToJson(cartModel!));
                                                    _success();
                                                  }
                                                  }else{
                                                    Navigator.pushReplacement(context,PageRouteBuilder(

                                                      pageBuilder: (c, a1, a2) => WelcomeScreen(),
                                                      transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                                        return FadeTransition(
                                                          opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                                          child: child,
                                                        );
                                                      },
                                                      transitionDuration: Duration(milliseconds: 500),
                                                    ));
                                                  }

                                                },
                                                child: Container(
                                                  height: 24,
                                                  width: 24,
                                                  decoration: BoxDecoration(
                                                      borderRadius: BorderRadius.circular(12),
                                                      color: CustomColors.MainColor,
                                                      border: Border.all(color: CustomColors.white)
                                                  ),
                                                  alignment: Alignment.center,
                                                  child: const Icon(Icons.add,color: CustomColors.white,size: 16,),
                                                ),
                                              ),
                                            ),

                                          ],
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisAlignment: MainAxisAlignment.start,

                                        children: [
                                          Container(child: Text(menuModel!.products[index].title,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500,color: CustomColors.white)),),
                                          // SizedBox(height: 4,),
                                          // Container(child: Text(menuModel!.products[index].dimensions.toString(),style: TextStyle(fontSize: 10,fontWeight: FontWeight.w600,color: CustomColors.MainColor,)),),
                                        ],
                                      ),
                                    ),
                                  ],),
                              ),
                            ),
                          )
                    ],
                  )
                    : searchProduct.isEmpty?Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Container(
                        child:Text(
                          'No Item matches',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          ),
                        )
                  ),
                    ):
                  GridView(
                    padding: EdgeInsets.fromLTRB(8, 2, 8, 16),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 5.0,
                        mainAxisSpacing: 5.0,
                        childAspectRatio: 0.7

                    ),
                    children: [
                      for(int index=0;index<menuModel!.products.length;index++)
                        if(searchProduct.contains(menuModel!.products[index].id))
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: GestureDetector(
                              onTap: (){

                                Navigator.push(context,PageRouteBuilder(

                                  pageBuilder: (c, a1, a2) => MenuItemScreen(product:menuModel!.products[index],menuModel: menuModel,),
                                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                    return FadeTransition(
                                      opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                      child: child,
                                    );
                                  },
                                  transitionDuration: Duration(milliseconds: 300),
                                ));

                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  // color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),

                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Stack(
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(10),
                                            child: Container(
                                                height: MediaQuery.of(context).size.width,
                                                width: MediaQuery.of(context).size.width/2,
                                                child: Image.asset(menuModel!.products[index].images[0],fit: BoxFit.fill,)),
                                          ),
                                          Positioned(
                                            bottom: 20,
                                            left: MediaQuery.of(context).size.width/5,
                                            child: GestureDetector(
                                              onTap: (){
                                                if(userProvider.user!=null){
                                                if(cartModel!=null){
                                                  if(cartModel!.products.contains(menuModel!.products[index].id)){
                                                    _success();
                                                  }else{
                                                    cartModel!.products.add(menuModel!.products[index].id);
                                                    cartModel!.quantity.add(1);
                                                    if(userProvider.user!.size!=null){
                                                      cartModel!.sizes.add(userProvider.user!.size!);
                                                    }else{
                                                      cartModel!.sizes.add('XS');
                                                    }
                                                    serviceController.saveCardToSharedPref(cartModelToJson(cartModel!));
                                                    _success();
                                                  }
                                                }else{
                                                  if(userProvider.user!.size!=null){
                                                    cartModel = CartModel(products: [menuModel!.products[index].id],quantity: [1],sizes: [userProvider.user!.size!], orderStatus: "pending");
                                                  }else{
                                                    cartModel = CartModel(products: [menuModel!.products[index].id],quantity: [1],sizes: ['XS'], orderStatus: "pending");
                                                  }
                                                  serviceController.saveCardToSharedPref(cartModelToJson(cartModel!));
                                                  _success();
                                                }}else{
                                                  Navigator.pushReplacement(context,PageRouteBuilder(

                                                    pageBuilder: (c, a1, a2) => WelcomeScreen(),
                                                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                                      return FadeTransition(
                                                        opacity: animation.drive(Tween(begin: 0.1, end: 1.0)),
                                                        child: child,
                                                      );
                                                    },
                                                    transitionDuration: Duration(milliseconds: 500),
                                                  ));
                                                }

                                              },
                                              child: Container(
                                                height: 24,
                                                width: 24,
                                                decoration: BoxDecoration(
                                                    borderRadius: BorderRadius.circular(12),
                                                    color: CustomColors.MainColor,
                                                    border: Border.all(color: CustomColors.white)
                                                ),
                                                alignment: Alignment.center,
                                                child: const Icon(Icons.add,color: CustomColors.white,size: 16,),
                                              ),
                                            ),
                                          ),

                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4,horizontal: 8.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisAlignment: MainAxisAlignment.start,

                                        children: [
                                          Container(child: Text(menuModel!.products[index].title,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500,color: CustomColors.white)),),
                                          // SizedBox(height: 4,),
                                          // Container(child: Text(menuModel!.products[index].dimensions.toString(),style: TextStyle(fontSize: 10,fontWeight: FontWeight.w600,color: CustomColors.MainColor,)),),
                                        ],
                                      ),
                                    ),
                                  ],),
                              ),
                            ),
                          )
                    ],
                  )
                  ,
                ),
                // CustomButton(
                //   text: 'See Result',
                //   onPressed: (){
                //     setState(() {
                //       result = true;
                //     });
                //   },
                // )
              ],
            ),
          ),
        ),
      ),
    );
  }

  // void _onAlertPress() async {
  //   showDialog(
  //       context: context,
  //       builder: (BuildContext context) {
  //         return Container(
  //           height: 240,
  //           child: Column(
  //             children: [
  //               Container(
  //                 decoration: BoxDecoration(
  //                   border: Border.all(
  //                     color: CustomColors.MainColor
  //                   ),
  //                 ),
  //                 child: Row(
  //                   children: <Widget>[
  //                     Container(
  //                       height: 24,
  //                       width: 24,
  //                       child: Image.asset('assets/checkout_icons/gallery_icon.png'),
  //                     ),
  //                     Text('Gallery'),
  //                   ],
  //                 ),
  //               ),
  //             ],
  //           ),
  //         );
  //       });
  // }
  void showTutorialsDialog(BuildContext context) {
    showGeneralDialog(
      barrierLabel: "Barrier",
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.05),
      transitionDuration: Duration(milliseconds: 200),
      context: context,
      pageBuilder: (_, __, ___) {
        return CameraWidgetPopup(pickGalleryImage: pickGalleryImage,pickImage: pickImage,);
      },
    ).then((data){
      if(data==true){

      }
      // then will return value when the loginScreen's pop is called.
      // _displaySnackBar(context,data);
    });
  }

  void _success() {
    Fluttertoast.showToast(
        msg: "Item added to cart successfully",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.CENTER,
        timeInSecForIosWeb: 1,
        backgroundColor: CustomColors.MainColor,
        textColor: Colors.white,
        fontSize: 14.0
    );
  }

  Future<void> _analyzeColors(CroppedFile? pickedFile) async {
    // PickedFile? pickedFile =
    // await ImagePicker().getImage(source: ImageSource.camera);
    _selectedColor = null;
    if (pickedFile != null) {
      Uint8List bytes = await pickedFile.readAsBytes();
      ui.Image image = await loadImage(bytes);

      int width = image.width;
      int height = image.height;
      int centerX = width ~/ 2;
      int centerY = height ~/ 2;

      int startX = centerX - (width ~/ 6);
      int startY = 0;
      int endX = centerX + (width ~/ 6);
      int endY = height;

      List<Point<int>> points =
      _generateRandomPoints(startX, startY, endX, endY, 150);
      for (Point<int> point in points) {
        Color color = await getColorAtPixel(image, point);
        _colors.add(color);
      }

      Map<String, List<Color>> groups =
      groupBy(_colors, (color) => color.toString());
      List<List<Color>> sortedGroups = groups.values.toList()
        ..sort((a, b) => b.length.compareTo(a.length));
      List<Color> mostRepeatedColors = sortedGroups.first;
      print(mostRepeatedColors);
      _color = getColorName(mostRepeatedColors[0]);
      _selectedColor = mostRepeatedColors[0];
      getProduct();
    }
  }

  Future<void> _analyzeColorsHeight(CroppedFile? pickedFile) async {
    // PickedFile? pickedFile =
    // await ImagePicker().getImage(source: ImageSource.camera);
    _selectedColor = null;
    if (pickedFile != null) {
      Uint8List bytes = await pickedFile.readAsBytes();
      ui.Image image = await loadImage(bytes);

      int width = image.width;
      int height = image.height;
      int centerX = width ~/ 2;
      int centerY = height ~/ 2;

      int startX = centerX - (width ~/ 6);
      int startY = centerY - (height ~/ 6);
      int endX = centerX + (width ~/ 6);
      int endY = centerY + (height ~/ 6);

      List<Point<int>> points =
      _generateRandomPoints(startX, startY, endX, endY, 100);
      for (Point<int> point in points) {
        Color color = await getColorAtPixel(image, point);
        _colors.add(color);
      }

      Map<String, List<Color>> groups =
      groupBy(_colors, (color) => color.toString());
      List<List<Color>> sortedGroups = groups.values.toList()
        ..sort((a, b) => b.length.compareTo(a.length));
      List<Color> mostRepeatedColors = sortedGroups.first;
      print(mostRepeatedColors);
      _color = getColorName(mostRepeatedColors[0]);
      _selectedColor = mostRepeatedColors[0];
      getProduct();
    }
  }

  List<Point<int>> _generateRandomPoints(
      int startX, int startY, int endX, int endY, int count) {
    math.Random random = math.Random();
    List<Point<int>> points = [];
    for (int i = 0; i < count; i++) {
      int x = startX + random.nextInt(endX - startX);
      int y = startY + random.nextInt(endY - startY);
      points.add(Point(x, y));
    }
    return points;
  }

  Future<ui.Image> loadImage(Uint8List bytes) async {
    ui.Codec codec = await ui.instantiateImageCodec(bytes);
    ui.FrameInfo frameInfo = await codec.getNextFrame();
    return frameInfo.image;
  }

  getColorVal(String color){
    if(color == "Red"){
      return Colors.red;
    }else if(color == "Green"){
      return Colors.green;
    }else if(color == "Ivory"){
      return Colors.white;
    }else if(color == "White"){
      return Colors.white;
    }else if(color == "Black"){
      return Colors.black;
    }else if(color == "Kashmiri"){
      return Colors.redAccent;
    }else if(color == "White"){
      return Colors.white;
    }else if(color == "Blue"){
      return Colors.blue;
    }else if(color == "Mint Green"){
      return Colors.greenAccent;
    }else if(color == "Purple"){
      return Colors.purple;
    }else if(color == "Pink"){
      return Colors.pinkAccent;
    }else if(color == "Orange"){
      return Colors.orange;
    }else if(color == "Jeans"){
      return HexColor("#b8e2f2");
    }else if(color == "Brown"){
      return Colors.brown;
    }else if(color == "Olive"){
      return HexColor("#808000");
    }else if(color == "Coffee"){
      return HexColor("#6F4E37");
    }else if(color == "Beige"){
      return HexColor("#F5F5DC");
    }else if(color == "Baby blue"){
      return HexColor("#88e2f2");
    }else if(color == "Burgundy"){
      return HexColor("#800020");
    }else if(color == "Grey"){
      return Colors.grey;
    }

  }

  Color? getColorValComp(String color){
    if(color == "Red"){
      return Colors.red;
    }else if(color == "Green"){
      return Colors.green;
    }else if(color == "Ivory"){
      return Colors.white;
    }else if(color == "White"){
      return Colors.white;
    }else if(color == "Black"){
      return Colors.black;
    }else if(color == "Kashmiri"){
      return Colors.redAccent;
    }else if(color == "White"){
      return Colors.white;
    }else if(color == "Blue"){
      return Colors.blue;
    }else if(color == "Mint Green"){
      return Colors.greenAccent;
    }else if(color == "Purple"){
      return Colors.purple;
    }else if(color == "Pink"){
      return Colors.pinkAccent;
    }else if(color == "Orange"){
      return Colors.orange;
    }else if(color == "Jeans"){
      return HexColor("#b8e2f2");
    }else if(color == "Brown"){
      return Colors.brown;
    }else if(color == "Olive"){
      return HexColor("#808000");
    }else if(color == "Coffee"){
      return HexColor("#6F4E37");
    }else if(color == "Beige"){
      return HexColor("#FFDEAD");
    }else if(color == "Baby blue"){
      return HexColor("#88e2f2");
    }else if(color == "Burgundy"){
      return HexColor("#800020");
    }else if(color == "Grey"){
      return Colors.grey;
    }

  }

  double checkColor(Color color1,Color color2){
    double a = sqrt(pow(color2.red-color1.red,2)+pow(color2.green-color1.green,2)+pow(color2.blue-color1.blue,2));
    return a;
  }

  Future<Color> getColorAtPixel(ui.Image image, Point<int> point) async {
    ByteData? byteData =
    await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (byteData == null) {
      return Colors.transparent;
    }
    int width = image.width;
    int height = image.height;
    int pixelIndex = (point.y * width + point.x) * 4;
    int r = byteData.getUint8(pixelIndex);
    int g = byteData.getUint8(pixelIndex + 1);
    int b = byteData.getUint8(pixelIndex + 2);
    return Color.fromRGBO(r, g, b, 1);
  }

  String getColorName(Color hexCode) {
    String colorName = ColorNames.guess(hexCode);
    print(colorName);
    color = colorName;
    return colorName ?? "Unknown";
  }

  void noResult() {
    Fluttertoast.showToast(
        msg: "You need to select something",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.CENTER,
        timeInSecForIosWeb: 1,
        backgroundColor: CustomColors.MainColor,
        textColor: Colors.white,
        fontSize: 14.0
    );
  }

}
