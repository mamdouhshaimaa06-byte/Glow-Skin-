import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

enum PhotoSource { camera, gallery }

class PhotoPickerException implements Exception {
  const PhotoPickerException(this.code);
  final String code;
}

class PhotoPickerService {
  PhotoPickerService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// بترجع مسار الصورة، أو null لو المستخدمة لغت.
  Future<String?> pick(PhotoSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source == PhotoSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        preferredCameraDevice: CameraDevice.front,
        maxWidth: 1600,
        imageQuality: 85,
      );
      return file?.path;
    } on PlatformException catch (e) {
      throw PhotoPickerException(e.code);
    }
  }
}
