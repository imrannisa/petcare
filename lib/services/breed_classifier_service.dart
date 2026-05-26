import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class BreedPrediction {
  final String label;
  final double confidence;

  BreedPrediction({
    required this.label,
    required this.confidence,
  });
}

class BreedClassifierService {
  Interpreter? _interpreter;
  List<String> _labels = [];

  bool get isLoaded => _interpreter != null;

  Future<void> loadModel() async {
    _interpreter = await Interpreter.fromAsset(
  'assets/model/dog_breed_model.tflite',
);

    final labelsText = await rootBundle.loadString('assets/model/labels.txt');

    _labels = labelsText
        .split('\n')
        .map((label) => label.trim())
        .where((label) => label.isNotEmpty)
        .toList();

    final inputTensor = _interpreter!.getInputTensor(0);
    final outputTensor = _interpreter!.getOutputTensor(0);

    print('MODEL INPUT SHAPE: ${inputTensor.shape}');
    print('MODEL INPUT TYPE: ${inputTensor.type}');
    print('MODEL OUTPUT SHAPE: ${outputTensor.shape}');
    print('MODEL OUTPUT TYPE: ${outputTensor.type}');
    print('LABEL COUNT: ${_labels.length}');
  }

  Future<BreedPrediction> predictImage(XFile imageFile) async {
    if (_interpreter == null) {
      throw Exception('Model henüz yüklenmedi.');
    }

    final inputTensor = _interpreter!.getInputTensor(0);
    final outputTensor = _interpreter!.getOutputTensor(0);

    final inputShape = inputTensor.shape;
    final outputShape = outputTensor.shape;

    final inputHeight = inputShape[1];
    final inputWidth = inputShape[2];
    final inputChannels = inputShape[3];

    final imageBytes = await imageFile.readAsBytes();
    final originalImage = img.decodeImage(imageBytes);

    if (originalImage == null) {
      throw Exception('Fotoğraf okunamadı.');
    }

    final resizedImage = img.copyResize(
      originalImage,
      width: inputWidth,
      height: inputHeight,
    );

    dynamic input;

    if (inputTensor.type == TensorType.float32) {
      input = List.generate(
        1,
        (_) => List.generate(
          inputHeight,
          (y) => List.generate(
            inputWidth,
            (x) {
              final pixel = resizedImage.getPixel(x, y);

              final r = pixel.r.toDouble();
              final g = pixel.g.toDouble();
              final b = pixel.b.toDouble();

              if (inputChannels == 1) {
                final gray = (r + g + b) / 3.0;
                return [gray / 255.0];
              }

              return [
                r / 255.0,
                g / 255.0,
                b / 255.0,
              ];
            },
          ),
        ),
      );
    } else {
      input = List.generate(
        1,
        (_) => List.generate(
          inputHeight,
          (y) => List.generate(
            inputWidth,
            (x) {
              final pixel = resizedImage.getPixel(x, y);

              final r = pixel.r.toInt();
              final g = pixel.g.toInt();
              final b = pixel.b.toInt();

              if (inputChannels == 1) {
                final gray = ((r + g + b) / 3).round();
                return [gray];
              }

              return [r, g, b];
            },
          ),
        ),
      );
    }

    final classCount = outputShape.last;

    dynamic output;

    if (outputTensor.type == TensorType.float32) {
      output = List.generate(
        1,
        (_) => List<double>.filled(classCount, 0.0),
      );
    } else {
      output = List.generate(
        1,
        (_) => List<int>.filled(classCount, 0),
      );
    }

    _interpreter!.run(input, output);

    final scores = output[0];

    int bestIndex = 0;
    double bestScore = scores[0].toDouble();

    for (int i = 1; i < scores.length; i++) {
      final score = scores[i].toDouble();

      if (score > bestScore) {
        bestScore = score;
        bestIndex = i;
      }
    }

    final label = bestIndex < _labels.length
        ? _labels[bestIndex]
        : 'Bilinmeyen Cins';

    return BreedPrediction(
      label: label,
      confidence: bestScore * 100,
    );
  }

  void close() {
    _interpreter?.close();
  }
}