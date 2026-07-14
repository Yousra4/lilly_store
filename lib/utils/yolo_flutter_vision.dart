import 'dart:io';

import 'package:flutter_vision/flutter_vision.dart';
import 'package:image/image.dart' as img;

/// YOLO inference via [FlutterVision], replacing legacy `package:tflite`
/// `detectObjectOnImage` for YOLO-style models.
class YoloFlutterVisionRunner {
  YoloFlutterVisionRunner() : _vision = FlutterVision();

  final FlutterVision _vision;
  bool _loaded = false;

  Future<void> load({
    required String modelPath,
    required String labelsPath,
    String modelVersion = 'yolov5',
  }) async {
    await _vision.loadYoloModel(
      labels: labelsPath,
      modelPath: modelPath,
      modelVersion: modelVersion,
      numThreads: 1,
      useGpu: false,
    );
    _loaded = true;
  }

  Future<void> close() async {
    if (_loaded) {
      await _vision.closeYoloModel();
      _loaded = false;
    }
  }

  /// Detection results with `label` / `detectedClass` (from YOLO tag) and
  /// `confidenceInClass`, plus `rect` normalized [0–1] for overlay widgets.
  Future<List<Map<String, dynamic>>> detectOnImage(
    File file, {
    double confThreshold = 0.3,
    double iouThreshold = 0.45,
    double classThreshold = 0.25,
  }) async {
    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return [];

    final result = await _vision.yoloOnImage(
      bytesList: bytes,
      imageHeight: decoded.height,
      imageWidth: decoded.width,
      iouThreshold: iouThreshold,
      confThreshold: confThreshold,
      classThreshold: classThreshold,
    );

    final iw = decoded.width.toDouble();
    final ih = decoded.height.toDouble();

    final out = <Map<String, dynamic>>[];
    for (final raw in result) {
      final m = Map<String, dynamic>.from(raw as Map);
      final tag = m['tag']?.toString() ?? '';
      final box = m['box'];
      double conf = 0.85;
      Map<String, double> rect = {
        'x': 0,
        'y': 0,
        'w': 0,
        'h': 0,
      };
      if (box is List && box.length >= 4) {
        final x1 = (box[0] as num).toDouble();
        final y1 = (box[1] as num).toDouble();
        final x2 = (box[2] as num).toDouble();
        final y2 = (box[3] as num).toDouble();
        if (box.length > 4) {
          conf = (box[4] as num).toDouble().clamp(0.0, 1.0);
        }
        rect = {
          'x': (x1 / iw).clamp(0.0, 1.0),
          'y': (y1 / ih).clamp(0.0, 1.0),
          'w': ((x2 - x1) / iw).clamp(0.0, 1.0),
          'h': ((y2 - y1) / ih).clamp(0.0, 1.0),
        };
      }
      out.add({
        ...m,
        'label': tag,
        'detectedClass': tag,
        'confidenceInClass': conf,
        'rect': rect,
      });
    }
    return out;
  }
}
