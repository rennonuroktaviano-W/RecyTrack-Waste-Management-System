import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// Foto JPEG yang sudah dikecilkan. Null jika dibatalkan.
Future<Uint8List?> takePhoto() async {
  final file = await ImagePicker().pickImage(
    source: ImageSource.camera,
    maxWidth: 1280,
    maxHeight: 1280,
    imageQuality: 75,
  );
  return file?.readAsBytes();
}
