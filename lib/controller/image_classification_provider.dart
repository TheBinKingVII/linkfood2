import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';
import 'package:linkfood/service/image_classification_service.dart';

// todo-04-viewmodel-01: create a viewmodel notifier
class ImageClassificationViewmodel extends ChangeNotifier {
  // todo-04-viewmodel-02: create a constructor
  final ImageClassificationService _service;
  late final Future<void> _initFuture;

  ImageClassificationViewmodel(this._service) {
    _initFuture = _service.initHelper();
  }

  // todo-04-viewmodel-03: create a state and getter to get a top three on classification item
  Map<String, num> _classifications = {};

  Map<String, num> get classifications => Map.fromEntries(
    (_classifications.entries.toList()
          ..sort((a, b) => a.value.compareTo(b.value)))
        .reversed
        .take(3),
  );

  // todo-04-viewmodel-04: run the inference process
  Future<void> runClassification(CameraImage camera) async {
    await _initFuture;
    _classifications = await _service.inferenceCameraFrame(camera);
    notifyListeners();
  }

  Future<void> runFileClassification(File imageFile) async {
    await _initFuture;
    final result = await _service.inferenceImageFile(imageFile);
    _classifications = result;
    notifyListeners();
  }

  // todo-04-viewmodel-05: close everything
  Future<void> close() async {
    await _service.close();
  }
}
