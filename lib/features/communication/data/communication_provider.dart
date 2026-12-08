// import 'dart:typed_data';
//
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import 'package:indo_estate/core/config/api_config.dart';
// import 'package:indo_estate/core/network/api_client.dart';
// import 'package:indo_estate/features/authentication/data/auth_repository.dart';
//
// enum AttachmentKind { image, video, pdf, document, other }
//
// class MediaAttachment {
//   const MediaAttachment({
//     required this.name,
//     required this.sizeBytes,
//     this.bytes,
//     this.path,
//   });
//
//   final String name;
//   final int sizeBytes;
//   final Uint8List? bytes;
//   final String? path;
//
//   String get extension {
//     final dot = name.lastIndexOf('.');
//     return dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
//   }
//
//   AttachmentKind get kind {
//     switch (extension) {
//       case 'jpg':
//       case 'jpeg':
//       case 'png':
//       case 'webp':
//       case 'gif':
//         return AttachmentKind.image;
//       case 'mp4':
//       case 'webm':
//       case 'mov':
//       case 'm4v':
//         return AttachmentKind.video;
//       case 'pdf':
//         return AttachmentKind.pdf;
//       case 'doc':
//       case 'docx':
//       case 'xls':
//       case 'xlsx':
//       case 'ppt':
//       case 'pptx':
//       case 'txt':
//         return AttachmentKind.document;
//       default:
//         return AttachmentKind.other;
//     }
//   }
//
//   bool get isImage => kind == AttachmentKind.image;
//
//   bool get isVideo => kind == AttachmentKind.video;
//
//   String get mimeType {
//     switch (extension) {
//       case 'jpg':
//       case 'jpeg':
//         return 'image/jpeg';
//       case 'png':
//         return 'image/png';
//       case 'webp':
//         return 'image/webp';
//       case 'gif':
//         return 'image/gif';
//       case 'mp4':
//       case 'm4v':
//         return 'video/mp4';
//       case 'webm':
//         return 'video/webm';
//       case 'mov':
//         return 'video/quicktime';
//       case 'pdf':
//         return 'application/pdf';
//       case 'txt':
//         return 'text/plain';
//       case 'doc':
//         return 'application/msword';
//       case 'docx':
//         return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
//       case 'xls':
//         return 'application/vnd.ms-excel';
//       case 'xlsx':
//         return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
//       case 'ppt':
//         return 'application/vnd.ms-powerpoint';
//       case 'pptx':
//         return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';
//       default:
//         return 'application/octet-stream';
//     }
//   }
//
//   String get sizeLabel {
//     if (sizeBytes >= 1024 * 1024) {
//       return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
//     }
//     return '${(sizeBytes / 1024).toStringAsFixed(0)} KB';
//   }
// }
//
// class EstateNotice {
//   const EstateNotice({
//     required this.id,
//     required this.title,
//     required this.message,
//     required this.audience,
//     required this.published,
//     required this.createdAt,
//     this.attachment,
//     this.attachmentUrl = '',
//     this.attachmentName = '',
//   });
//
//   final String id;
//   final String title;
//   final String message;
//   final String audience;
//   final bool published;
//   final DateTime createdAt;
//
//   final MediaAttachment? attachment;
//
//   final String attachmentUrl;
//   final String attachmentName;
//
//   bool get hasAttachment => attachment != null || attachmentUrl.isNotEmpty;
//
//   String get attachmentLabel =>
//       attachment?.name ??
//       (attachmentName.isNotEmpty ? attachmentName : 'Attachment');
//
//   factory EstateNotice.fromJson(Map<String, dynamic> json) {
//     return EstateNotice(
//       id: (json['id'] ?? '').toString(),
//       title: (json['title'] ?? '').toString(),
//       message: (json['message'] ?? '').toString(),
//       audience: (json['audience'] ?? 'All').toString(),
//       published: json['published'] == true,
//       createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
//           DateTime.now(),
//       attachmentUrl: _resolveMediaUrl((json['attachmentUrl'] ?? '').toString()),
//       attachmentName: (json['attachmentName'] ?? '').toString(),
//     );
//   }
//
//   EstateNotice copyWith({
//     String? title,
//     String? message,
//     String? audience,
//     bool? published,
//     MediaAttachment? attachment,
//     bool clearAttachment = false,
//   }) {
//     return EstateNotice(
//       id: id,
//       title: title ?? this.title,
//       message: message ?? this.message,
//       audience: audience ?? this.audience,
//       published: published ?? this.published,
//       createdAt: createdAt,
//       attachment: clearAttachment ? null : (attachment ?? this.attachment),
//       attachmentUrl: clearAttachment ? '' : attachmentUrl,
//       attachmentName: clearAttachment ? '' : attachmentName,
//     );
//   }
// }
//
// class EstateAd {
//   const EstateAd({
//     required this.id,
//     required this.title,
//     required this.description,
//     required this.imageUrl,
//     required this.targetAudience,
//     required this.active,
//     this.targetUrl = '',
//     this.mediaUrl = '',
//     this.mediaType = '',
//     this.createdAt,
//     this.media,
//   });
//
//   final String id;
//   final String title;
//   final String description;
//   final String imageUrl;
//   final String targetAudience;
//   final bool active;
//   final String targetUrl;
//   final String mediaUrl;
//   final String mediaType;
//   final DateTime? createdAt;
//   final MediaAttachment? media;
//
//   String get resolvedMediaUrl => _resolveMediaUrl(mediaUrl);
//
//   String get resolvedImageUrl => _resolveMediaUrl(imageUrl);
//
//   bool get isVideo {
//     if (media != null) return media!.isVideo;
//     if (mediaType.toUpperCase() == 'VIDEO') return true;
//     final candidate = mediaUrl.isNotEmpty ? mediaUrl : imageUrl;
//     final path =
//         Uri.tryParse(candidate)?.path.toLowerCase() ?? candidate.toLowerCase();
//     return path.endsWith('.mp4') ||
//         path.endsWith('.m4v') ||
//         path.endsWith('.webm') ||
//         path.endsWith('.mov');
//   }
//
//   factory EstateAd.fromJson(Map<String, dynamic> json) {
//     final rawMediaUrl = (json['mediaUrl'] ?? '').toString();
//     final rawImageUrl = (json['imageUrl'] ?? '').toString();
//     return EstateAd(
//       id: (json['id'] ?? '').toString(),
//       title: (json['title'] ?? '').toString(),
//       description: (json['description'] ?? '').toString(),
//       imageUrl: rawImageUrl,
//       targetAudience: (json['targetAudience'] ?? 'All').toString(),
//       active: json['active'] == true,
//       targetUrl: (json['targetUrl'] ?? '').toString(),
//       mediaUrl: rawMediaUrl,
//       mediaType: (json['mediaType'] ?? '').toString(),
//       createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()),
//     );
//   }
//
//   EstateAd copyWith({
//     String? title,
//     String? description,
//     String? imageUrl,
//     String? targetAudience,
//     bool? active,
//     String? targetUrl,
//     String? mediaUrl,
//     String? mediaType,
//     DateTime? createdAt,
//     MediaAttachment? media,
//     bool clearMedia = false,
//   }) {
//     return EstateAd(
//       id: id,
//       title: title ?? this.title,
//       description: description ?? this.description,
//       imageUrl: imageUrl ?? this.imageUrl,
//       targetAudience: targetAudience ?? this.targetAudience,
//       active: active ?? this.active,
//       targetUrl: targetUrl ?? this.targetUrl,
//       mediaUrl: mediaUrl ?? this.mediaUrl,
//       mediaType: mediaType ?? this.mediaType,
//       createdAt: createdAt ?? this.createdAt,
//       media: clearMedia ? null : (media ?? this.media),
//     );
//   }
// }
//
// String _resolveMediaUrl(String raw) {
//   final value = raw.trim();
//   if (value.isEmpty) return '';
//   final uri = Uri.tryParse(value);
//   if (uri != null && uri.hasScheme) return value;
//   return '${ApiConfig.baseUrl}${value.startsWith('/') ? value : '/$value'}';
// }
//
// class EstateAdsRepository {
//   EstateAdsRepository(this._api);
//
//   final ApiClient _api;
//
//   Future<List<EstateAd>> adminAds() async {
//     final rows = await _api.getListJson('/api/v1/admin/advertisements');
//     return rows.map(EstateAd.fromJson).toList();
//   }
//
//   Future<List<EstateAd>> activeAds(String role) async {
//     final rows = await _api.getListJson(
//         '/api/v1/advertisements?audience=${Uri.encodeQueryComponent(role)}');
//     return rows.map(EstateAd.fromJson).toList();
//   }
//
//   Future<EstateAd> save(EstateAd ad, {required bool create}) async {
//     var mediaUrl = ad.mediaUrl;
//     var mediaType = ad.mediaType;
//
//     if (ad.media != null) {
//       final bytes = ad.media!.bytes;
//       if (bytes == null || bytes.isEmpty) {
//         throw ApiException(
//             'The selected advertisement file could not be read.');
//       }
//       final upload = await _api.uploadFile(
//         '/api/v1/files',
//         bytes: bytes,
//         fileName: ad.media!.name,
//       );
//       mediaUrl = (upload['url'] ?? '').toString();
//       mediaType = ad.media!.isVideo ? 'VIDEO' : 'IMAGE';
//       if (mediaUrl.isEmpty) {
//         throw ApiException(
//             'The server did not return an advertisement file URL.');
//       }
//     } else if (mediaUrl.isEmpty && ad.imageUrl.isNotEmpty) {
//       mediaUrl = ad.imageUrl;
//       mediaType = 'IMAGE';
//     }
//
//     final payload = <String, dynamic>{
//       'title': ad.title.trim(),
//       'description': ad.description.trim(),
//       'mediaUrl': mediaUrl,
//       'mediaType': mediaType,
//       'imageUrl': ad.imageUrl,
//       'targetUrl': ad.targetUrl.trim(),
//       'targetAudience': ad.targetAudience,
//       'active': ad.active,
//     };
//
//     final saved = create
//         ? await _api.postJson('/api/v1/admin/advertisements', payload)
//         : await _api.putJson(
//             '/api/v1/admin/advertisements/${Uri.encodeComponent(ad.id)}',
//             payload);
//     return EstateAd.fromJson(saved);
//   }
//
//   Future<void> setActive(String id, bool active) async {
//     await _api.patchJson(
//       '/api/v1/admin/advertisements/${Uri.encodeComponent(id)}/active',
//       {'active': active},
//     );
//   }
//
//   Future<void> delete(String id) async {
//     await _api
//         .delete('/api/v1/admin/advertisements/${Uri.encodeComponent(id)}');
//   }
// }
//
// final estateAdsRepositoryProvider = Provider<EstateAdsRepository>(
//   (ref) => EstateAdsRepository(ref.watch(apiClientProvider)),
// );
//
// final adminEstateAdsProvider = FutureProvider<List<EstateAd>>(
//   (ref) => ref.watch(estateAdsRepositoryProvider).adminAds(),
// );
//
// final activeEstateAdsProvider = FutureProvider.family<List<EstateAd>, String>(
//   (ref, role) => ref.watch(estateAdsRepositoryProvider).activeAds(role),
// );
//
// class EstateNoticesRepository {
//   EstateNoticesRepository(this._api);
//
//   final ApiClient _api;
//
//   Future<List<EstateNotice>> adminNotices() async {
//     final rows = await _api.getListJson('/api/v1/admin/notices');
//     return rows.map(EstateNotice.fromJson).toList();
//   }
//
//   Future<List<EstateNotice>> publishedNotices(String audience) async {
//     final rows = await _api.getListJson(
//         '/api/v1/notices?audience=${Uri.encodeQueryComponent(audience)}');
//     return rows.map(EstateNotice.fromJson).toList();
//   }
//
//   Future<void> save(EstateNotice notice, {required bool create}) async {
//     var url = notice.attachmentUrl;
//     var name = notice.attachmentName;
//     final file = notice.attachment;
//     if (file != null) {
//       final bytes = file.bytes;
//       if (bytes == null || bytes.isEmpty) {
//         throw ApiException('The selected file could not be read.');
//       }
//       final upload = await _api.uploadFile('/api/v1/files',
//           bytes: bytes, fileName: file.name);
//       url = (upload['url'] ?? '').toString();
//       name = file.name;
//       if (url.isEmpty) {
//         throw ApiException('The server did not return a file URL.');
//       }
//     }
//     if (url.startsWith(ApiConfig.baseUrl)) {
//       url = url.substring(ApiConfig.baseUrl.length);
//     }
//     final payload = <String, dynamic>{
//       'title': notice.title.trim(),
//       'message': notice.message.trim(),
//       'audience': notice.audience,
//       'published': notice.published,
//       'attachmentUrl': url,
//       'attachmentName': name,
//     };
//     if (create) {
//       await _api.postJson('/api/v1/admin/notices', payload);
//     } else {
//       await _api.putJson(
//           '/api/v1/admin/notices/${Uri.encodeComponent(notice.id)}', payload);
//     }
//   }
//
//   Future<void> setPublished(String id, bool published) async {
//     await _api.patchJson(
//         '/api/v1/admin/notices/${Uri.encodeComponent(id)}/published',
//         {'published': published});
//   }
//
//   Future<void> delete(String id) async {
//     await _api.delete('/api/v1/admin/notices/${Uri.encodeComponent(id)}');
//   }
// }
//
// final estateNoticesRepositoryProvider = Provider<EstateNoticesRepository>(
//   (ref) => EstateNoticesRepository(ref.watch(apiClientProvider)),
// );
//
// final adminNoticesProvider = FutureProvider<List<EstateNotice>>(
//   (ref) => ref.watch(estateNoticesRepositoryProvider).adminNotices(),
// );
//
// final activeNoticesProvider =
//     FutureProvider.autoDispose.family<List<EstateNotice>, String>(
//   (ref, audience) =>
//       ref.watch(estateNoticesRepositoryProvider).publishedNotices(audience),
// );
//
// Future<void> saveEstateNotice(WidgetRef ref, EstateNotice notice,
//     {required bool create}) async {
//   await ref.read(estateNoticesRepositoryProvider).save(notice, create: create);
//   ref.invalidate(adminNoticesProvider);
// }
//
// Future<void> setEstateNoticePublished(
//     WidgetRef ref, String id, bool published) async {
//   await ref.read(estateNoticesRepositoryProvider).setPublished(id, published);
//   ref.invalidate(adminNoticesProvider);
// }
//
// Future<void> deleteEstateNotice(WidgetRef ref, String id) async {
//   await ref.read(estateNoticesRepositoryProvider).delete(id);
//   ref.invalidate(adminNoticesProvider);
// }

import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:indo_estate/core/config/api_config.dart';
import 'package:indo_estate/core/network/api_client.dart';
import 'package:indo_estate/features/authentication/data/auth_repository.dart';
import 'package:indo_estate/features/properties/data/nearby_listings_provider.dart'
    show buyerPositionProvider;

enum AttachmentKind { image, video, pdf, document, other }

class MediaAttachment {
  const MediaAttachment({
    required this.name,
    required this.sizeBytes,
    this.bytes,
    this.path,
  });

  final String name;
  final int sizeBytes;
  final Uint8List? bytes;
  final String? path;

  String get extension {
    final dot = name.lastIndexOf('.');
    return dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  }

  AttachmentKind get kind {
    switch (extension) {
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'webp':
      case 'gif':
        return AttachmentKind.image;
      case 'mp4':
      case 'webm':
      case 'mov':
      case 'm4v':
        return AttachmentKind.video;
      case 'pdf':
        return AttachmentKind.pdf;
      case 'doc':
      case 'docx':
      case 'xls':
      case 'xlsx':
      case 'ppt':
      case 'pptx':
      case 'txt':
        return AttachmentKind.document;
      default:
        return AttachmentKind.other;
    }
  }

  bool get isImage => kind == AttachmentKind.image;

  bool get isVideo => kind == AttachmentKind.video;

  String get mimeType {
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'gif':
        return 'image/gif';
      case 'mp4':
      case 'm4v':
        return 'video/mp4';
      case 'webm':
        return 'video/webm';
      case 'mov':
        return 'video/quicktime';
      case 'pdf':
        return 'application/pdf';
      case 'txt':
        return 'text/plain';
      case 'doc':
        return 'application/msword';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'xls':
        return 'application/vnd.ms-excel';
      case 'xlsx':
        return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      case 'ppt':
        return 'application/vnd.ms-powerpoint';
      case 'pptx':
        return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';
      default:
        return 'application/octet-stream';
    }
  }

  String get sizeLabel {
    if (sizeBytes >= 1024 * 1024) {
      return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(sizeBytes / 1024).toStringAsFixed(0)} KB';
  }
}

class EstateNotice {
  const EstateNotice({
    required this.id,
    required this.title,
    required this.message,
    required this.audience,
    required this.published,
    required this.createdAt,
    this.attachment,
    this.attachmentUrl = '',
    this.attachmentName = '',
  });

  final String id;
  final String title;
  final String message;
  final String audience;
  final bool published;
  final DateTime createdAt;

  final MediaAttachment? attachment;

  final String attachmentUrl;
  final String attachmentName;

  bool get hasAttachment => attachment != null || attachmentUrl.isNotEmpty;

  String get attachmentLabel =>
      attachment?.name ??
      (attachmentName.isNotEmpty ? attachmentName : 'Attachment');

  factory EstateNotice.fromJson(Map<String, dynamic> json) {
    return EstateNotice(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      audience: (json['audience'] ?? 'All').toString(),
      published: json['published'] == true,
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
      attachmentUrl: _resolveMediaUrl((json['attachmentUrl'] ?? '').toString()),
      attachmentName: (json['attachmentName'] ?? '').toString(),
    );
  }

  EstateNotice copyWith({
    String? title,
    String? message,
    String? audience,
    bool? published,
    MediaAttachment? attachment,
    bool clearAttachment = false,
  }) {
    return EstateNotice(
      id: id,
      title: title ?? this.title,
      message: message ?? this.message,
      audience: audience ?? this.audience,
      published: published ?? this.published,
      createdAt: createdAt,
      attachment: clearAttachment ? null : (attachment ?? this.attachment),
      attachmentUrl: clearAttachment ? '' : attachmentUrl,
      attachmentName: clearAttachment ? '' : attachmentName,
    );
  }
}

class EstateAd {
  const EstateAd({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.targetAudience,
    required this.active,
    this.targetUrl = '',
    this.mediaUrl = '',
    this.mediaType = '',
    this.createdAt,
    this.media,
    this.startAt,
    this.endAt,
    this.locationName = '',
    this.latitude,
    this.longitude,
    this.radiusKm,
  });

  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String targetAudience;
  final bool active;
  final String targetUrl;
  final String mediaUrl;
  final String mediaType;
  final DateTime? createdAt;
  final MediaAttachment? media;

  final DateTime? startAt;
  final DateTime? endAt;

  final String locationName;
  final double? latitude;
  final double? longitude;
  final double? radiusKm;

  bool get hasLocation => latitude != null && longitude != null;

  String statusAt(DateTime now) {
    if (!active) return 'Paused';
    if (endAt != null && !endAt!.isAfter(now)) return 'Expired';
    if (startAt != null && startAt!.isAfter(now)) return 'Scheduled';
    return 'Live';
  }

  String get audienceLabel => hasLocation
      ? '${locationName.isEmpty ? 'Selected area' : locationName}'
          ' (${(radiusKm ?? 25).toStringAsFixed(0)} km)'
      : 'All locations';

  String get resolvedMediaUrl => _resolveMediaUrl(mediaUrl);

  String get resolvedImageUrl => _resolveMediaUrl(imageUrl);

  bool get isVideo {
    if (media != null) return media!.isVideo;
    if (mediaType.toUpperCase() == 'VIDEO') return true;
    final candidate = mediaUrl.isNotEmpty ? mediaUrl : imageUrl;
    final path =
        Uri.tryParse(candidate)?.path.toLowerCase() ?? candidate.toLowerCase();
    return path.endsWith('.mp4') ||
        path.endsWith('.m4v') ||
        path.endsWith('.webm') ||
        path.endsWith('.mov');
  }

  factory EstateAd.fromJson(Map<String, dynamic> json) {
    final rawMediaUrl = (json['mediaUrl'] ?? '').toString();
    final rawImageUrl = (json['imageUrl'] ?? '').toString();
    return EstateAd(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      imageUrl: rawImageUrl,
      targetAudience: (json['targetAudience'] ?? 'All').toString(),
      active: json['active'] == true,
      targetUrl: (json['targetUrl'] ?? '').toString(),
      mediaUrl: rawMediaUrl,
      mediaType: (json['mediaType'] ?? '').toString(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()),
      startAt: DateTime.tryParse((json['startAt'] ?? '').toString())?.toLocal(),
      endAt: DateTime.tryParse((json['endAt'] ?? '').toString())?.toLocal(),
      locationName: (json['locationName'] ?? '').toString(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      radiusKm: (json['radiusKm'] as num?)?.toDouble(),
    );
  }

  EstateAd copyWith({
    String? title,
    String? description,
    String? imageUrl,
    String? targetAudience,
    bool? active,
    String? targetUrl,
    String? mediaUrl,
    String? mediaType,
    DateTime? createdAt,
    MediaAttachment? media,
    bool clearMedia = false,
    DateTime? startAt,
    DateTime? endAt,
    bool clearSchedule = false,
    String? locationName,
    double? latitude,
    double? longitude,
    double? radiusKm,
    bool clearLocation = false,
  }) {
    return EstateAd(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      targetAudience: targetAudience ?? this.targetAudience,
      active: active ?? this.active,
      targetUrl: targetUrl ?? this.targetUrl,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      mediaType: mediaType ?? this.mediaType,
      createdAt: createdAt ?? this.createdAt,
      media: clearMedia ? null : (media ?? this.media),
      startAt: clearSchedule ? null : (startAt ?? this.startAt),
      endAt: clearSchedule ? null : (endAt ?? this.endAt),
      locationName: clearLocation ? '' : (locationName ?? this.locationName),
      latitude: clearLocation ? null : (latitude ?? this.latitude),
      longitude: clearLocation ? null : (longitude ?? this.longitude),
      radiusKm: clearLocation ? null : (radiusKm ?? this.radiusKm),
    );
  }
}

String _resolveMediaUrl(String raw) {
  final value = raw.trim();
  if (value.isEmpty) return '';
  final uri = Uri.tryParse(value);
  if (uri != null && uri.hasScheme) return value;
  return '${ApiConfig.baseUrl}${value.startsWith('/') ? value : '/$value'}';
}

class EstateAdsRepository {
  EstateAdsRepository(this._api);

  final ApiClient _api;

  Future<List<EstateAd>> adminAds() async {
    final rows = await _api.getListJson('/api/v1/admin/advertisements');
    return rows.map(EstateAd.fromJson).toList();
  }

  Future<List<EstateAd>> activeAds(String role,
      {double? lat, double? lng}) async {
    final loc = (lat != null && lng != null) ? '&lat=$lat&lng=$lng' : '';
    final rows = await _api.getListJson(
        '/api/v1/advertisements?audience=${Uri.encodeQueryComponent(role)}$loc');
    return rows.map(EstateAd.fromJson).toList();
  }

  Future<EstateAd> save(EstateAd ad, {required bool create}) async {
    var mediaUrl = ad.mediaUrl;
    var mediaType = ad.mediaType;

    if (ad.media != null) {
      final bytes = ad.media!.bytes;
      if (bytes == null || bytes.isEmpty) {
        throw ApiException(
            'The selected advertisement file could not be read.');
      }
      final upload = await _api.uploadFile(
        '/api/v1/files',
        bytes: bytes,
        fileName: ad.media!.name,
      );
      mediaUrl = (upload['url'] ?? '').toString();
      mediaType = ad.media!.isVideo ? 'VIDEO' : 'IMAGE';
      if (mediaUrl.isEmpty) {
        throw ApiException(
            'The server did not return an advertisement file URL.');
      }
    } else if (mediaUrl.isEmpty && ad.imageUrl.isNotEmpty) {
      mediaUrl = ad.imageUrl;
      mediaType = 'IMAGE';
    }

    final payload = <String, dynamic>{
      'title': ad.title.trim(),
      'description': ad.description.trim(),
      'mediaUrl': mediaUrl,
      'mediaType': mediaType,
      'imageUrl': ad.imageUrl,
      'targetUrl': ad.targetUrl.trim(),
      'targetAudience': ad.targetAudience,
      'active': ad.active,
      'startAt': ad.startAt?.toUtc().toIso8601String(),
      'endAt': ad.endAt?.toUtc().toIso8601String(),
      'locationName': ad.hasLocation ? ad.locationName.trim() : null,
      'latitude': ad.latitude,
      'longitude': ad.longitude,
      'radiusKm': ad.hasLocation ? (ad.radiusKm ?? 25.0) : null,
    };

    final saved = create
        ? await _api.postJson('/api/v1/admin/advertisements', payload)
        : await _api.putJson(
            '/api/v1/admin/advertisements/${Uri.encodeComponent(ad.id)}',
            payload);
    return EstateAd.fromJson(saved);
  }

  Future<void> setActive(String id, bool active) async {
    await _api.patchJson(
      '/api/v1/admin/advertisements/${Uri.encodeComponent(id)}/active',
      {'active': active},
    );
  }

  Future<void> delete(String id) async {
    await _api
        .delete('/api/v1/admin/advertisements/${Uri.encodeComponent(id)}');
  }
}

final estateAdsRepositoryProvider = Provider<EstateAdsRepository>(
  (ref) => EstateAdsRepository(ref.watch(apiClientProvider)),
);

final adminEstateAdsProvider = FutureProvider<List<EstateAd>>(
  (ref) => ref.watch(estateAdsRepositoryProvider).adminAds(),
);

final activeEstateAdsProvider =
    FutureProvider.family<List<EstateAd>, String>((ref, role) async {
  double? lat;
  double? lng;
  try {
    final pos = await ref
        .watch(buyerPositionProvider.future)
        .timeout(const Duration(seconds: 6));
    lat = pos.latitude;
    lng = pos.longitude;
  } catch (_) {}
  return ref
      .watch(estateAdsRepositoryProvider)
      .activeAds(role, lat: lat, lng: lng);
});

class EstateNoticesRepository {
  EstateNoticesRepository(this._api);

  final ApiClient _api;

  Future<List<EstateNotice>> adminNotices() async {
    final rows = await _api.getListJson('/api/v1/admin/notices');
    return rows.map(EstateNotice.fromJson).toList();
  }

  Future<List<EstateNotice>> publishedNotices(String audience) async {
    final rows = await _api.getListJson(
        '/api/v1/notices?audience=${Uri.encodeQueryComponent(audience)}');
    return rows.map(EstateNotice.fromJson).toList();
  }

  Future<void> save(EstateNotice notice, {required bool create}) async {
    var url = notice.attachmentUrl;
    var name = notice.attachmentName;
    final file = notice.attachment;
    if (file != null) {
      final bytes = file.bytes;
      if (bytes == null || bytes.isEmpty) {
        throw ApiException('The selected file could not be read.');
      }
      final upload = await _api.uploadFile('/api/v1/files',
          bytes: bytes, fileName: file.name);
      url = (upload['url'] ?? '').toString();
      name = file.name;
      if (url.isEmpty) {
        throw ApiException('The server did not return a file URL.');
      }
    }
    if (url.startsWith(ApiConfig.baseUrl)) {
      url = url.substring(ApiConfig.baseUrl.length);
    }
    final payload = <String, dynamic>{
      'title': notice.title.trim(),
      'message': notice.message.trim(),
      'audience': notice.audience,
      'published': notice.published,
      'attachmentUrl': url,
      'attachmentName': name,
    };
    if (create) {
      await _api.postJson('/api/v1/admin/notices', payload);
    } else {
      await _api.putJson(
          '/api/v1/admin/notices/${Uri.encodeComponent(notice.id)}', payload);
    }
  }

  Future<void> setPublished(String id, bool published) async {
    await _api.patchJson(
        '/api/v1/admin/notices/${Uri.encodeComponent(id)}/published',
        {'published': published});
  }

  Future<void> delete(String id) async {
    await _api.delete('/api/v1/admin/notices/${Uri.encodeComponent(id)}');
  }
}

final estateNoticesRepositoryProvider = Provider<EstateNoticesRepository>(
  (ref) => EstateNoticesRepository(ref.watch(apiClientProvider)),
);

final adminNoticesProvider = FutureProvider<List<EstateNotice>>(
  (ref) => ref.watch(estateNoticesRepositoryProvider).adminNotices(),
);

final activeNoticesProvider =
    FutureProvider.autoDispose.family<List<EstateNotice>, String>(
  (ref, audience) =>
      ref.watch(estateNoticesRepositoryProvider).publishedNotices(audience),
);

Future<void> saveEstateNotice(WidgetRef ref, EstateNotice notice,
    {required bool create}) async {
  await ref.read(estateNoticesRepositoryProvider).save(notice, create: create);
  ref.invalidate(adminNoticesProvider);
}

Future<void> setEstateNoticePublished(
    WidgetRef ref, String id, bool published) async {
  await ref.read(estateNoticesRepositoryProvider).setPublished(id, published);
  ref.invalidate(adminNoticesProvider);
}

Future<void> deleteEstateNotice(WidgetRef ref, String id) async {
  await ref.read(estateNoticesRepositoryProvider).delete(id);
  ref.invalidate(adminNoticesProvider);
}
