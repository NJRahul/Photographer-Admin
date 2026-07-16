import 'dart:convert';
import 'package:image_picker/image_picker.dart';

Future<String?> pickMediaAsBase64({required bool isVideo}) async {
  final picker = ImagePicker();
  final XFile? file = isVideo
      ? await picker.pickVideo(source: ImageSource.gallery)
      : await picker.pickImage(source: ImageSource.gallery);
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  final ext = file.path.toLowerCase();
  String mime;
  if (isVideo) {
    mime = ext.endsWith('.mov') ? 'video/quicktime'
         : ext.endsWith('.webm') ? 'video/webm'
         : 'video/mp4';
  } else {
    mime = ext.endsWith('.png') ? 'image/png' : 'image/jpeg';
  }
  return 'data:$mime;base64,${base64Encode(bytes)}';
}
