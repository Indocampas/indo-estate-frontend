import 'dart:typed_data';

// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

import 'package:video_player/video_player.dart';

VideoPlayerController createAttachmentVideoController({
  String? path,
  Uint8List? bytes,
  String? url,
  String mimeType = 'video/mp4',
}) {
  if (url != null && url.trim().isNotEmpty) {
    return VideoPlayerController.networkUrl(Uri.parse(url));
  }
  if (bytes == null || bytes.isEmpty) {
    throw StateError('Video data is not available.');
  }
  final blob = html.Blob([bytes], mimeType);
  final objectUrl = html.Url.createObjectUrlFromBlob(blob);
  return VideoPlayerController.networkUrl(Uri.parse(objectUrl));
}

Future<bool> openAttachmentFile({
  String? path,
  Uint8List? bytes,
  required String name,
  required String mimeType,
}) async {
  if (bytes == null || bytes.isEmpty) return false;
  final blob = html.Blob([bytes], mimeType);
  final url = html.Url.createObjectUrlFromBlob(blob);
  html.window.open(url, '_blank');
  return true;
}
