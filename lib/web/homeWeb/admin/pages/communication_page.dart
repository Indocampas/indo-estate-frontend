// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import 'package:indo_estate/features/communication/data/communication_provider.dart';
// import 'package:indo_estate/features/communication/presentation/home_communication.dart';
//
// const _green = Color(0xFF263D35);
// const _gold = Color(0xFFB68A5A);
//
// const _noticeExtensions = [
//   'pdf',
//   'doc',
//   'docx',
//   'txt',
//   'xls',
//   'xlsx',
//   'ppt',
//   'pptx',
//   'jpg',
//   'jpeg',
//   'png',
//   'webp',
// ];
//
// const _adExtensions = [
//   'jpg',
//   'jpeg',
//   'png',
//   'webp',
//   'gif',
//   'mp4',
//   'webm',
//   'mov',
// ];
//
// const _noticeMaxMb = 20;
// const _adMaxMb = 60;
//
// Future<MediaAttachment?> _pickAttachment({
//   required List<String> extensions,
//   required int maxMb,
//   required ValueChanged<String> onError,
// }) async {
//   try {
//     final files = await FilePicker.pickFiles(
//       type: FileType.custom,
//       allowedExtensions: extensions,
//     );
//
//     if (files.isEmpty) {
//       return null;
//     }
//
//     final file = files.first;
//
//     final sizeBytes = file.lengthSync() ?? await file.length() ?? 0;
//
//     final maxSizeBytes = maxMb * 1024 * 1024;
//
//     if (sizeBytes > maxSizeBytes) {
//       onError(
//         'Selected file exceeds the maximum size of $maxMb MB.',
//       );
//       return null;
//     }
//
//     final bytes = await file.readAsBytes();
//
//     return MediaAttachment(
//       name: file.name,
//       sizeBytes: sizeBytes,
//       bytes: bytes,
//       path: file.path,
//     );
//   } catch (error) {
//     onError('File selection failed: $error');
//     return null;
//   }
// }
//
// IconData _iconFor(MediaAttachment file) {
//   switch (file.kind) {
//     case AttachmentKind.pdf:
//       return Icons.picture_as_pdf_rounded;
//     case AttachmentKind.image:
//       return Icons.image_outlined;
//     case AttachmentKind.video:
//       return Icons.videocam_outlined;
//     case AttachmentKind.document:
//       return Icons.description_outlined;
//     case AttachmentKind.other:
//       return Icons.attach_file_rounded;
//   }
// }
//
// class CommunicationsPage extends ConsumerWidget {
//   const CommunicationsPage({super.key});
//
//   static const green = _green;
//   static const gold = _gold;
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final noticesAsync = ref.watch(adminNoticesProvider);
//     final notices = noticesAsync.valueOrNull ?? const <EstateNotice>[];
//     final adsAsync = ref.watch(adminEstateAdsProvider);
//
//     final ads = adsAsync.maybeWhen(
//       data: (items) => items,
//       orElse: () => const <EstateAd>[],
//     );
//
//     return ListView(
//       padding: const EdgeInsets.all(24),
//       children: [
//         const Text(
//           'Communications Centre',
//           style: TextStyle(
//             fontSize: 25,
//             fontWeight: FontWeight.w900,
//             color: green,
//           ),
//         ),
//         const SizedBox(height: 6),
//         const Text(
//           'Publish notices and manage image or video advertisements for Buyers and Sellers.',
//           style: TextStyle(color: Colors.black54),
//         ),
//         const SizedBox(height: 16),
//         // const Card(
//         //   color: Color(0xFFFFF8EB),
//         //   child: Padding(
//         //     padding: EdgeInsets.all(12),
//         //     child: Row(
//         //       crossAxisAlignment: CrossAxisAlignment.start,
//         //       children: [
//         //         Icon(Icons.info_outline, color: _gold),
//         //         SizedBox(width: 10),
//         //         Expanded(
//         //           child: Text(
//         //             'Notice data is currently stored locally in the app. '
//         //             'Backend persistence will require notice API support.',
//         //             style: TextStyle(fontSize: 12),
//         //           ),
//         //         ),
//         //       ],
//         //     ),
//         //   ),
//         // ),
//         const SizedBox(height: 20),
//         _sectionHeader(
//           'Notices & Notifications',
//           'Write a text notice or attach a PDF, document or image.',
//           Icons.notifications_active_outlined,
//           () => _showNoticeForm(context, ref),
//         ),
//         if (noticesAsync.isLoading && notices.isEmpty)
//           const Center(
//               child: Padding(
//                   padding: EdgeInsets.all(16),
//                   child: CircularProgressIndicator()))
//         else if (noticesAsync.hasError)
//           _EmptyMessage('Could not load notices: ${noticesAsync.error}')
//         else if (notices.isEmpty)
//           const _EmptyMessage('No notices created yet.'),
//         ...notices.map(
//           (notice) => Card(
//             margin: const EdgeInsets.only(bottom: 10),
//             child: ListTile(
//               leading: CircleAvatar(
//                 backgroundColor: const Color(0xFFE7EFE9),
//                 child: Icon(
//                   notice.attachment == null
//                       ? (notice.attachmentUrl.isNotEmpty
//                           ? Icons.attach_file_rounded
//                           : Icons.campaign_outlined)
//                       : _iconFor(notice.attachment!),
//                   color: green,
//                 ),
//               ),
//               title: Text(
//                 notice.title.isEmpty ? '(No title)' : notice.title,
//                 style: const TextStyle(fontWeight: FontWeight.w800),
//               ),
//               subtitle: Text(
//                 '${notice.audience} • '
//                 '${notice.published ? 'Published' : 'Draft'}'
//                 '${notice.hasAttachment ? ' • ${notice.attachmentLabel}' : ''}'
//                 '${notice.message.isNotEmpty ? '\n${notice.message}' : ''}',
//                 maxLines: 3,
//                 overflow: TextOverflow.ellipsis,
//               ),
//               isThreeLine: notice.message.isNotEmpty,
//               trailing: PopupMenuButton<String>(
//                 onSelected: (value) {
//                   if (value == 'toggle') {
//                     _runNotice(
//                       context,
//                       () => setEstateNoticePublished(
//                           ref, notice.id, !notice.published),
//                       notice.published
//                           ? 'Notice unpublished.'
//                           : 'Notice published to the app.',
//                     );
//                   } else if (value == 'delete') {
//                     _runNotice(
//                       context,
//                       () => deleteEstateNotice(ref, notice.id),
//                       'Notice deleted.',
//                     );
//                   } else if (value == 'edit') {
//                     _showNoticeForm(
//                       context,
//                       ref,
//                       existing: notice,
//                     );
//                   }
//                 },
//                 itemBuilder: (_) => [
//                   const PopupMenuItem(
//                     value: 'edit',
//                     child: Text('Edit'),
//                   ),
//                   PopupMenuItem(
//                     value: 'toggle',
//                     child: Text(
//                       notice.published ? 'Unpublish' : 'Publish',
//                     ),
//                   ),
//                   const PopupMenuItem(
//                     value: 'delete',
//                     child: Text('Delete'),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//         const SizedBox(height: 30),
//         _sectionHeader(
//           'Advertisement Management',
//           'Upload an image or video displayed to Buyers and Sellers.',
//           Icons.ads_click_outlined,
//           () => _showAdForm(context, ref),
//         ),
//         if (adsAsync.isLoading && ads.isEmpty)
//           const Padding(
//             padding: EdgeInsets.symmetric(vertical: 18),
//             child: Center(
//               child: CircularProgressIndicator(color: _gold),
//             ),
//           ),
//         if (adsAsync.hasError)
//           Card(
//             child: ListTile(
//               leading: const Icon(
//                 Icons.cloud_off_rounded,
//                 color: Colors.red,
//               ),
//               title: const Text(
//                 'Advertisements could not be loaded',
//               ),
//               subtitle: Text(adsAsync.error.toString()),
//               trailing: IconButton(
//                 tooltip: 'Retry',
//                 onPressed: () {
//                   ref.invalidate(adminEstateAdsProvider);
//                 },
//                 icon: const Icon(Icons.refresh_rounded),
//               ),
//             ),
//           ),
//         if (!adsAsync.isLoading && !adsAsync.hasError && ads.isEmpty)
//           const _EmptyMessage(
//             'No advertisements created yet.',
//           ),
//         ...ads.map(
//           (ad) => Card(
//             margin: const EdgeInsets.only(bottom: 12),
//             clipBehavior: Clip.antiAlias,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _AdThumbnail(ad: ad),
//                 ListTile(
//                   title: Text(
//                     ad.title.trim().isEmpty
//                         ? (ad.isVideo
//                             ? 'Video Advertisement'
//                             : 'Image Advertisement')
//                         : ad.title,
//                     style: const TextStyle(
//                       fontWeight: FontWeight.w800,
//                     ),
//                   ),
//                   subtitle: Text(
//                     [
//                       ad.targetAudience,
//                       ad.active ? 'Active' : 'Paused',
//                       ad.isVideo ? 'Video' : 'Image',
//                       if (ad.description.trim().isNotEmpty) ad.description,
//                     ].join(' • '),
//                   ),
//                   isThreeLine: true,
//                   trailing: PopupMenuButton<String>(
//                     onSelected: (value) async {
//                       if (value == 'preview') {
//                         showDialog<void>(
//                           context: context,
//                           builder: (_) => AdvertisementPreviewDialog(ad: ad),
//                         );
//                         return;
//                       }
//
//                       if (value == 'edit') {
//                         await _showAdForm(
//                           context,
//                           ref,
//                           existing: ad,
//                         );
//                         return;
//                       }
//
//                       if (value == 'toggle') {
//                         await _performAdAction(
//                           context,
//                           ref,
//                           () async {
//                             await ref
//                                 .read(estateAdsRepositoryProvider)
//                                 .setActive(ad.id, !ad.active);
//                           },
//                           successMessage: ad.active
//                               ? 'Advertisement paused.'
//                               : 'Advertisement activated.',
//                         );
//                         return;
//                       }
//
//                       if (value == 'delete') {
//                         final confirmed =
//                             await _confirmDelete(context, ad.title);
//
//                         if (!confirmed || !context.mounted) {
//                           return;
//                         }
//
//                         await _performAdAction(
//                           context,
//                           ref,
//                           () async {
//                             await ref
//                                 .read(estateAdsRepositoryProvider)
//                                 .delete(ad.id);
//                           },
//                           successMessage: 'Advertisement deleted.',
//                         );
//                       }
//                     },
//                     itemBuilder: (_) => [
//                       const PopupMenuItem(
//                         value: 'edit',
//                         child: Text('Edit'),
//                       ),
//                       const PopupMenuItem(
//                         value: 'preview',
//                         child: Text('Preview'),
//                       ),
//                       PopupMenuItem(
//                         value: 'toggle',
//                         child: Text(
//                           ad.active ? 'Pause Ad' : 'Activate Ad',
//                         ),
//                       ),
//                       const PopupMenuItem(
//                         value: 'delete',
//                         child: Text('Delete'),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Future<void> _performAdAction(
//     BuildContext context,
//     WidgetRef ref,
//     Future<void> Function() action, {
//     required String successMessage,
//   }) async {
//     try {
//       await action();
//       ref.invalidate(adminEstateAdsProvider);
//
//       if (context.mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(successMessage)),
//         );
//       }
//     } catch (error) {
//       if (context.mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Advertisement action failed: $error'),
//           ),
//         );
//       }
//     }
//   }
//
//   Future<bool> _confirmDelete(
//     BuildContext context,
//     String title,
//   ) async {
//     final result = await showDialog<bool>(
//       context: context,
//       builder: (dialogContext) => AlertDialog(
//         title: const Text('Delete advertisement?'),
//         content: Text(
//           'Are you sure you want to delete "$title"?',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(dialogContext, false),
//             child: const Text('Cancel'),
//           ),
//           FilledButton(
//             style: FilledButton.styleFrom(
//               backgroundColor: Colors.red,
//             ),
//             onPressed: () => Navigator.pop(dialogContext, true),
//             child: const Text('Delete'),
//           ),
//         ],
//       ),
//     );
//
//     return result ?? false;
//   }
//
//   Widget _sectionHeader(
//     String title,
//     String subtitle,
//     IconData icon,
//     VoidCallback onAdd,
//   ) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 14),
//       child: Row(
//         children: [
//           Icon(icon, color: gold, size: 26),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: const TextStyle(
//                     fontSize: 17,
//                     fontWeight: FontWeight.w900,
//                     color: green,
//                   ),
//                 ),
//                 Text(
//                   subtitle,
//                   style: const TextStyle(
//                     fontSize: 11,
//                     color: Colors.black54,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           FilledButton.icon(
//             onPressed: onAdd,
//             icon: const Icon(Icons.add),
//             label: const Text('Add'),
//             style: FilledButton.styleFrom(
//               backgroundColor: green,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Future<void> _showNoticeForm(
//     BuildContext context,
//     WidgetRef ref, {
//     EstateNotice? existing,
//   }) async {
//     final result = await showDialog<EstateNotice>(
//       context: context,
//       builder: (_) => _NoticeFormDialog(existing: existing),
//     );
//
//     if (result == null) return;
//
//     if (!context.mounted) return;
//     await _runNotice(
//       context,
//       () => saveEstateNotice(ref, result, create: existing == null),
//       existing == null ? 'Notice saved.' : 'Notice updated.',
//     );
//   }
//
//   Future<void> _runNotice(
//     BuildContext context,
//     Future<void> Function() action,
//     String success,
//   ) async {
//     final messenger = ScaffoldMessenger.of(context);
//     try {
//       await action();
//       messenger.showSnackBar(SnackBar(content: Text(success)));
//     } catch (e) {
//       messenger.showSnackBar(
//           SnackBar(content: Text('Could not save the notice: $e')));
//     }
//   }
//
//   Future<void> _showAdForm(
//     BuildContext context,
//     WidgetRef ref, {
//     EstateAd? existing,
//   }) async {
//     final result = await showDialog<EstateAd>(
//       context: context,
//       builder: (_) => _AdFormDialog(existing: existing),
//     );
//
//     if (result == null || !context.mounted) return;
//
//     try {
//       await ref.read(estateAdsRepositoryProvider).save(
//             result,
//             create: existing == null,
//           );
//
//       ref.invalidate(adminEstateAdsProvider);
//
//       if (context.mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(
//               existing == null
//                   ? 'Advertisement uploaded and saved.'
//                   : 'Advertisement updated.',
//             ),
//           ),
//         );
//       }
//     } catch (error) {
//       if (context.mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Could not save advertisement: $error'),
//           ),
//         );
//       }
//     }
//   }
// }
//
// class _AdThumbnail extends StatelessWidget {
//   const _AdThumbnail({required this.ad});
//
//   final EstateAd ad;
//
//   @override
//   Widget build(BuildContext context) {
//     if (ad.isVideo) {
//       final segments =
//           Uri.tryParse(ad.mediaUrl)?.pathSegments ?? const <String>[];
//
//       final mediaName = ad.media?.name ??
//           (segments.isNotEmpty ? segments.last : 'Uploaded video');
//
//       return Container(
//         height: 120,
//         width: double.infinity,
//         color: const Color(0xFF18251F),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Icon(
//               Icons.loop_rounded,
//               color: Colors.white70,
//               size: 34,
//             ),
//             const SizedBox(width: 12),
//             Flexible(
//               child: Text(
//                 '$mediaName • plays continuously',
//                 overflow: TextOverflow.ellipsis,
//                 style: const TextStyle(color: Colors.white70),
//               ),
//             ),
//           ],
//         ),
//       );
//     }
//
//     final media = ad.media;
//
//     if (media != null && media.isImage && media.bytes != null) {
//       return Image.memory(
//         media.bytes!,
//         height: 170,
//         width: double.infinity,
//         fit: BoxFit.cover,
//       );
//     }
//
//     final source =
//         ad.mediaUrl.isNotEmpty ? ad.resolvedMediaUrl : ad.resolvedImageUrl;
//
//     if (source.isNotEmpty) {
//       return Image.network(
//         source,
//         webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
//         height: 170,
//         width: double.infinity,
//         fit: BoxFit.cover,
//         errorBuilder: (_, __, ___) => Container(
//           height: 100,
//           color: const Color(0xFFE8E4DC),
//           child: const Center(
//             child: Icon(Icons.image_not_supported_outlined),
//           ),
//         ),
//       );
//     }
//
//     return const SizedBox.shrink();
//   }
// }
//
// class _FileChip extends StatelessWidget {
//   const _FileChip({
//     required this.file,
//     required this.onRemove,
//   });
//
//   final MediaAttachment file;
//   final VoidCallback onRemove;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
//       decoration: BoxDecoration(
//         color: const Color(0xFFEAF0EA),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(
//           color: const Color(0xFFDCE6DF),
//         ),
//       ),
//       child: Row(
//         children: [
//           Icon(_iconFor(file), color: _green),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   file.name,
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                   style: const TextStyle(
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//                 Text(
//                   file.sizeLabel,
//                   style: const TextStyle(
//                     fontSize: 11,
//                     color: Colors.black54,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           IconButton(
//             tooltip: 'Remove file',
//             onPressed: onRemove,
//             icon: const Icon(Icons.close_rounded, size: 20),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class _NoticeFormDialog extends StatefulWidget {
//   const _NoticeFormDialog({this.existing});
//
//   final EstateNotice? existing;
//
//   @override
//   State<_NoticeFormDialog> createState() => _NoticeFormDialogState();
// }
//
// class _NoticeFormDialogState extends State<_NoticeFormDialog> {
//   late final TextEditingController _title;
//   late final TextEditingController _message;
//
//   late String _audience;
//
//   MediaAttachment? _attachment;
//   String? _error;
//
//   @override
//   void initState() {
//     super.initState();
//
//     final existing = widget.existing;
//
//     _title = TextEditingController(
//       text: existing?.title ?? '',
//     );
//
//     _message = TextEditingController(
//       text: existing?.message ?? '',
//     );
//
//     _audience = existing?.audience ?? 'All';
//     _attachment = existing?.attachment;
//   }
//
//   @override
//   void dispose() {
//     _title.dispose();
//     _message.dispose();
//     super.dispose();
//   }
//
//   Future<void> _chooseFile() async {
//     final file = await _pickAttachment(
//       extensions: _noticeExtensions,
//       maxMb: _noticeMaxMb,
//       onError: (message) {
//         if (mounted) {
//           setState(() => _error = message);
//         }
//       },
//     );
//
//     if (file != null && mounted) {
//       setState(() {
//         _attachment = file;
//         _error = null;
//       });
//     }
//   }
//
//   void _save() {
//     final title = _title.text.trim();
//     final message = _message.text.trim();
//
//     final hasFile = _attachment != null ||
//         (widget.existing?.attachmentUrl.isNotEmpty ?? false);
//     if (title.isEmpty && message.isEmpty && !hasFile) {
//       setState(
//         () => _error = 'Add a title, a message or a file for this notice.',
//       );
//       return;
//     }
//
//     final existing = widget.existing;
//
//     Navigator.pop(
//       context,
//       EstateNotice(
//         id: existing?.id ?? '',
//         title: title,
//         message: message,
//         audience: _audience,
//         published: existing?.published ?? false,
//         createdAt: existing?.createdAt ?? DateTime.now(),
//         attachment: _attachment,
//         attachmentUrl:
//             _attachment == null ? (existing?.attachmentUrl ?? '') : '',
//         attachmentName:
//             _attachment == null ? (existing?.attachmentName ?? '') : '',
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return AlertDialog(
//       title: Text(
//         widget.existing == null ? 'Create Notice' : 'Edit Notice',
//       ),
//       content: SizedBox(
//         width: 440,
//         child: SingleChildScrollView(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               TextField(
//                 controller: _title,
//                 decoration: const InputDecoration(
//                   labelText: 'Notice title',
//                 ),
//               ),
//               const SizedBox(height: 12),
//               TextField(
//                 controller: _message,
//                 maxLines: 4,
//                 decoration: const InputDecoration(
//                   labelText: 'Notice message (optional if a file is attached)',
//                 ),
//               ),
//               const SizedBox(height: 14),
//               if (_attachment != null)
//                 _FileChip(
//                   file: _attachment!,
//                   onRemove: () {
//                     setState(() => _attachment = null);
//                   },
//                 )
//               else
//                 OutlinedButton.icon(
//                   onPressed: _chooseFile,
//                   icon: const Icon(Icons.upload_file_rounded),
//                   label: const Text(
//                     'Upload file (PDF, DOC, image...)',
//                   ),
//                 ),
//               const SizedBox(height: 4),
//               const Text(
//                 'Max $_noticeMaxMb MB. PDF, Word, Excel, PowerPoint, TXT, JPG, PNG.',
//                 style: TextStyle(
//                   fontSize: 11,
//                   color: Colors.black54,
//                 ),
//               ),
//               const SizedBox(height: 12),
//               DropdownButtonFormField<String>(
//                 initialValue: _audience,
//                 isExpanded: true,
//                 decoration: const InputDecoration(
//                   labelText: 'Target audience',
//                 ),
//                 items: ['All', 'Buyer', 'Seller']
//                     .map(
//                       (value) => DropdownMenuItem(
//                         value: value,
//                         child: Text(value),
//                       ),
//                     )
//                     .toList(),
//                 onChanged: (value) {
//                   if (value != null) {
//                     setState(() => _audience = value);
//                   }
//                 },
//               ),
//               if (_error != null) ...[
//                 const SizedBox(height: 12),
//                 Text(
//                   _error!,
//                   style: const TextStyle(
//                     color: Color(0xFFC64C45),
//                   ),
//                 ),
//               ],
//             ],
//           ),
//         ),
//       ),
//       actions: [
//         TextButton(
//           onPressed: () => Navigator.pop(context),
//           child: const Text('Cancel'),
//         ),
//         FilledButton(
//           onPressed: _save,
//           style: FilledButton.styleFrom(
//             backgroundColor: _green,
//           ),
//           child: const Text('Save'),
//         ),
//       ],
//     );
//   }
// }
//
// class _AdFormDialog extends StatefulWidget {
//   const _AdFormDialog({this.existing});
//
//   final EstateAd? existing;
//
//   @override
//   State<_AdFormDialog> createState() => _AdFormDialogState();
// }
//
// class _AdFormDialogState extends State<_AdFormDialog> {
//   late final TextEditingController _title;
//   late final TextEditingController _description;
//   late final TextEditingController _imageUrl;
//   late final TextEditingController _targetUrl;
//
//   late String _audience;
//
//   MediaAttachment? _media;
//   String? _error;
//
//   @override
//   void initState() {
//     super.initState();
//
//     final existing = widget.existing;
//
//     _title = TextEditingController(
//       text: existing?.title ?? '',
//     );
//
//     _description = TextEditingController(
//       text: existing?.description ?? '',
//     );
//
//     _imageUrl = TextEditingController(
//       text: existing?.imageUrl ?? '',
//     );
//
//     _targetUrl = TextEditingController(
//       text: existing?.targetUrl ?? '',
//     );
//
//     _audience = existing?.targetAudience ?? 'All';
//     _media = existing?.media;
//   }
//
//   @override
//   void dispose() {
//     _title.dispose();
//     _description.dispose();
//     _imageUrl.dispose();
//     _targetUrl.dispose();
//     super.dispose();
//   }
//
//   Future<void> _chooseMedia() async {
//     final file = await _pickAttachment(
//       extensions: _adExtensions,
//       maxMb: _adMaxMb,
//       onError: (message) {
//         if (mounted) {
//           setState(() => _error = message);
//         }
//       },
//     );
//
//     if (file != null && mounted) {
//       setState(() {
//         _media = file;
//         _error = null;
//       });
//     }
//   }
//
//   EstateAd _buildAd() {
//     final existing = widget.existing;
//
//     return EstateAd(
//       id: existing?.id ?? '',
//       title: _title.text.trim(),
//       description: _description.text.trim(),
//       imageUrl: _imageUrl.text.trim(),
//       targetAudience: _audience,
//       active: existing?.active ?? true,
//       targetUrl: _targetUrl.text.trim(),
//       mediaUrl: existing?.mediaUrl ?? '',
//       mediaType: _media != null
//           ? (_media!.isVideo ? 'VIDEO' : 'IMAGE')
//           : (existing?.mediaType ?? 'IMAGE'),
//       media: _media,
//     );
//   }
//
//   String? _validate() {
//     final hasExistingMedia =
//         widget.existing?.mediaUrl.trim().isNotEmpty == true ||
//             widget.existing?.imageUrl.trim().isNotEmpty == true;
//
//     final hasNewMedia = _media != null;
//
//     final hasImageUrl = _imageUrl.text.trim().isNotEmpty;
//
//     if (!hasNewMedia && !hasExistingMedia && !hasImageUrl) {
//       return 'Please upload an image or video.';
//     }
//
//     final targetUrl = _targetUrl.text.trim();
//
//     if (targetUrl.isNotEmpty) {
//       final uri = Uri.tryParse(targetUrl);
//
//       if (uri == null ||
//           !uri.hasScheme ||
//           (uri.scheme != 'http' && uri.scheme != 'https')) {
//         return 'Enter a valid HTTP or HTTPS destination URL.';
//       }
//     }
//
//     return null;
//   }
//
//   void _save() {
//     final problem = _validate();
//
//     if (problem != null) {
//       setState(() => _error = problem);
//       return;
//     }
//
//     Navigator.pop(context, _buildAd());
//   }
//
//   void _preview() {
//     final problem = _validate();
//
//     if (problem != null) {
//       setState(() => _error = problem);
//       return;
//     }
//
//     setState(() => _error = null);
//
//     showDialog<void>(
//       context: context,
//       builder: (_) => AdvertisementPreviewDialog(
//         ad: _buildAd(),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return AlertDialog(
//       title: Text(
//         widget.existing == null ? 'Create Advertisement' : 'Edit Advertisement',
//       ),
//       content: SizedBox(
//         width: 460,
//         child: SingleChildScrollView(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               TextField(
//                 controller: _title,
//                 decoration: const InputDecoration(
//                   labelText: 'Ad title (optional)',
//                 ),
//               ),
//               const SizedBox(height: 8),
//               TextField(
//                 controller: _description,
//                 decoration: const InputDecoration(
//                   labelText: 'Description (optional)',
//                 ),
//                 maxLines: 3,
//               ),
//               const SizedBox(height: 14),
//               if (_media != null)
//                 _FileChip(
//                   file: _media!,
//                   onRemove: () {
//                     setState(() => _media = null);
//                   },
//                 )
//               else
//                 OutlinedButton.icon(
//                   onPressed: _chooseMedia,
//                   icon: const Icon(Icons.perm_media_outlined),
//                   label: const Text('Upload image or video'),
//                 ),
//               const SizedBox(height: 4),
//               const Text(
//                 'Max $_adMaxMb MB. JPG, PNG, WEBP, GIF, MP4, WEBM, MOV.',
//                 style: TextStyle(
//                   fontSize: 11,
//                   color: Colors.black54,
//                 ),
//               ),
//               if (_media == null) ...[
//                 const SizedBox(height: 8),
//                 TextField(
//                   controller: _imageUrl,
//                   decoration: const InputDecoration(
//                     labelText: 'Image URL (optional)',
//                     hintText: 'https://...',
//                   ),
//                 ),
//               ],
//               const SizedBox(height: 12),
//               TextField(
//                 controller: _targetUrl,
//                 decoration: const InputDecoration(
//                   labelText: 'Destination URL (optional)',
//                   hintText: 'https://...',
//                 ),
//               ),
//               const SizedBox(height: 12),
//               DropdownButtonFormField<String>(
//                 initialValue: _audience,
//                 isExpanded: true,
//                 decoration: const InputDecoration(
//                   labelText: 'Target audience',
//                 ),
//                 items: ['All', 'Buyer', 'Seller']
//                     .map(
//                       (value) => DropdownMenuItem(
//                         value: value,
//                         child: Text(value),
//                       ),
//                     )
//                     .toList(),
//                 onChanged: (value) {
//                   if (value != null) {
//                     setState(() => _audience = value);
//                   }
//                 },
//               ),
//               if (_error != null) ...[
//                 const SizedBox(height: 12),
//                 Text(
//                   _error!,
//                   style: const TextStyle(
//                     color: Color(0xFFC64C45),
//                   ),
//                 ),
//               ],
//             ],
//           ),
//         ),
//       ),
//       actions: [
//         TextButton(
//           onPressed: () => Navigator.pop(context),
//           child: const Text('Cancel'),
//         ),
//         OutlinedButton(
//           onPressed: _preview,
//           child: const Text('Preview'),
//         ),
//         FilledButton(
//           onPressed: _save,
//           style: FilledButton.styleFrom(
//             backgroundColor: _green,
//           ),
//           child: const Text('Save'),
//         ),
//       ],
//     );
//   }
// }
//
// class _EmptyMessage extends StatelessWidget {
//   const _EmptyMessage(this.message);
//
//   final String message;
//
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(20),
//       child: Center(
//         child: Text(
//           message,
//           style: const TextStyle(color: Colors.black54),
//         ),
//       ),
//     );
//   }
// }

import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:indo_estate/features/communication/data/communication_provider.dart';
import 'package:indo_estate/features/communication/presentation/home_communication.dart';

const _green = Color(0xFF263D35);
const _gold = Color(0xFFB68A5A);

const _noticeExtensions = [
  'pdf',
  'doc',
  'docx',
  'txt',
  'xls',
  'xlsx',
  'ppt',
  'pptx',
  'jpg',
  'jpeg',
  'png',
  'webp',
];

const _adExtensions = [
  'jpg',
  'jpeg',
  'png',
  'webp',
  'gif',
  'mp4',
  'webm',
  'mov',
];

const _noticeMaxMb = 20;
const _adMaxMb = 60;

Future<MediaAttachment?> _pickAttachment({
  required List<String> extensions,
  required int maxMb,
  required ValueChanged<String> onError,
}) async {
  try {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: extensions,
    );

    if (files.isEmpty) {
      return null;
    }

    final file = files.first;

    final sizeBytes = file.lengthSync() ?? await file.length() ?? 0;

    final maxSizeBytes = maxMb * 1024 * 1024;

    if (sizeBytes > maxSizeBytes) {
      onError(
        'Selected file exceeds the maximum size of $maxMb MB.',
      );
      return null;
    }

    final bytes = await file.readAsBytes();

    return MediaAttachment(
      name: file.name,
      sizeBytes: sizeBytes,
      bytes: bytes,
      path: file.path,
    );
  } catch (error) {
    onError('File selection failed: $error');
    return null;
  }
}

IconData _iconFor(MediaAttachment file) {
  switch (file.kind) {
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

class CommunicationsPage extends ConsumerWidget {
  const CommunicationsPage({super.key});

  static const green = _green;
  static const gold = _gold;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final noticesAsync = ref.watch(adminNoticesProvider);
    final notices = noticesAsync.valueOrNull ?? const <EstateNotice>[];
    final adsAsync = ref.watch(adminEstateAdsProvider);

    final ads = adsAsync.maybeWhen(
      data: (items) => items,
      orElse: () => const <EstateAd>[],
    );

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Communications Centre',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w900,
            color: green,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Publish notices and manage image or video advertisements for Buyers and Sellers.',
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 16),
        // const Card(
        //   color: Color(0xFFFFF8EB),
        //   child: Padding(
        //     padding: EdgeInsets.all(12),
        //     child: Row(
        //       crossAxisAlignment: CrossAxisAlignment.start,
        //       children: [
        //         Icon(Icons.info_outline, color: _gold),
        //         SizedBox(width: 10),
        //         Expanded(
        //           child: Text(
        //             'Notice data is currently stored locally in the app. '
        //             'Backend persistence will require notice API support.',
        //             style: TextStyle(fontSize: 12),
        //           ),
        //         ),
        //       ],
        //     ),
        //   ),
        // ),
        const SizedBox(height: 20),
        _sectionHeader(
          'Notices & Notifications',
          'Write a text notice or attach a PDF, document or image.',
          Icons.notifications_active_outlined,
          () => _showNoticeForm(context, ref),
        ),
        if (noticesAsync.isLoading && notices.isEmpty)
          const Center(
              child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator()))
        else if (noticesAsync.hasError)
          _EmptyMessage('Could not load notices: ${noticesAsync.error}')
        else if (notices.isEmpty)
          const _EmptyMessage('No notices created yet.'),
        ...notices.map(
          (notice) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: const Color(0xFFE7EFE9),
                child: Icon(
                  notice.attachment == null
                      ? (notice.attachmentUrl.isNotEmpty
                          ? Icons.attach_file_rounded
                          : Icons.campaign_outlined)
                      : _iconFor(notice.attachment!),
                  color: green,
                ),
              ),
              title: Text(
                notice.title.isEmpty ? '(No title)' : notice.title,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                '${notice.audience} • '
                '${notice.published ? 'Published' : 'Draft'}'
                '${notice.hasAttachment ? ' • ${notice.attachmentLabel}' : ''}'
                '${notice.message.isNotEmpty ? '\n${notice.message}' : ''}',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              isThreeLine: notice.message.isNotEmpty,
              trailing: PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'toggle') {
                    _runNotice(
                      context,
                      () => setEstateNoticePublished(
                          ref, notice.id, !notice.published),
                      notice.published
                          ? 'Notice unpublished.'
                          : 'Notice published to the app.',
                    );
                  } else if (value == 'delete') {
                    _runNotice(
                      context,
                      () => deleteEstateNotice(ref, notice.id),
                      'Notice deleted.',
                    );
                  } else if (value == 'edit') {
                    _showNoticeForm(
                      context,
                      ref,
                      existing: notice,
                    );
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit'),
                  ),
                  PopupMenuItem(
                    value: 'toggle',
                    child: Text(
                      notice.published ? 'Unpublish' : 'Publish',
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 30),
        _sectionHeader(
          'Advertisement Management',
          'Upload an image or video displayed to Buyers and Sellers.',
          Icons.ads_click_outlined,
          () => _showAdForm(context, ref),
        ),
        if (adsAsync.isLoading && ads.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Center(
              child: CircularProgressIndicator(color: _gold),
            ),
          ),
        if (adsAsync.hasError)
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.cloud_off_rounded,
                color: Colors.red,
              ),
              title: const Text(
                'Advertisements could not be loaded',
              ),
              subtitle: Text(adsAsync.error.toString()),
              trailing: IconButton(
                tooltip: 'Retry',
                onPressed: () {
                  ref.invalidate(adminEstateAdsProvider);
                },
                icon: const Icon(Icons.refresh_rounded),
              ),
            ),
          ),
        if (!adsAsync.isLoading && !adsAsync.hasError && ads.isEmpty)
          const _EmptyMessage(
            'No advertisements created yet.',
          ),
        ...ads.map(
          (ad) => Card(
            margin: const EdgeInsets.only(bottom: 12),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _AdThumbnail(ad: ad),
                ListTile(
                  title: Text(
                    ad.title.trim().isEmpty
                        ? (ad.isVideo
                            ? 'Video Advertisement'
                            : 'Image Advertisement')
                        : ad.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  subtitle: Text(
                    [
                      ad.targetAudience,
                      ad.statusAt(DateTime.now()),
                      ad.isVideo ? 'Video' : 'Image',
                      if (ad.startAt != null || ad.endAt != null)
                        _scheduleLabel(ad),
                      'Area: ${ad.audienceLabel}',
                      if (ad.description.trim().isNotEmpty) ad.description,
                    ].join(' • '),
                  ),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) async {
                      if (value == 'preview') {
                        showDialog<void>(
                          context: context,
                          builder: (_) => AdvertisementPreviewDialog(ad: ad),
                        );
                        return;
                      }

                      if (value == 'edit') {
                        await _showAdForm(
                          context,
                          ref,
                          existing: ad,
                        );
                        return;
                      }

                      if (value == 'toggle') {
                        await _performAdAction(
                          context,
                          ref,
                          () async {
                            await ref
                                .read(estateAdsRepositoryProvider)
                                .setActive(ad.id, !ad.active);
                          },
                          successMessage: ad.active
                              ? 'Advertisement paused.'
                              : 'Advertisement activated.',
                        );
                        return;
                      }

                      if (value == 'delete') {
                        final confirmed =
                            await _confirmDelete(context, ad.title);

                        if (!confirmed || !context.mounted) {
                          return;
                        }

                        await _performAdAction(
                          context,
                          ref,
                          () async {
                            await ref
                                .read(estateAdsRepositoryProvider)
                                .delete(ad.id);
                          },
                          successMessage: 'Advertisement deleted.',
                        );
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit'),
                      ),
                      const PopupMenuItem(
                        value: 'preview',
                        child: Text('Preview'),
                      ),
                      PopupMenuItem(
                        value: 'toggle',
                        child: Text(
                          ad.active ? 'Pause Ad' : 'Activate Ad',
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _performAdAction(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function() action, {
    required String successMessage,
  }) async {
    try {
      await action();
      ref.invalidate(adminEstateAdsProvider);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(successMessage)),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Advertisement action failed: $error'),
          ),
        );
      }
    }
  }

  Future<bool> _confirmDelete(
    BuildContext context,
    String title,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete advertisement?'),
        content: Text(
          'Are you sure you want to delete "$title"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  Widget _sectionHeader(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onAdd,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(icon, color: gold, size: 26),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: green,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add'),
            style: FilledButton.styleFrom(
              backgroundColor: green,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showNoticeForm(
    BuildContext context,
    WidgetRef ref, {
    EstateNotice? existing,
  }) async {
    final result = await showDialog<EstateNotice>(
      context: context,
      builder: (_) => _NoticeFormDialog(existing: existing),
    );

    if (result == null) return;

    if (!context.mounted) return;
    await _runNotice(
      context,
      () => saveEstateNotice(ref, result, create: existing == null),
      existing == null ? 'Notice saved.' : 'Notice updated.',
    );
  }

  Future<void> _runNotice(
    BuildContext context,
    Future<void> Function() action,
    String success,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
      messenger.showSnackBar(SnackBar(content: Text(success)));
    } catch (e) {
      messenger.showSnackBar(
          SnackBar(content: Text('Could not save the notice: $e')));
    }
  }

  Future<void> _showAdForm(
    BuildContext context,
    WidgetRef ref, {
    EstateAd? existing,
  }) async {
    final result = await showDialog<EstateAd>(
      context: context,
      builder: (_) => _AdFormDialog(existing: existing),
    );

    if (result == null || !context.mounted) return;

    try {
      await ref.read(estateAdsRepositoryProvider).save(
            result,
            create: existing == null,
          );

      ref.invalidate(adminEstateAdsProvider);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              existing == null
                  ? 'Advertisement uploaded and saved.'
                  : 'Advertisement updated.',
            ),
          ),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not save advertisement: $error'),
          ),
        );
      }
    }
  }
}

class _AdThumbnail extends StatelessWidget {
  const _AdThumbnail({required this.ad});

  final EstateAd ad;

  @override
  Widget build(BuildContext context) {
    if (ad.isVideo) {
      final segments =
          Uri.tryParse(ad.mediaUrl)?.pathSegments ?? const <String>[];

      final mediaName = ad.media?.name ??
          (segments.isNotEmpty ? segments.last : 'Uploaded video');

      return Container(
        height: 120,
        width: double.infinity,
        color: const Color(0xFF18251F),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.loop_rounded,
              color: Colors.white70,
              size: 34,
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                '$mediaName • plays continuously',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
      );
    }

    final media = ad.media;

    if (media != null && media.isImage && media.bytes != null) {
      return Image.memory(
        media.bytes!,
        height: 170,
        width: double.infinity,
        fit: BoxFit.cover,
      );
    }

    final source =
        ad.mediaUrl.isNotEmpty ? ad.resolvedMediaUrl : ad.resolvedImageUrl;

    if (source.isNotEmpty) {
      return Image.network(
        source,
        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
        height: 170,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          height: 100,
          color: const Color(0xFFE8E4DC),
          child: const Center(
            child: Icon(Icons.image_not_supported_outlined),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

class _FileChip extends StatelessWidget {
  const _FileChip({
    required this.file,
    required this.onRemove,
  });

  final MediaAttachment file;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF0EA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFDCE6DF),
        ),
      ),
      child: Row(
        children: [
          Icon(_iconFor(file), color: _green),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  file.sizeLabel,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove file',
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}

class _NoticeFormDialog extends StatefulWidget {
  const _NoticeFormDialog({this.existing});

  final EstateNotice? existing;

  @override
  State<_NoticeFormDialog> createState() => _NoticeFormDialogState();
}

class _NoticeFormDialogState extends State<_NoticeFormDialog> {
  late final TextEditingController _title;
  late final TextEditingController _message;

  late String _audience;

  MediaAttachment? _attachment;
  String? _error;

  @override
  void initState() {
    super.initState();

    final existing = widget.existing;

    _title = TextEditingController(
      text: existing?.title ?? '',
    );

    _message = TextEditingController(
      text: existing?.message ?? '',
    );

    _audience = existing?.audience ?? 'All';
    _attachment = existing?.attachment;
  }

  @override
  void dispose() {
    _title.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _chooseFile() async {
    final file = await _pickAttachment(
      extensions: _noticeExtensions,
      maxMb: _noticeMaxMb,
      onError: (message) {
        if (mounted) {
          setState(() => _error = message);
        }
      },
    );

    if (file != null && mounted) {
      setState(() {
        _attachment = file;
        _error = null;
      });
    }
  }

  void _save() {
    final title = _title.text.trim();
    final message = _message.text.trim();

    final hasFile = _attachment != null ||
        (widget.existing?.attachmentUrl.isNotEmpty ?? false);
    if (title.isEmpty && message.isEmpty && !hasFile) {
      setState(
        () => _error = 'Add a title, a message or a file for this notice.',
      );
      return;
    }

    final existing = widget.existing;

    Navigator.pop(
      context,
      EstateNotice(
        id: existing?.id ?? '',
        title: title,
        message: message,
        audience: _audience,
        published: existing?.published ?? false,
        createdAt: existing?.createdAt ?? DateTime.now(),
        attachment: _attachment,
        attachmentUrl:
            _attachment == null ? (existing?.attachmentUrl ?? '') : '',
        attachmentName:
            _attachment == null ? (existing?.attachmentName ?? '') : '',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.existing == null ? 'Create Notice' : 'Edit Notice',
      ),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _title,
                decoration: const InputDecoration(
                  labelText: 'Notice title',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _message,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Notice message (optional if a file is attached)',
                ),
              ),
              const SizedBox(height: 14),
              if (_attachment != null)
                _FileChip(
                  file: _attachment!,
                  onRemove: () {
                    setState(() => _attachment = null);
                  },
                )
              else
                OutlinedButton.icon(
                  onPressed: _chooseFile,
                  icon: const Icon(Icons.upload_file_rounded),
                  label: const Text(
                    'Upload file (PDF, DOC, image...)',
                  ),
                ),
              const SizedBox(height: 4),
              const Text(
                'Max $_noticeMaxMb MB. PDF, Word, Excel, PowerPoint, TXT, JPG, PNG.',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _audience,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Target audience',
                ),
                items: ['All', 'Buyer', 'Seller']
                    .map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text(value),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _audience = value);
                  }
                },
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: const TextStyle(
                    color: Color(0xFFC64C45),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          style: FilledButton.styleFrom(
            backgroundColor: _green,
          ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

String _fmtDateTime(DateTime d) {
  const m = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec'
  ];
  final h12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final mm = d.minute.toString().padLeft(2, '0');
  return '${d.day} ${m[d.month - 1]} ${d.year}, $h12:$mm ${d.hour >= 12 ? 'PM' : 'AM'}';
}

String _scheduleLabel(EstateAd ad) {
  final from = ad.startAt == null ? 'now' : _fmtDateTime(ad.startAt!);
  final to = ad.endAt == null ? 'no end' : _fmtDateTime(ad.endAt!);
  return '$from → $to';
}

class _AdFormDialog extends StatefulWidget {
  const _AdFormDialog({this.existing});

  final EstateAd? existing;

  @override
  State<_AdFormDialog> createState() => _AdFormDialogState();
}

class _AdFormDialogState extends State<_AdFormDialog> {
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _imageUrl;
  late final TextEditingController _targetUrl;

  late String _audience;

  MediaAttachment? _media;
  String? _error;

  DateTime? _startAt;
  DateTime? _endAt;
  late final TextEditingController _place;
  late final TextEditingController _lat;
  late final TextEditingController _lng;
  late final TextEditingController _radius;
  bool _geo = false;
  bool _finding = false;

  @override
  void initState() {
    super.initState();

    final existing = widget.existing;

    _title = TextEditingController(
      text: existing?.title ?? '',
    );

    _description = TextEditingController(
      text: existing?.description ?? '',
    );

    _imageUrl = TextEditingController(
      text: existing?.imageUrl ?? '',
    );

    _targetUrl = TextEditingController(
      text: existing?.targetUrl ?? '',
    );

    _audience = existing?.targetAudience ?? 'All';
    _media = existing?.media;

    _startAt = existing?.startAt;
    _endAt = existing?.endAt;
    _geo = existing?.hasLocation ?? false;
    _place = TextEditingController(text: existing?.locationName ?? '');
    _lat = TextEditingController(text: existing?.latitude?.toString() ?? '');
    _lng = TextEditingController(text: existing?.longitude?.toString() ?? '');
    _radius = TextEditingController(
        text: (existing?.radiusKm ?? 25).toStringAsFixed(0));
  }

  Future<DateTime?> _pickDateTime(DateTime? initial) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: initial ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (date == null || !mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial ?? now),
    );
    if (time == null) return null;
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<void> _findPlace() async {
    final q = _place.text.trim();
    if (q.isEmpty) {
      setState(() => _error = 'Type a place name first, e.g. Tindivanam.');
      return;
    }
    setState(() {
      _finding = true;
      _error = null;
    });
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
        'q': q,
        'format': 'json',
        'limit': '1',
      });
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      final rows = jsonDecode(res.body) as List<dynamic>;
      if (rows.isEmpty) {
        setState(() => _error =
            'Could not find "$q". Enter latitude and longitude manually.');
      } else {
        final r = rows.first as Map<String, dynamic>;
        _lat.text = double.parse(r['lat'].toString()).toStringAsFixed(6);
        _lng.text = double.parse(r['lon'].toString()).toStringAsFixed(6);
      }
    } catch (_) {
      setState(() => _error =
          'Place search failed. Enter latitude and longitude manually.');
    } finally {
      if (mounted) setState(() => _finding = false);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _imageUrl.dispose();
    _targetUrl.dispose();
    _place.dispose();
    _lat.dispose();
    _lng.dispose();
    _radius.dispose();
    super.dispose();
  }

  Future<void> _chooseMedia() async {
    final file = await _pickAttachment(
      extensions: _adExtensions,
      maxMb: _adMaxMb,
      onError: (message) {
        if (mounted) {
          setState(() => _error = message);
        }
      },
    );

    if (file != null && mounted) {
      setState(() {
        _media = file;
        _error = null;
      });
    }
  }

  EstateAd _buildAd() {
    final existing = widget.existing;

    return EstateAd(
      id: existing?.id ?? '',
      title: _title.text.trim(),
      description: _description.text.trim(),
      imageUrl: _imageUrl.text.trim(),
      targetAudience: _audience,
      active: existing?.active ?? true,
      targetUrl: _targetUrl.text.trim(),
      mediaUrl: existing?.mediaUrl ?? '',
      mediaType: _media != null
          ? (_media!.isVideo ? 'VIDEO' : 'IMAGE')
          : (existing?.mediaType ?? 'IMAGE'),
      media: _media,
      startAt: _startAt,
      endAt: _endAt,
      locationName: _geo ? _place.text.trim() : '',
      latitude: _geo ? double.tryParse(_lat.text.trim()) : null,
      longitude: _geo ? double.tryParse(_lng.text.trim()) : null,
      radiusKm: _geo ? (double.tryParse(_radius.text.trim()) ?? 25) : null,
    );
  }

  String? _validate() {
    if (_startAt != null && _endAt != null && !_endAt!.isAfter(_startAt!)) {
      return 'End date/time must be after the start date/time.';
    }
    if (_endAt != null && !_endAt!.isAfter(DateTime.now())) {
      return 'End date/time is already in the past.';
    }
    if (_geo) {
      final lat = double.tryParse(_lat.text.trim());
      final lng = double.tryParse(_lng.text.trim());
      final radius = double.tryParse(_radius.text.trim());
      if (lat == null ||
          lng == null ||
          lat < -90 ||
          lat > 90 ||
          lng < -180 ||
          lng > 180) {
        return 'Enter a valid latitude/longitude, or use "Find place".';
      }
      if (radius == null || radius < 0.1 || radius > 2000) {
        return 'Radius must be between 0.1 and 2000 km.';
      }
    }
    final hasExistingMedia =
        widget.existing?.mediaUrl.trim().isNotEmpty == true ||
            widget.existing?.imageUrl.trim().isNotEmpty == true;

    final hasNewMedia = _media != null;

    final hasImageUrl = _imageUrl.text.trim().isNotEmpty;

    if (!hasNewMedia && !hasExistingMedia && !hasImageUrl) {
      return 'Please upload an image or video.';
    }

    final targetUrl = _targetUrl.text.trim();

    if (targetUrl.isNotEmpty) {
      final uri = Uri.tryParse(targetUrl);

      if (uri == null ||
          !uri.hasScheme ||
          (uri.scheme != 'http' && uri.scheme != 'https')) {
        return 'Enter a valid HTTP or HTTPS destination URL.';
      }
    }

    return null;
  }

  void _save() {
    final problem = _validate();

    if (problem != null) {
      setState(() => _error = problem);
      return;
    }

    Navigator.pop(context, _buildAd());
  }

  void _preview() {
    final problem = _validate();

    if (problem != null) {
      setState(() => _error = problem);
      return;
    }

    setState(() => _error = null);

    showDialog<void>(
      context: context,
      builder: (_) => AdvertisementPreviewDialog(
        ad: _buildAd(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.existing == null ? 'Create Advertisement' : 'Edit Advertisement',
      ),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _title,
                decoration: const InputDecoration(
                  labelText: 'Ad title (optional)',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _description,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 14),
              if (_media != null)
                _FileChip(
                  file: _media!,
                  onRemove: () {
                    setState(() => _media = null);
                  },
                )
              else
                OutlinedButton.icon(
                  onPressed: _chooseMedia,
                  icon: const Icon(Icons.perm_media_outlined),
                  label: const Text('Upload image or video'),
                ),
              const SizedBox(height: 4),
              const Text(
                'Max $_adMaxMb MB. JPG, PNG, WEBP, GIF, MP4, WEBM, MOV.',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.black54,
                ),
              ),
              if (_media == null) ...[
                const SizedBox(height: 8),
                TextField(
                  controller: _imageUrl,
                  decoration: const InputDecoration(
                    labelText: 'Image URL (optional)',
                    hintText: 'https://...',
                  ),
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: _targetUrl,
                decoration: const InputDecoration(
                  labelText: 'Destination URL (optional)',
                  hintText: 'https://...',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _audience,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Target audience',
                ),
                items: ['All', 'Buyer', 'Seller']
                    .map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text(value),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _audience = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              const Text('Schedule (optional)',
                  style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final d = await _pickDateTime(_startAt);
                      if (d != null) setState(() => _startAt = d);
                    },
                    icon: const Icon(Icons.play_arrow_rounded, size: 18),
                    label: Text(_startAt == null
                        ? 'Start: immediately'
                        : 'Start: ${_fmtDateTime(_startAt!)}'),
                  ),
                ),
                if (_startAt != null)
                  IconButton(
                    tooltip: 'Clear start',
                    onPressed: () => setState(() => _startAt = null),
                    icon: const Icon(Icons.close, size: 18),
                  ),
              ]),
              const SizedBox(height: 6),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final d = await _pickDateTime(_endAt ?? _startAt);
                      if (d != null) setState(() => _endAt = d);
                    },
                    icon: const Icon(Icons.stop_rounded, size: 18),
                    label: Text(_endAt == null
                        ? 'End: never expires'
                        : 'End: ${_fmtDateTime(_endAt!)}'),
                  ),
                ),
                if (_endAt != null)
                  IconButton(
                    tooltip: 'Clear end',
                    onPressed: () => setState(() => _endAt = null),
                    icon: const Icon(Icons.close, size: 18),
                  ),
              ]),
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  'After the end time the ad is removed automatically.',
                  style: TextStyle(fontSize: 11, color: Colors.black54),
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Show only near a location',
                    style: TextStyle(fontWeight: FontWeight.w800)),
                subtitle: const Text(
                    'Off = common ad for all users. On = only users inside the radius.',
                    style: TextStyle(fontSize: 11)),
                value: _geo,
                onChanged: (v) => setState(() => _geo = v),
              ),
              if (_geo) ...[
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: TextField(
                      controller: _place,
                      decoration: const InputDecoration(
                          labelText: 'Place name', hintText: 'Tindivanam'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: OutlinedButton(
                      onPressed: _finding ? null : _findPlace,
                      child: _finding
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Find place'),
                    ),
                  ),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(
                    child: TextField(
                      controller: _lat,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true, signed: true),
                      decoration: const InputDecoration(labelText: 'Latitude'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _lng,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true, signed: true),
                      decoration: const InputDecoration(labelText: 'Longitude'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 90,
                    child: TextField(
                      controller: _radius,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Radius km'),
                    ),
                  ),
                ]),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: const TextStyle(
                    color: Color(0xFFC64C45),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        OutlinedButton(
          onPressed: _preview,
          child: const Text('Preview'),
        ),
        FilledButton(
          onPressed: _save,
          style: FilledButton.styleFrom(
            backgroundColor: _green,
          ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _EmptyMessage extends StatelessWidget {
  const _EmptyMessage(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: Text(
          message,
          style: const TextStyle(color: Colors.black54),
        ),
      ),
    );
  }
}
