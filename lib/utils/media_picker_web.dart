// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:async';

Future<String?> pickMediaAsBase64({required bool isVideo}) async {
  final completer = Completer<String?>();
  final input = html.FileUploadInputElement()
    ..accept = isVideo ? 'video/*' : 'image/*';
  input.onChange.listen((_) {
    final file = input.files?.first;
    if (file == null) { completer.complete(null); return; }
    final reader = html.FileReader();
    reader.readAsDataUrl(file);
    reader.onLoadEnd.listen((_) => completer.complete(reader.result as String?));
  });
  input.click();
  return completer.future;
}
