import 'dart:developer';
import 'dart:isolate';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as image_lib;

import 'isolate_inference.dart';

// todo-02-service-01: create a ImageClassificationService class
class ImageClassificationService {
  // todo-02-service-02: setup the static variable
  final modelPath = 'assets/mobilenet.tflite';
  final labelsPath = 'assets/labels.txt';

  // todo-02-service-03: setup the variable
  late final Interpreter interpreter;
  late final List<String> labels;
  late Tensor inputTensor;
  late Tensor outputTensor;
  late final IsolateInference isolateInference;

  // todo-02-service-04: load model
  Future<void> _loadModel() async {
    final options = InterpreterOptions()
      ..useNnApiForAndroid = true
      ..useMetalDelegateForIOS = true;

    // Load model from assets
    interpreter = await Interpreter.fromAsset(modelPath, options: options);
    // Get tensor input shape [1, 224, 224, 3]
    inputTensor = interpreter.getInputTensors().first;
    // Get tensor output shape [1, 1001]
    outputTensor = interpreter.getOutputTensors().first;

    log('Interpreter loaded successfully');
  }

  // todo-02-service-05: load labels from assets
  Future<void> _loadLabels() async {
    final labelTxt = await rootBundle.loadString(labelsPath);
    labels = labelTxt.split('\n');
  }

  // todo-02-service-06: run init function
  Future<void> initHelper() async {
    await _loadLabels();
    await _loadModel();
    // todo-03-isolate-10: define a Isolate inference
    isolateInference = IsolateInference();
    await isolateInference.start();
  }

  // todo-03-isolate-11: inference camera frame
  Future<Map<String, double>> inferenceCameraFrame(
    CameraImage cameraImage,
  ) async {
    var isolateModel = InferenceModel(
      cameraImage,
      interpreter.address,
      labels,
      inputTensor.shape,
      outputTensor.shape,
    );

    ReceivePort responsePort = ReceivePort();
    isolateInference.sendPort.send(
      isolateModel..responsePort = responsePort.sendPort,
    );
    // get inference result.
    var results = await responsePort.first;
    return results;
  }

  // Run inference for an image file (picked/cropped) on the main isolate
  // The camera stream already uses an Isolate; this synchronous path is fine for one-off runs
  Future<Map<String, double>> inferenceImageFile(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final image = image_lib.decodeImage(bytes);
    if (image == null) return {};

    // Resize to model input size
    final width = inputTensor.shape[1];
    final height = inputTensor.shape[2];
    final resized = image_lib.copyResize(image, width: width, height: height);

    // Build input tensor [1, h, w, 3]
    final imageMatrix = List.generate(
      height,
      (y) => List.generate(width, (x) {
        final pixel = resized.getPixel(x, y);
        return [pixel.r, pixel.g, pixel.b];
      }),
    );

    final input = [imageMatrix];
    final output = [List<int>.filled(outputTensor.shape[1], 0)];
    interpreter.run(input, output);
    final raw = output.first;

    // Normalize and map to labels
    final sum = raw.fold<int>(0, (a, b) => a + b);
    if (sum == 0) return {};
    final scores = raw.map((e) => e.toDouble() / sum.toDouble()).toList();
    final Map<String, double> classification = {
      for (int i = 0; i < scores.length && i < labels.length; i++)
        labels[i]: scores[i],
    };
    classification.removeWhere((key, value) => value == 0);
    return classification;
  }

  // todo-03-isolate-12: close the process from the service
  Future<void> close() async {
    await isolateInference.close();
  }
}
