import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'property_draft_provider.dart';

class PhotoPickerException implements Exception {
  const PhotoPickerException(this.message);

  final String message;
}

class PhotoPickerService {
  PhotoPickerService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<CapturedPhoto?> takePhoto() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1600,
        imageQuality: 80,
      );
      if (file == null) return null;
      return CapturedPhoto(name: file.name, bytes: await file.readAsBytes());
    } on PlatformException catch (e) {
      throw PhotoPickerException(_friendly(e, usingCamera: true));
    }
  }

  Future<List<CapturedPhoto>> pickFromGallery() async {
    try {
      final files = await _picker.pickMultiImage(
        maxWidth: 1600,
        imageQuality: 80,
      );
      final photos = <CapturedPhoto>[];
      for (final f in files) {
        photos.add(CapturedPhoto(name: f.name, bytes: await f.readAsBytes()));
      }
      return photos;
    } on PlatformException catch (e) {
      throw PhotoPickerException(_friendly(e, usingCamera: false));
    }
  }

  String _friendly(PlatformException e, {required bool usingCamera}) {
    final code = e.code.toLowerCase();
    if (code.contains('denied')) {
      return usingCamera
          ? 'Camera permission is off. Allow it in your phone settings and try again.'
          : 'Photo access is off. Allow it in your phone settings and try again.';
    }
    if (code.contains('no_available_camera')) {
      return 'No camera was found on this device.';
    }
    return usingCamera
        ? 'Could not open the camera. Please try again.'
        : 'Could not open your gallery. Please try again.';
  }
}
