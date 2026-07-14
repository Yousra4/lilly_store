import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

/// Image classification using [Interpreter], matching legacy `package:tflite`
/// `runModelOnImage` output shape: `{index, label, confidence}`.
class TfliteImageClassifier {
  TfliteImageClassifier._(this._interpreter, this._labels);

  final Interpreter _interpreter;
  final List<String> _labels;

  static Future<TfliteImageClassifier> load(
    String modelAsset,
    String labelsAsset,
  ) async {
    final interpreter = await Interpreter.fromAsset(modelAsset);
    final raw = await rootBundle.loadString(labelsAsset);
    final labels = raw
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    return TfliteImageClassifier._(interpreter, labels);
  }

  void close() => _interpreter.close();

  List<Map<String, dynamic>> classifyFile(
    File file, {
    int numResults = 10,
    double threshold = 0.5,
    double imageMean = 127.5,
    double imageStd = 127.5,
  }) {
    final bytes = file.readAsBytesSync();
    final image = img.decodeImage(bytes);
    if (image == null) return [];

    final inputTensor = _interpreter.getInputTensor(0);
    if (inputTensor.type != TensorType.float32) {
      throw UnsupportedError(
        'Only float32 input models are supported (got ${inputTensor.type}).',
      );
    }

    final shape = inputTensor.shape;
    late int h;
    late int w;
    var nhwc = true;
    if (shape.length == 4) {
      if (shape[3] == 3) {
        h = shape[1];
        w = shape[2];
        nhwc = true;
      } else if (shape[1] == 3) {
        h = shape[2];
        w = shape[3];
        nhwc = false;
      } else {
        throw StateError('Unsupported input shape: $shape');
      }
    } else {
      throw StateError('Unsupported input rank: ${shape.length}');
    }

    final resized = img.copyResize(
      image,
      width: w,
      height: h,
      interpolation: img.Interpolation.linear,
    );

    final input = _buildInputNhwc(
      resized,
      h,
      w,
      nhwc,
      imageMean,
      imageStd,
    );

    final outTensor = _interpreter.getOutputTensor(0);
    if (outTensor.type != TensorType.float32) {
      throw UnsupportedError('Only float32 output is supported.');
    }
    final outSize = outTensor.shape.reduce((a, b) => a * b);
    final output = Float32List(outSize);

    _interpreter.run(input, output);

    var scores = List<double>.generate(outSize, (i) => output[i]);
    if (!_looksLikeProbabilities(scores)) {
      scores = _softmax(scores);
    }

    final ranked = scores
        .asMap()
        .entries
        .where((e) => e.value >= threshold)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final out = <Map<String, dynamic>>[];
    for (final e in ranked.take(numResults)) {
      final idx = e.key;
      if (idx >= _labels.length) continue;
      out.add({
        'index': idx,
        'label': _labels[idx],
        'confidence': e.value,
      });
    }
    return out;
  }

  List<List<List<List<double>>>> _buildInputNhwc(
    img.Image resized,
    int h,
    int w,
    bool nhwc,
    double imageMean,
    double imageStd,
  ) {
    if (nhwc) {
      final plane = List.generate(
        h,
        (y) => List.generate(
          w,
          (x) {
            final p = resized.getPixel(x, y);
            return [
              (img.getRed(p) - imageMean) / imageStd,
              (img.getGreen(p) - imageMean) / imageStd,
              (img.getBlue(p) - imageMean) / imageStd,
            ];
          },
        ),
      );
      return [plane];
    }
    final c0 = List.generate(
      h,
      (y) => List.generate(w, (x) {
        final p = resized.getPixel(x, y);
        return (img.getRed(p) - imageMean) / imageStd;
      }),
    );
    final c1 = List.generate(
      h,
      (y) => List.generate(w, (x) {
        final p = resized.getPixel(x, y);
        return (img.getGreen(p) - imageMean) / imageStd;
      }),
    );
    final c2 = List.generate(
      h,
      (y) => List.generate(w, (x) {
        final p = resized.getPixel(x, y);
        return (img.getBlue(p) - imageMean) / imageStd;
      }),
    );
    return [
      [c0, c1, c2],
    ];
  }

  bool _looksLikeProbabilities(List<double> s) {
    if (s.isEmpty) return false;
    final sum = s.fold<double>(0, (a, b) => a + b);
    return s.every((v) => v >= 0 && v <= 1.0) && (sum - 1.0).abs() < 0.02;
  }

  List<double> _softmax(List<double> x) {
    if (x.isEmpty) return x;
    final max = x.reduce(math.max);
    final ex = x.map((v) => math.exp(v - max)).toList();
    final sum = ex.fold(0.0, (a, b) => a + b);
    if (sum == 0) return x;
    return ex.map((e) => e / sum).toList();
  }
}
