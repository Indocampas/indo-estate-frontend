// import 'dart:async';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:video_player/video_player.dart';
//
// import 'package:indo_estate/features/communication/data/attachment_platform.dart';
// import 'package:indo_estate/features/communication/data/communication_provider.dart';
//
// const _green = Color(0xFF263D35);
// const _gold = Color(0xFFB68A5A);
//
// class HomeCommunications extends ConsumerStatefulWidget {
//   const HomeCommunications({
//     super.key,
//     required this.role,
//     this.showNotices = false,
//     this.active = true,
//   });
//
//   final String role;
//   final bool showNotices;
//   final bool active;
//
//   @override
//   ConsumerState<HomeCommunications> createState() => _HomeCommunicationsState();
// }
//
// class _HomeCommunicationsState extends ConsumerState<HomeCommunications> {
//   Timer? _refreshTimer;
//
//   @override
//   void initState() {
//     super.initState();
//
//     _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
//       if (mounted && widget.active) {
//         ref.invalidate(activeEstateAdsProvider(widget.role));
//         if (widget.showNotices) {
//           ref.invalidate(activeNoticesProvider(widget.role));
//         }
//       }
//     });
//   }
//
//   @override
//   void didUpdateWidget(covariant HomeCommunications oldWidget) {
//     super.didUpdateWidget(oldWidget);
//
//     if (oldWidget.role != widget.role || (!oldWidget.active && widget.active)) {
//       ref.invalidate(activeEstateAdsProvider(widget.role));
//       if (widget.showNotices) {
//         ref.invalidate(activeNoticesProvider(widget.role));
//       }
//     }
//   }
//
//   @override
//   void dispose() {
//     _refreshTimer?.cancel();
//     super.dispose();
//   }
//
//   bool _isNoticeImage(EstateNotice notice) {
//     final name = notice.attachmentName.toLowerCase();
//     final url = notice.attachmentUrl.toLowerCase();
//
//     const imageExtensions = [
//       '.jpg',
//       '.jpeg',
//       '.png',
//       '.webp',
//       '.gif',
//     ];
//
//     return imageExtensions.any(
//       (extension) => name.endsWith(extension) || url.endsWith(extension),
//     );
//   }
//
//   Widget _noticeImageInAd(EstateNotice notice) {
//     final attachment = notice.attachment;
//
//     if (attachment != null && attachment.isImage && attachment.bytes != null) {
//       return ClipRRect(
//         borderRadius: BorderRadius.circular(18),
//         child: AspectRatio(
//           aspectRatio: 16 / 9,
//           child: Image.memory(
//             attachment.bytes!,
//             width: double.infinity,
//             fit: BoxFit.cover,
//             errorBuilder: (_, __, ___) => const _AdMediaFallback(),
//           ),
//         ),
//       );
//     }
//
//     if (notice.attachmentUrl.isNotEmpty) {
//       return Container(
//         width: double.infinity,
//         decoration: BoxDecoration(
//           color: const Color(0xFF18251F),
//           borderRadius: BorderRadius.circular(18),
//         ),
//         clipBehavior: Clip.antiAlias,
//         child: AspectRatio(
//           aspectRatio: 16 / 9,
//           child: Image.network(
//             notice.attachmentUrl,
//             fit: BoxFit.cover,
//             errorBuilder: (_, __, ___) => const _AdMediaFallback(
//               message: 'Notice image could not be loaded.',
//             ),
//           ),
//         ),
//       );
//     }
//
//     return const SizedBox.shrink();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final ads = ref.watch(activeEstateAdsProvider(widget.role)).valueOrNull ??
//         const <EstateAd>[];
//
//     final notices = widget.showNotices
//         ? (ref.watch(activeNoticesProvider(widget.role)).valueOrNull ??
//             const <EstateNotice>[])
//         : const <EstateNotice>[];
//
//     final videoAds = ads.where((ad) => ad.isVideo).toList();
//     final EstateAd? videoAd = videoAds.isNotEmpty ? videoAds.first : null;
//
//     final imageNotices = notices.where(_isNoticeImage).toList();
//     final EstateNotice? fallbackNotice =
//         videoAd == null && imageNotices.isNotEmpty ? imageNotices.first : null;
//
//     final noticesBelow = videoAd != null
//         ? notices
//         : notices.where((notice) => notice.id != fallbackNotice?.id).toList();
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         if (videoAd != null)
//           Padding(
//             padding: const EdgeInsets.only(top: 6, bottom: 4),
//             child: EstateAdvertisementPlayer(
//               key: ValueKey('${videoAd.id}_${videoAd.mediaUrl}'),
//               ad: videoAd,
//               active: widget.active,
//             ),
//           )
//         else if (fallbackNotice != null)
//           Padding(
//             padding: const EdgeInsets.only(top: 6, bottom: 4),
//             child: _noticeImageInAd(fallbackNotice),
//           ),
//         if (noticesBelow.isNotEmpty) ...[
//           const SizedBox(height: 14),
//           const Text(
//             'Latest Updates',
//             style: TextStyle(
//               fontSize: 17,
//               fontWeight: FontWeight.w900,
//               color: _green,
//             ),
//           ),
//           const SizedBox(height: 10),
//           ...noticesBelow.map((notice) => NoticeCard(notice: notice)),
//         ],
//       ],
//     );
//   }
// }
//
// class EstateAdvertisementPlayer extends StatefulWidget {
//   const EstateAdvertisementPlayer({
//     super.key,
//     required this.ad,
//     this.active = true,
//   });
//
//   final EstateAd ad;
//   final bool active;
//
//   @override
//   State<EstateAdvertisementPlayer> createState() =>
//       _EstateAdvertisementPlayerState();
// }
//
// class _EstateAdvertisementPlayerState extends State<EstateAdvertisementPlayer>
//     with WidgetsBindingObserver {
//   VideoPlayerController? _video;
//   bool _videoReady = false;
//   bool _videoFailed = false;
//   bool _muted = false;
//   bool _tabActive = true;
//   bool _appResumed = true;
//
//   bool get _shouldPlay => widget.active && _tabActive && _appResumed;
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//     _initializeVideo();
//   }
//
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     _appResumed = state == AppLifecycleState.resumed;
//     _syncPlayback();
//   }
//
//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     final active = TickerMode.of(context);
//     if (active != _tabActive) {
//       _tabActive = active;
//       _syncPlayback();
//     }
//   }
//
//   Future<void> _syncPlayback() async {
//     final c = _video;
//     if (c == null || !_videoReady) return;
//     try {
//       _shouldPlay ? await c.play() : await c.pause();
//     } catch (_) {}
//   }
//
//   @override
//   void didUpdateWidget(covariant EstateAdvertisementPlayer oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (oldWidget.ad.id != widget.ad.id ||
//         oldWidget.ad.mediaUrl != widget.ad.mediaUrl ||
//         oldWidget.ad.media != widget.ad.media) {
//       _disposeVideo();
//       _initializeVideo();
//       return;
//     }
//     if (oldWidget.active != widget.active) _syncPlayback();
//   }
//
//   Future<void> _initializeVideo() async {
//     if (!widget.ad.isVideo) return;
//     final attachment = widget.ad.media;
//     final remoteUrl = attachment == null ? widget.ad.resolvedMediaUrl : null;
//
//     try {
//       final controller = createAttachmentVideoController(
//         path: attachment?.path,
//         bytes: attachment?.bytes,
//         url: remoteUrl,
//         mimeType: attachment?.mimeType ?? 'video/mp4',
//       );
//       _video = controller;
//       await controller.initialize();
//       await controller.setLooping(true);
//       await controller.setVolume(0);
//       if (_shouldPlay) await controller.play();
//       if (!mounted || _video != controller) {
//         await controller.dispose();
//         return;
//       }
//       setState(() {
//         _muted = true;
//         _videoReady = true;
//         _videoFailed = false;
//       });
//     } catch (_) {
//       if (mounted) {
//         setState(() {
//           _videoReady = false;
//           _videoFailed = true;
//         });
//       }
//     }
//   }
//
//   Future<void> _disposeVideo() async {
//     final current = _video;
//     _video = null;
//     _videoReady = false;
//     _videoFailed = false;
//     if (current != null) {
//       try {
//         await current.pause();
//         await current.dispose();
//       } catch (_) {}
//     }
//   }
//
//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     final current = _video;
//     _video = null;
//     if (current != null) {
//       current.dispose();
//     }
//     super.dispose();
//   }
//
//   Future<void> _toggleMute() async {
//     final controller = _video;
//     if (controller == null || !_videoReady) return;
//     final nextMuted = !_muted;
//     try {
//       await controller.setVolume(nextMuted ? 0 : 1);
//       if (mounted) setState(() => _muted = nextMuted);
//     } catch (_) {}
//   }
//
//   Widget _videoContent() {
//     final controller = _video;
//     if (_videoReady && controller != null && controller.value.isInitialized) {
//       final size = controller.value.size;
//       return SizedBox.expand(
//         child: FittedBox(
//           fit: BoxFit.cover,
//           clipBehavior: Clip.hardEdge,
//           child: SizedBox(
//             width: size.width <= 0 ? 16 : size.width,
//             height: size.height <= 0 ? 9 : size.height,
//             child: VideoPlayer(controller),
//           ),
//         ),
//       );
//     }
//     if (_videoFailed) {
//       return const _AdMediaFallback(
//         message: 'This advertisement video could not be loaded.',
//       );
//     }
//     return const Center(
//       child: CircularProgressIndicator(color: _gold),
//     );
//   }
//
//   Widget _imageContent() {
//     final attachment = widget.ad.media;
//     if (attachment?.isImage == true && attachment?.bytes != null) {
//       return Image.memory(
//         attachment!.bytes!,
//         width: double.infinity,
//         height: double.infinity,
//         fit: BoxFit.cover,
//         errorBuilder: (_, __, ___) => const _AdMediaFallback(),
//       );
//     }
//
//     final source = widget.ad.mediaUrl.isNotEmpty
//         ? widget.ad.resolvedMediaUrl
//         : widget.ad.resolvedImageUrl;
//     if (source.isEmpty) return const _AdMediaFallback();
//
//     return Image.network(
//       source,
//       width: double.infinity,
//       height: double.infinity,
//       fit: BoxFit.cover,
//       errorBuilder: (_, __, ___) => const _AdMediaFallback(),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final ad = widget.ad;
//     return Container(
//       width: double.infinity,
//       decoration: BoxDecoration(
//         color: const Color(0xFF18251F),
//         borderRadius: BorderRadius.circular(18),
//         boxShadow: const [
//           BoxShadow(
//             color: Color(0x18000000),
//             blurRadius: 16,
//             offset: Offset(0, 6),
//           ),
//         ],
//       ),
//       clipBehavior: Clip.antiAlias,
//       child: AspectRatio(
//         aspectRatio: 16 / 9,
//         child: Stack(
//           fit: StackFit.expand,
//           children: [
//             ad.isVideo ? _videoContent() : _imageContent(),
//             Positioned.fill(
//               child: IgnorePointer(
//                 child: DecoratedBox(
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       begin: Alignment.topCenter,
//                       end: Alignment.bottomCenter,
//                       colors: [
//                         Colors.black.withValues(alpha: .18),
//                         Colors.transparent,
//                         Colors.black.withValues(alpha: .78),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//             Positioned(
//               top: 12,
//               left: 14,
//               child: Container(
//                 padding:
//                     const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
//                 decoration: BoxDecoration(
//                   color: Colors.black54,
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: const Text(
//                   'SPONSORED',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 10,
//                     fontWeight: FontWeight.w900,
//                     letterSpacing: 1.1,
//                   ),
//                 ),
//               ),
//             ),
//             if (ad.isVideo && _videoReady)
//               Positioned(
//                 top: 8,
//                 right: 8,
//                 child: Material(
//                   color: Colors.black54,
//                   shape: const CircleBorder(),
//                   child: IconButton(
//                     tooltip:
//                         _muted ? 'Unmute advertisement' : 'Mute advertisement',
//                     onPressed: _toggleMute,
//                     icon: Icon(
//                       _muted
//                           ? Icons.volume_off_rounded
//                           : Icons.volume_up_rounded,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//               ),
//             Positioned(
//               left: 16,
//               right: ad.isVideo && _videoReady ? 62 : 16,
//               bottom: 14,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   if (ad.title.trim().isNotEmpty)
//                     Text(
//                       ad.title,
//                       maxLines: 2,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 18,
//                         fontWeight: FontWeight.w900,
//                         height: 1.15,
//                       ),
//                     ),
//                   if (ad.description.trim().isNotEmpty) ...[
//                     if (ad.title.trim().isNotEmpty) const SizedBox(height: 4),
//                     Text(
//                       ad.description,
//                       maxLines: 2,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 12,
//                         height: 1.35,
//                       ),
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _AdMediaFallback extends StatelessWidget {
//   const _AdMediaFallback({this.message});
//
//   final String? message;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: _green,
//       width: double.infinity,
//       child: Center(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Icon(Icons.home_work_rounded,
//                 size: 48, color: Colors.white54),
//             if (message != null) ...[
//               const SizedBox(height: 8),
//               Text(
//                 message!,
//                 style: const TextStyle(color: Colors.white70, fontSize: 12),
//                 textAlign: TextAlign.center,
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class AdvertisementPreviewDialog extends StatelessWidget {
//   const AdvertisementPreviewDialog({super.key, required this.ad});
//
//   final EstateAd ad;
//
//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       child: ConstrainedBox(
//         constraints: const BoxConstraints(maxWidth: 760),
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               EstateAdvertisementPlayer(ad: ad),
//               const SizedBox(height: 12),
//               Align(
//                 alignment: Alignment.centerRight,
//                 child: TextButton(
//                   onPressed: () => Navigator.of(context).pop(),
//                   child: const Text('Close preview'),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class NoticeCard extends StatelessWidget {
//   const NoticeCard({super.key, required this.notice});
//
//   final EstateNotice notice;
//
//   @override
//   Widget build(BuildContext context) {
//     final attachment = notice.attachment;
//
//     return Container(
//       width: double.infinity,
//       margin: const EdgeInsets.only(bottom: 10),
//       padding: const EdgeInsets.all(15),
//       decoration: BoxDecoration(
//         color: const Color(0xFFEAF0EA),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: const Color(0xFFDCE6DF)),
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Icon(Icons.campaign_rounded, color: _green),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 if (notice.title.trim().isNotEmpty)
//                   Text(
//                     notice.title,
//                     style: const TextStyle(fontWeight: FontWeight.w800),
//                   ),
//                 if (notice.message.trim().isNotEmpty) ...[
//                   const SizedBox(height: 5),
//                   Text(
//                     notice.message,
//                     style: const TextStyle(
//                       color: Colors.black54,
//                       height: 1.4,
//                     ),
//                   ),
//                 ],
//                 if (attachment != null) ...[
//                   const SizedBox(height: 10),
//                   _NoticeAttachmentView(attachment: attachment),
//                 ] else if (notice.attachmentUrl.isNotEmpty) ...[
//                   const SizedBox(height: 10),
//                   _RemoteNoticeAttachment(
//                     url: notice.attachmentUrl,
//                     name: notice.attachmentLabel,
//                   ),
//                 ],
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class _RemoteNoticeAttachment extends StatelessWidget {
//   const _RemoteNoticeAttachment({required this.url, required this.name});
//
//   final String url;
//   final String name;
//
//   bool get _isImage {
//     final lower = (name.contains('.') ? name : url).toLowerCase();
//     return lower.endsWith('.jpg') ||
//         lower.endsWith('.jpeg') ||
//         lower.endsWith('.png') ||
//         lower.endsWith('.webp') ||
//         lower.endsWith('.gif');
//   }
//
//   Future<void> _open() async {
//     final uri = Uri.tryParse(url);
//     if (uri == null) return;
//     try {
//       await launchUrl(uri, mode: LaunchMode.externalApplication);
//     } catch (_) {}
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (_isImage) {
//       return ClipRRect(
//         borderRadius: BorderRadius.circular(12),
//         child: Image.network(
//           url,
//           width: double.infinity,
//           height: 170,
//           fit: BoxFit.cover,
//           errorBuilder: (_, __, ___) => const SizedBox.shrink(),
//         ),
//       );
//     }
//     return Material(
//       color: Colors.white,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//         side: const BorderSide(color: Color(0xFFDCE6DF)),
//       ),
//       child: InkWell(
//         borderRadius: BorderRadius.circular(12),
//         onTap: _open,
//         child: Padding(
//           padding: const EdgeInsets.all(10),
//           child: Row(children: [
//             const Icon(Icons.attach_file_rounded, color: _green),
//             const SizedBox(width: 10),
//             Expanded(
//               child: Text(name,
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                   style: const TextStyle(
//                       fontWeight: FontWeight.w700, fontSize: 13)),
//             ),
//             const Text('Open',
//                 style: TextStyle(color: _gold, fontWeight: FontWeight.w800)),
//           ]),
//         ),
//       ),
//     );
//   }
// }
//
// class _NoticeAttachmentView extends StatelessWidget {
//   const _NoticeAttachmentView({required this.attachment});
//
//   final MediaAttachment attachment;
//
//   IconData get _icon {
//     switch (attachment.kind) {
//       case AttachmentKind.pdf:
//         return Icons.picture_as_pdf_rounded;
//       case AttachmentKind.image:
//         return Icons.image_outlined;
//       case AttachmentKind.video:
//         return Icons.videocam_outlined;
//       case AttachmentKind.document:
//         return Icons.description_outlined;
//       case AttachmentKind.other:
//         return Icons.attach_file_rounded;
//     }
//   }
//
//   Future<void> _open(BuildContext context) async {
//     final messenger = ScaffoldMessenger.of(context);
//     final opened = await openAttachmentFile(
//       path: attachment.path,
//       bytes: attachment.bytes,
//       name: attachment.name,
//       mimeType: attachment.mimeType,
//     );
//     if (!opened) {
//       messenger.showSnackBar(
//         const SnackBar(
//           content: Text('This file cannot be opened on this device yet.'),
//         ),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (attachment.isImage && attachment.bytes != null) {
//       return ClipRRect(
//         borderRadius: BorderRadius.circular(12),
//         child: Image.memory(
//           attachment.bytes!,
//           width: double.infinity,
//           height: 170,
//           fit: BoxFit.cover,
//           errorBuilder: (_, __, ___) => const SizedBox.shrink(),
//         ),
//       );
//     }
//
//     return Material(
//       color: Colors.white,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//         side: const BorderSide(color: Color(0xFFDCE6DF)),
//       ),
//       child: InkWell(
//         borderRadius: BorderRadius.circular(12),
//         onTap: () => _open(context),
//         child: Padding(
//           padding: const EdgeInsets.all(10),
//           child: Row(
//             children: [
//               Icon(_icon, color: _green),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       attachment.name,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                         fontWeight: FontWeight.w700,
//                         fontSize: 13,
//                       ),
//                     ),
//                     Text(
//                       attachment.sizeLabel,
//                       style: const TextStyle(
//                         fontSize: 11,
//                         color: Colors.black54,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const Text(
//                 'Open',
//                 style: TextStyle(color: _gold, fontWeight: FontWeight.w800),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

import 'package:indo_estate/features/communication/data/attachment_platform.dart';
import 'package:indo_estate/features/communication/data/communication_provider.dart';

const _green = Color(0xFF263D35);
const _gold = Color(0xFFB68A5A);

class HomeCommunications extends ConsumerStatefulWidget {
  const HomeCommunications({
    super.key,
    required this.role,
    this.showNotices = false,
    this.active = true,
  });

  final String role;
  final bool showNotices;

  final bool active;

  @override
  ConsumerState<HomeCommunications> createState() => _HomeCommunicationsState();
}

class _HomeCommunicationsState extends ConsumerState<HomeCommunications> {
  Timer? _refreshTimer;
  int _adIndex = 0;

  @override
  void initState() {
    super.initState();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted && widget.active) {
        ref.invalidate(activeEstateAdsProvider(widget.role));
      }
    });
  }

  @override
  void didUpdateWidget(covariant HomeCommunications oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.role != widget.role || (!oldWidget.active && widget.active)) {
      ref.invalidate(activeEstateAdsProvider(widget.role));
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final adsAsync = ref.watch(activeEstateAdsProvider(widget.role));
    final ads = adsAsync.valueOrNull ?? const <EstateAd>[];
    final current = ads.isEmpty ? null : ads[_adIndex % ads.length];
    final notices = widget.showNotices
        ? (ref.watch(activeNoticesProvider(widget.role)).valueOrNull ??
            const <EstateNotice>[])
        : const <EstateNotice>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (current != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 4),
            child: EstateAdvertisementPlayer(
              key: ValueKey('${current.id}_${current.mediaUrl}_${ads.length}'),
              ad: current,
              active: widget.active,
              onFinished: ads.length > 1
                  ? () {
                      if (mounted) setState(() => _adIndex++);
                    }
                  : null,
            ),
          )
        else if (adsAsync.hasError)
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 4),
            child: _AdStatusBox(
              message: 'Could not load advertisements.\n${adsAsync.error}',
              onRetry: () =>
                  ref.invalidate(activeEstateAdsProvider(widget.role)),
            ),
          ),
        if (notices.isNotEmpty) ...[
          const SizedBox(height: 14),
          const Text(
            'Latest Updates',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: _green,
            ),
          ),
          const SizedBox(height: 10),
          ...notices.map((n) => NoticeCard(notice: n)),
        ],
      ],
    );
  }
}

class EstateAdvertisementPlayer extends StatefulWidget {
  const EstateAdvertisementPlayer({
    super.key,
    required this.ad,
    this.active = true,
    this.onFinished,
  });

  final EstateAd ad;
  final bool active;

  final VoidCallback? onFinished;

  @override
  State<EstateAdvertisementPlayer> createState() =>
      _EstateAdvertisementPlayerState();
}

class _EstateAdvertisementPlayerState extends State<EstateAdvertisementPlayer>
    with WidgetsBindingObserver {
  VideoPlayerController? _video;
  bool _videoReady = false;
  bool _videoFailed = false;
  String _videoError = '';
  Timer? _imageTimer;
  bool _finishedSent = false;
  bool _muted = true;
  bool _tabActive = true;
  bool _appResumed = true;

  bool get _shouldPlay => widget.active && _tabActive && _appResumed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeVideo();
    _startImageTimer();
  }

  void _startImageTimer() {
    if (widget.ad.isVideo || widget.onFinished == null) return;
    _imageTimer?.cancel();
    _imageTimer = Timer(const Duration(seconds: 8), _notifyFinished);
  }

  void _notifyFinished() {
    if (_finishedSent || !mounted) return;
    _finishedSent = true;
    widget.onFinished?.call();
  }

  void _onVideoTick() {
    final c = _video;
    if (c == null || widget.onFinished == null) return;
    final v = c.value;
    if (v.isInitialized &&
        v.duration > Duration.zero &&
        v.position >= v.duration - const Duration(milliseconds: 250)) {
      _notifyFinished();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appResumed = state == AppLifecycleState.resumed;
    _syncPlayback();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = TickerMode.of(context);
    if (active != _tabActive) {
      _tabActive = active;
      _syncPlayback();
    }
  }

  Future<void> _syncPlayback() async {
    final c = _video;
    if (c == null || !_videoReady) return;
    try {
      _shouldPlay ? await c.play() : await c.pause();
    } catch (_) {}
  }

  @override
  void didUpdateWidget(covariant EstateAdvertisementPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ad.id != widget.ad.id ||
        oldWidget.ad.mediaUrl != widget.ad.mediaUrl ||
        oldWidget.ad.media != widget.ad.media) {
      _disposeVideo();
      _initializeVideo();
      return;
    }
    if (oldWidget.active != widget.active) _syncPlayback();
  }

  Future<void> _initializeVideo() async {
    if (!widget.ad.isVideo) return;
    final attachment = widget.ad.media;
    final remoteUrl = attachment == null ? widget.ad.resolvedMediaUrl : null;

    try {
      final controller = createAttachmentVideoController(
        path: attachment?.path,
        bytes: attachment?.bytes,
        url: remoteUrl,
        mimeType: attachment?.mimeType ?? 'video/mp4',
      );
      _video = controller;
      await controller.initialize();
      await controller.setLooping(widget.onFinished == null);
      controller.addListener(_onVideoTick);
      await controller.setVolume(0);
      if (_shouldPlay) await controller.play();
      if (!mounted || _video != controller) {
        await controller.dispose();
        return;
      }
      setState(() {
        _muted = true;
        _videoReady = true;
        _videoFailed = false;
      });
    } catch (e) {
      debugPrint(
          'Advertisement video failed: $e (url: ${widget.ad.resolvedMediaUrl})');
      if (mounted) {
        setState(() {
          _videoReady = false;
          _videoFailed = true;
          _videoError = e.toString();
        });
        if (widget.onFinished != null) {
          Future.delayed(const Duration(seconds: 3), _notifyFinished);
        }
      }
    }
  }

  void _retryVideo() {
    _disposeVideo();
    setState(() {
      _videoFailed = false;
      _videoError = '';
    });
    _initializeVideo();
  }

  Future<void> _disposeVideo() async {
    final current = _video;
    _video = null;
    _videoReady = false;
    _videoFailed = false;
    if (current != null) {
      try {
        await current.pause();
        await current.dispose();
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _imageTimer?.cancel();
    final current = _video;
    _video = null;
    if (current != null) {
      current.removeListener(_onVideoTick);
      current.dispose();
    }
    super.dispose();
  }

  Future<void> _toggleMute() async {
    final controller = _video;
    if (controller == null || !_videoReady) return;
    final nextMuted = !_muted;
    try {
      await controller.setVolume(nextMuted ? 0 : 1);
      if (mounted) setState(() => _muted = nextMuted);
    } catch (_) {}
  }

  Widget _videoContent() {
    final controller = _video;
    if (_videoReady && controller != null && controller.value.isInitialized) {
      final size = controller.value.size;
      return SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          clipBehavior: Clip.hardEdge,
          child: SizedBox(
            width: size.width <= 0 ? 16 : size.width,
            height: size.height <= 0 ? 9 : size.height,
            child: VideoPlayer(controller),
          ),
        ),
      );
    }
    if (_videoFailed) {
      return _AdStatusBox(
        message: 'This advertisement video could not be loaded.\n$_videoError',
        onRetry: _retryVideo,
      );
    }
    return const Center(
      child: CircularProgressIndicator(color: _gold),
    );
  }

  Widget _imageContent() {
    final attachment = widget.ad.media;
    if (attachment?.isImage == true && attachment?.bytes != null) {
      return Image.memory(
        attachment!.bytes!,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const _AdMediaFallback(),
      );
    }

    final source = widget.ad.mediaUrl.isNotEmpty
        ? widget.ad.resolvedMediaUrl
        : widget.ad.resolvedImageUrl;
    if (source.isEmpty) return const _AdMediaFallback();

    return Image.network(
      source,
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const _AdMediaFallback(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ad = widget.ad;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF18251F),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ad.isVideo ? _videoContent() : _imageContent(),
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: .18),
                        Colors.transparent,
                        Colors.black.withValues(alpha: .78),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 14,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'SPONSORED',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
            ),
            if (ad.isVideo && _videoReady)
              Positioned(
                top: 8,
                right: 8,
                child: Material(
                  color: Colors.black54,
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip:
                        _muted ? 'Unmute advertisement' : 'Mute advertisement',
                    onPressed: _toggleMute,
                    icon: Icon(
                      _muted
                          ? Icons.volume_off_rounded
                          : Icons.volume_up_rounded,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 16,
              right: ad.isVideo && _videoReady ? 62 : 16,
              bottom: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (ad.title.trim().isNotEmpty)
                    Text(
                      ad.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        height: 1.15,
                      ),
                    ),
                  if (ad.description.trim().isNotEmpty) ...[
                    if (ad.title.trim().isNotEmpty) const SizedBox(height: 4),
                    Text(
                      ad.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdStatusBox extends StatelessWidget {
  const _AdStatusBox({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _green,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline_rounded, color: Colors.white70),
          const SizedBox(height: 8),
          Text(
            message,
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: onRetry,
            style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white54)),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _AdMediaFallback extends StatelessWidget {
  const _AdMediaFallback({this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _green,
      width: double.infinity,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.home_work_rounded,
                size: 48, color: Colors.white54),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AdvertisementPreviewDialog extends StatelessWidget {
  const AdvertisementPreviewDialog({super.key, required this.ad});

  final EstateAd ad;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              EstateAdvertisementPlayer(ad: ad),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close preview'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NoticeCard extends StatelessWidget {
  const NoticeCard({super.key, required this.notice});

  final EstateNotice notice;

  @override
  Widget build(BuildContext context) {
    final attachment = notice.attachment;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF0EA),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCE6DF)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.campaign_rounded, color: _green),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (notice.title.trim().isNotEmpty)
                  Text(
                    notice.title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                if (notice.message.trim().isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    notice.message,
                    style: const TextStyle(
                      color: Colors.black54,
                      height: 1.4,
                    ),
                  ),
                ],
                if (attachment != null) ...[
                  const SizedBox(height: 10),
                  _NoticeAttachmentView(attachment: attachment),
                ] else if (notice.attachmentUrl.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _RemoteNoticeAttachment(
                    url: notice.attachmentUrl,
                    name: notice.attachmentLabel,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RemoteNoticeAttachment extends StatelessWidget {
  const _RemoteNoticeAttachment({required this.url, required this.name});

  final String url;
  final String name;

  bool get _isImage {
    final lower = (name.contains('.') ? name : url).toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp') ||
        lower.endsWith('.gif');
  }

  Future<void> _open() async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    if (_isImage) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          url,
          webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
          width: double.infinity,
          height: 170,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        ),
      );
    }
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFDCE6DF)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: _open,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(children: [
            const Icon(Icons.attach_file_rounded, color: _green),
            const SizedBox(width: 10),
            Expanded(
              child: Text(name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13)),
            ),
            const Text('Open',
                style: TextStyle(color: _gold, fontWeight: FontWeight.w800)),
          ]),
        ),
      ),
    );
  }
}

class _NoticeAttachmentView extends StatelessWidget {
  const _NoticeAttachmentView({required this.attachment});

  final MediaAttachment attachment;

  IconData get _icon {
    switch (attachment.kind) {
      case AttachmentKind.pdf:
        return Icons.picture_as_pdf_rounded;
      case AttachmentKind.image:
        return Icons.image_outlined;
      case AttachmentKind.video:
        return Icons.videocam_outlined;
      case AttachmentKind.document:
        return Icons.description_outlined;
      case AttachmentKind.other:
        return Icons.attach_file_rounded;
    }
  }

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final opened = await openAttachmentFile(
      path: attachment.path,
      bytes: attachment.bytes,
      name: attachment.name,
      mimeType: attachment.mimeType,
    );
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('This file cannot be opened on this device yet.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (attachment.isImage && attachment.bytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.memory(
          attachment.bytes!,
          width: double.infinity,
          height: 170,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        ),
      );
    }

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFDCE6DF)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _open(context),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Icon(_icon, color: _green),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      attachment.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      attachment.sizeLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              const Text(
                'Open',
                style: TextStyle(color: _gold, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
