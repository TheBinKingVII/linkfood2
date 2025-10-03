import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:linkfood/ui/result_page.dart';
import 'package:linkfood/ui/camera_stream_page.dart';

class HomeController extends ChangeNotifier {
  final ImagePicker _picker = ImagePicker();

  XFile? _pickedImage;
  CroppedFile? _croppedImage;

  XFile? get pickedImage => _pickedImage;
  CroppedFile? get croppedImage => _croppedImage;

  File? get displayImageFile {
    if (_croppedImage != null) return File(_croppedImage!.path);
    if (_pickedImage != null) return File(_pickedImage!.path);
    return null;
  }

  Future<void> pickFromGallery() async {
    final result = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 95,
    );
    if (result != null) {
      _pickedImage = result;
      _croppedImage = null;
      notifyListeners();
    }
  }

  Future<void> pickFromCamera() async {
    final result = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 95,
    );
    if (result != null) {
      _pickedImage = result;
      _croppedImage = null;
      notifyListeners();
    }
  }

  Future<void> cropPickedImage() async {
    final path = _pickedImage?.path;
    if (path == null) return;
    final cropped = await ImageCropper().cropImage(
      sourcePath: path,
      compressQuality: 95,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop Image',
          toolbarColor: Colors.black,
          toolbarWidgetColor: Colors.white,
          hideBottomControls: false,
          lockAspectRatio: false,
        ),
        IOSUiSettings(
          title: 'Crop Image',
          aspectRatioLockDimensionSwapEnabled: true,
        ),
      ],
    );
    if (cropped != null) {
      _croppedImage = cropped;
      notifyListeners();
    }
  }

  void goToResultPage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ResultPage()),
    );
  }

  void goToCameraStreamPage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CameraStreamPage()),
    );
  }
}
