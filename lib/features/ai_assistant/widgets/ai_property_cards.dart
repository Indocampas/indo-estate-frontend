// import 'package:flutter/material.dart';
// import 'package:url_launcher/url_launcher.dart';
//
// import '../../../app/theme/app_colors.dart';
// import '../../../core/utils/number_format.dart';
// import '../../../core/widgets/property_image.dart';
// import '../../maps/data/location_preview_map.dart';
// import '../models/ai_property_card.dart';
//
// class AiPropertyCards extends StatelessWidget {
//   const AiPropertyCards({
//     super.key,
//     required this.cards,
//     required this.onOpen,
//   });
//
//   final List<AiPropertyCard> cards;
//   final void Function(AiPropertyCard card) onOpen;
//
//   @override
//   Widget build(BuildContext context) {
//     if (cards.isEmpty) return const SizedBox.shrink();
//     return SizedBox(
//       height: 292,
//       child: ListView.separated(
//         scrollDirection: Axis.horizontal,
//         itemCount: cards.length,
//         separatorBuilder: (_, __) => const SizedBox(width: 10),
//         itemBuilder: (_, i) => _AiPropertyCardTile(
//           card: cards[i],
//           onOpen: () => onOpen(cards[i]),
//         ),
//       ),
//     );
//   }
// }
//
// class _AiPropertyCardTile extends StatelessWidget {
//   const _AiPropertyCardTile({required this.card, required this.onOpen});
//
//   final AiPropertyCard card;
//   final VoidCallback onOpen;
//
//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       width: 240,
//       child: Material(
//         color: Colors.white,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(16),
//           side: const BorderSide(color: AppColors.border),
//         ),
//         clipBehavior: Clip.antiAlias,
//         child: InkWell(
//           onTap: onOpen,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Stack(children: [
//                 PropertyImage(
//                   source: card.imageUrl,
//                   width: 240,
//                   height: 128,
//                 ),
//                 if (card.verified)
//                   Positioned(
//                     left: 8,
//                     top: 8,
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 8, vertical: 3),
//                       decoration: BoxDecoration(
//                         color: AppColors.success,
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child:
//                           const Row(mainAxisSize: MainAxisSize.min, children: [
//                         Icon(Icons.verified_rounded,
//                             size: 12, color: Colors.white),
//                         SizedBox(width: 3),
//                         Text('Verified',
//                             style: TextStyle(
//                                 color: Colors.white,
//                                 fontSize: 10.5,
//                                 fontWeight: FontWeight.w700)),
//                       ]),
//                     ),
//                   ),
//                 if (card.imageCount > 1)
//                   Positioned(
//                     right: 8,
//                     bottom: 8,
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 7, vertical: 2),
//                       decoration: BoxDecoration(
//                         color: Colors.black54,
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: Row(mainAxisSize: MainAxisSize.min, children: [
//                         const Icon(Icons.photo_library_outlined,
//                             size: 11, color: Colors.white),
//                         const SizedBox(width: 3),
//                         Text('${card.imageCount}',
//                             style: const TextStyle(
//                                 color: Colors.white, fontSize: 10.5)),
//                       ]),
//                     ),
//                   ),
//               ]),
//               Padding(
//                 padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(card.title,
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: const TextStyle(
//                             fontWeight: FontWeight.w800, fontSize: 13.5)),
//                     const SizedBox(height: 2),
//                     Text(formatRupeesShort(card.askingPrice),
//                         style: const TextStyle(
//                             fontWeight: FontWeight.w900,
//                             fontSize: 15,
//                             color: AppColors.royalBlueDark)),
//                     const SizedBox(height: 3),
//                     Row(children: [
//                       const Icon(Icons.place_outlined,
//                           size: 14, color: AppColors.textSecondary),
//                       const SizedBox(width: 3),
//                       Expanded(
//                         child: Text(
//                           card.distanceKm == null
//                               ? card.locality
//                               : '${card.locality} · ${formatDecimal(card.distanceKm!, 1)} km',
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                           style: const TextStyle(
//                               fontSize: 12, color: AppColors.textSecondary),
//                         ),
//                       ),
//                     ]),
//                     const SizedBox(height: 2),
//                     Text('${formatArea(card.areaSqFt)} sq ft',
//                         style: const TextStyle(
//                             fontSize: 12, color: AppColors.textSecondary)),
//                   ],
//                 ),
//               ),
//               const Spacer(),
//               Padding(
//                 padding: const EdgeInsets.fromLTRB(6, 0, 6, 6),
//                 child: Row(children: [
//                   Expanded(
//                     child: TextButton.icon(
//                       onPressed:
//                           card.hasLocation ? () => _showMap(context) : null,
//                       icon: const Icon(Icons.map_outlined, size: 16),
//                       label: const Text('Location'),
//                     ),
//                   ),
//                   Expanded(
//                     child: FilledButton(
//                       onPressed: onOpen,
//                       style: FilledButton.styleFrom(
//                           padding: const EdgeInsets.symmetric(horizontal: 8)),
//                       child: const Text('View'),
//                     ),
//                   ),
//                 ]),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   void _showMap(BuildContext context) {
//     showModalBottomSheet<void>(
//       context: context,
//       isScrollControlled: true,
//       showDragHandle: true,
//       builder: (ctx) => SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(card.title,
//                   style: const TextStyle(
//                       fontWeight: FontWeight.w800, fontSize: 16)),
//               const SizedBox(height: 2),
//               Text(card.locality,
//                   style: const TextStyle(color: AppColors.textSecondary)),
//               const SizedBox(height: 12),
//               LocationPreviewMap(
//                 latitude: card.latitude!,
//                 longitude: card.longitude!,
//                 title: card.title,
//                 height: 260,
//               ),
//               const SizedBox(height: 12),
//               Row(children: [
//                 Expanded(
//                   child: OutlinedButton.icon(
//                     onPressed: () => _launch(
//                         'https://www.google.com/maps/search/?api=1&query=${card.latitude},${card.longitude}'),
//                     icon: const Icon(Icons.map_outlined, size: 18),
//                     label: const Text('Open in Google Maps'),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: FilledButton.icon(
//                     onPressed: () => _launch(
//                         'https://www.google.com/maps/dir/?api=1&destination=${card.latitude},${card.longitude}'),
//                     icon: const Icon(Icons.directions_rounded, size: 18),
//                     label: const Text('Directions'),
//                   ),
//                 ),
//               ]),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Future<void> _launch(String url) async {
//     try {
//       await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
//     } catch (_) {}
//   }
// }


import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/utils/number_format.dart';
import '../../../core/widgets/property_image.dart';
import '../../maps/data/location_preview_map.dart';
import '../models/ai_property_card.dart';

class AiPropertyCards extends StatelessWidget {
  const AiPropertyCards({
    super.key,
    required this.cards,
    required this.onOpen,
  });

  final List<AiPropertyCard> cards;
  final void Function(AiPropertyCard card) onOpen;

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 292,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: cards.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) => _AiPropertyCardTile(
          card: cards[i],
          onOpen: () => onOpen(cards[i]),
        ),
      ),
    );
  }
}

class _AiPropertyCardTile extends StatelessWidget {
  const _AiPropertyCardTile({required this.card, required this.onOpen});

  final AiPropertyCard card;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onOpen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(children: [
                PropertyImage(
                  source: card.imageUrl,
                  width: 240,
                  height: 128,
                ),
                if (card.verified)
                  Positioned(
                    left: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child:
                      const Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.verified_rounded,
                            size: 12, color: Colors.white),
                        SizedBox(width: 3),
                        Text('Verified',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700)),
                      ]),
                    ),
                  ),
                if (card.imageCount > 1)
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.photo_library_outlined,
                            size: 11, color: Colors.white),
                        const SizedBox(width: 3),
                        Text('${card.imageCount}',
                            style: const TextStyle(
                                color: Colors.white, fontSize: 10.5)),
                      ]),
                    ),
                  ),
              ]),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(card.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 13.5)),
                    const SizedBox(height: 2),
                    Text(
                        card.isRent
                            ? '${formatRupees(card.askingPrice)}/mo'
                            : formatRupeesShort(card.askingPrice),
                        style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                            color: AppColors.royalBlueDark)),
                    const SizedBox(height: 3),
                    Row(children: [
                      const Icon(Icons.place_outlined,
                          size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          card.distanceKm == null
                              ? card.locality
                              : '${card.locality} · ${formatDecimal(card.distanceKm!, 1)} km',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 2),
                    Text('${formatArea(card.areaSqFt)} sq ft',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 0, 6, 6),
                child: Row(children: [
                  Expanded(
                    child: TextButton.icon(
                      onPressed:
                      card.hasLocation ? () => _showMap(context) : null,
                      icon: const Icon(Icons.map_outlined, size: 16),
                      label: const Text('Location'),
                    ),
                  ),
                  Expanded(
                    child: FilledButton(
                      onPressed: onOpen,
                      style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8)),
                      child: const Text('View'),
                    ),
                  ),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMap(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(card.title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 2),
              Text(card.locality,
                  style: const TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 12),
              LocationPreviewMap(
                latitude: card.latitude!,
                longitude: card.longitude!,
                title: card.title,
                height: 260,
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _launch(
                        'https://www.google.com/maps/search/?api=1&query=${card.latitude},${card.longitude}'),
                    icon: const Icon(Icons.map_outlined, size: 18),
                    label: const Text('Open in Google Maps'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _launch(
                        'https://www.google.com/maps/dir/?api=1&destination=${card.latitude},${card.longitude}'),
                    icon: const Icon(Icons.directions_rounded, size: 18),
                    label: const Text('Directions'),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _launch(String url) async {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {}
  }
}

