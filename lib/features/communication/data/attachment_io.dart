import 'dart:io';
import 'dart:typed_data';

import 'package:url_launcher/url_launcher.dart';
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
  if (path == null || path.isEmpty) {
    throw StateError('Video file path is not available.');
  }
  return VideoPlayerController.file(File(path));
}

Future<bool> openAttachmentFile({
  String? path,
  Uint8List? bytes,
  required String name,
  required String mimeType,
}) async {
  if (path == null || path.isEmpty) return false;
  try {
    return await launchUrl(
      Uri.file(path),
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {
    return false;
  }
}
