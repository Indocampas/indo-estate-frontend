// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:go_router/go_router.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart' as gm;
// import 'package:indo_estate/core/config/map_config.dart';
// import 'package:indo_estate/features/maps/data/map_helpers.dart';
// import 'package:latlong2/latlong.dart';
//
// import '../../../app/router/app_router.dart';
// import '../../../app/theme/app_colors.dart';
// import '../../../core/utils/number_format.dart';
// import '../../../core/widgets/property_image.dart';
// import '../../favourites/data/favourites_provider.dart';
// import '../../properties/data/nearby_listings_provider.dart';
// import '../../properties/data/property_api_repository.dart';
// import '../../properties/models/listing_summary.dart';
// import '../../properties/models/property_category.dart';
// import '../../properties/presentation/listing_card.dart';
//
// class MapViewTab extends ConsumerStatefulWidget {
//   const MapViewTab({super.key});
//
//   @override
//   ConsumerState<MapViewTab> createState() => _MapViewTabState();
// }
//
// class _MapViewTabState extends ConsumerState<MapViewTab> {
//   final PageController _pages = PageController(viewportFraction: .88);
//   gm.GoogleMapController? _map;
//
//   final Map<String, gm.BitmapDescriptor> _icons = {};
//   final Set<String> _loadingIcons = {};
//
//   bool _showMap = true;
//   bool _locating = false;
//   bool _fitted = false;
//   String? _selectedId;
//   bool _hasMyLocation = false;
//   PropertyMapType _type = PropertyMapType.hybrid;
//
//   @override
//   void dispose() {
//     _pages.dispose();
//     _map?.dispose();
//     super.dispose();
//   }
//
//   Color _pinColor(PropertyCategory c) => switch (c) {
//         PropertyCategory.agriculturalLand => AppColors.green,
//         PropertyCategory.housesVillas => AppColors.error,
//         PropertyCategory.apartmentsFlats => const Color(0xFF5B5BD6),
//         PropertyCategory.residentialPlots => const Color(0xFF00897B),
//         PropertyCategory.commercial => const Color(0xFFEF6C00),
//         PropertyCategory.industrial => const Color(0xFF6D4C41),
//       };
//
//   String _iconKey(ListingSummary l, bool selected) =>
//       '${formatRupeesShort(l.askingPrice)}|${_pinColor(l.category).toARGB32()}|$selected';
//
//   void _ensureIcons(List<ListingSummary> listings) {
//     for (final l in listings) {
//       final selected = l.id == _selectedId;
//       final key = _iconKey(l, selected);
//       if (_icons.containsKey(key) || !_loadingIcons.add(key)) continue;
//       MapMarkers.pricePill(
//         text: formatRupeesShort(l.askingPrice),
//         color: _pinColor(l.category),
//         selected: selected,
//       ).then((icon) {
//         if (!mounted) return;
//         setState(() => _icons[key] = icon);
//       });
//     }
//   }
//
//   Set<gm.Marker> _markers(List<ListingSummary> listings) {
//     return {
//       for (var i = 0; i < listings.length; i++)
//         gm.Marker(
//           markerId: gm.MarkerId(listings[i].id),
//           position: gm.LatLng(listings[i].latitude, listings[i].longitude),
//           anchor: const Offset(.5, 1),
//           icon: _icons[_iconKey(listings[i], listings[i].id == _selectedId)] ??
//               gm.BitmapDescriptor.defaultMarkerWithHue(
//                   hueOf(_pinColor(listings[i].category))),
//           zIndex: listings[i].id == _selectedId ? 2 : 1,
//           onTap: () => _select(listings, i),
//         ),
//     };
//   }
//
//   Set<gm.Polygon> _boundary(ListingSummary? selected) {
//     final pts = selected?.boundaryPoints ?? const <LatLng>[];
//     if (pts.length < 3) return const {};
//     return {
//       gm.Polygon(
//         polygonId: gm.PolygonId('boundary-${selected!.id}'),
//         points: [for (final p in pts) p.toGoogle()],
//         fillColor: AppColors.green.withValues(alpha: .28),
//         strokeColor: Colors.white,
//         strokeWidth: 3,
//       ),
//     };
//   }
//
//   void _zoomBy(double d) => _map?.animateCamera(gm.CameraUpdate.zoomBy(d));
//
//   void _fitToListings(List<ListingSummary> listings) {
//     fitCameraTo(
//       _map,
//       [for (final l in listings) LatLng(l.latitude, l.longitude)],
//       padding: 70,
//       singleZoom: 15,
//     );
//   }
//
//   void _select(List<ListingSummary> listings, int index,
//       {bool movePage = true}) {
//     if (index < 0 || index >= listings.length) return;
//     final l = listings[index];
//     setState(() => _selectedId = l.id);
//
//     final pts = l.boundaryPoints;
//     if (pts.length >= 3) {
//       fitCameraTo(_map, pts, padding: 80, singleZoom: 18);
//     } else {
//       _map?.animateCamera(gm.CameraUpdate.newLatLngZoom(
//           gm.LatLng(l.latitude, l.longitude), 17));
//     }
//     if (movePage && _pages.hasClients) {
//       _pages.animateToPage(index,
//           duration: const Duration(milliseconds: 260), curve: Curves.easeOut);
//     }
//   }
//
//   Future<void> _showMyLocation() async {
//     setState(() => _locating = true);
//     try {
//       ref.invalidate(buyerPositionProvider);
//       final pos = await ref.read(buyerPositionProvider.future);
//       if (!mounted) return;
//       setState(() => _hasMyLocation = true);
//       await _map?.animateCamera(gm.CameraUpdate.newLatLngZoom(
//           gm.LatLng(pos.latitude, pos.longitude), 15));
//     } catch (e) {
//       if (!mounted) return;
//       final msg = e.toString().replaceFirst('Exception: ', '');
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(
//         content: Text(msg),
//         action: msg.toLowerCase().contains('blocked')
//             ? const SnackBarAction(
//                 label: 'Settings', onPressed: Geolocator.openAppSettings)
//             : null,
//       ));
//     } finally {
//       if (mounted) setState(() => _locating = false);
//     }
//   }
//
//   Future<void> _pickStyle() async {
//     final t = await pickMapType(context, _type);
//     if (t != null && mounted) setState(() => _type = t);
//   }
//
//   void _setShowMap(bool value) {
//     setState(() {
//       _showMap = value;
//       if (!value) {
//         _map = null;
//         _fitted = false;
//       }
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final listingsAsync = ref.watch(publicListingsProvider);
//     final position = ref.watch(buyerPositionProvider).valueOrNull;
//     if (position != null) _hasMyLocation = true;
//
//     final listings = (listingsAsync.valueOrNull ?? const <ListingSummary>[])
//         .where((l) => isValidCoordinate(l.latitude, l.longitude))
//         .toList();
//
//     if (_showMap) _ensureIcons(listings);
//
//     final top = MediaQuery.of(context).padding.top;
//
//     return Stack(children: [
//       Positioned.fill(
//         child: _showMap ? _buildMap(listings, top) : _buildList(listings, top),
//       ),
//       if (listingsAsync.isLoading)
//         const Positioned(
//             left: 0,
//             right: 0,
//             top: 0,
//             child: LinearProgressIndicator(minHeight: 3)),
//       Positioned(
//         left: 12,
//         right: 12,
//         top: top + 8,
//         child: Row(children: [
//           Expanded(
//             child: Material(
//               color: Colors.white,
//               elevation: 4,
//               shadowColor: Colors.black38,
//               borderRadius: BorderRadius.circular(30),
//               child: Padding(
//                 padding: const EdgeInsets.all(4),
//                 child: Row(children: [
//                   _SegButton(
//                       label: 'Map',
//                       icon: Icons.map_rounded,
//                       selected: _showMap,
//                       onTap: () => _setShowMap(true)),
//                   _SegButton(
//                       label: 'List (${listings.length})',
//                       icon: Icons.view_list_rounded,
//                       selected: !_showMap,
//                       onTap: () => _setShowMap(false)),
//                 ]),
//               ),
//             ),
//           ),
//           if (_showMap) ...[
//             const SizedBox(width: 8),
//             Material(
//               color: Colors.white,
//               elevation: 4,
//               shadowColor: Colors.black38,
//               borderRadius: BorderRadius.circular(30),
//               child: InkWell(
//                 borderRadius: BorderRadius.circular(30),
//                 onTap: _pickStyle,
//                 child: Padding(
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//                   child: Row(mainAxisSize: MainAxisSize.min, children: [
//                     const Icon(Icons.layers_rounded,
//                         size: 18, color: AppColors.royalBlue),
//                     const SizedBox(width: 6),
//                     Text(_type.label,
//                         style: const TextStyle(
//                             fontWeight: FontWeight.w800, fontSize: 13)),
//                   ]),
//                 ),
//               ),
//             ),
//           ],
//         ]),
//       ),
//       if (listingsAsync.hasError)
//         Positioned(
//           left: 12,
//           right: 12,
//           top: top + 64,
//           child: Material(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(12),
//             child: Padding(
//               padding: const EdgeInsets.all(10),
//               child: Row(children: [
//                 Expanded(
//                     child: Text(
//                         'Could not load properties: ${listingsAsync.error}',
//                         style: const TextStyle(fontSize: 12))),
//                 TextButton(
//                     onPressed: () => ref.invalidate(publicListingsProvider),
//                     child: const Text('Retry')),
//               ]),
//             ),
//           ),
//         ),
//       if (_showMap)
//         Positioned(
//           right: 12,
//           top: top + 70,
//           child: Column(children: [
//             _MapRoundButton(icon: Icons.add_rounded, onTap: () => _zoomBy(1)),
//             const SizedBox(height: 8),
//             _MapRoundButton(
//                 icon: Icons.remove_rounded, onTap: () => _zoomBy(-1)),
//             const SizedBox(height: 8),
//             _MapRoundButton(
//                 icon: Icons.zoom_out_map_rounded,
//                 tooltip: 'Show all properties',
//                 onTap: () => _fitToListings(listings)),
//             const SizedBox(height: 8),
//             _MapRoundButton(
//                 icon: Icons.my_location_rounded,
//                 tooltip: 'My location',
//                 busy: _locating,
//                 onTap: _locating ? null : _showMyLocation),
//           ]),
//         ),
//       if (_showMap && listings.isNotEmpty)
//         Positioned(
//           left: 0,
//           right: 0,
//           bottom: 14,
//           height: 132,
//           child: PageView.builder(
//             controller: _pages,
//             itemCount: listings.length,
//             onPageChanged: (i) => _select(listings, i, movePage: false),
//             itemBuilder: (context, i) => Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 5),
//               child: _MapCard(
//                 listing: listings[i],
//                 selected: listings[i].id == _selectedId,
//                 onTap: () =>
//                     context.push(AppRoutes.propertyDetailsPath(listings[i].id)),
//               ),
//             ),
//           ),
//         ),
//       if (_showMap && listings.isEmpty && !listingsAsync.isLoading)
//         const Positioned(
//           left: 24,
//           right: 24,
//           bottom: 40,
//           child: Material(
//             color: Colors.white,
//             elevation: 4,
//             borderRadius: BorderRadius.all(Radius.circular(16)),
//             child: Padding(
//               padding: EdgeInsets.all(16),
//               child: Text(
//                 'No properties with a map pin yet.',
//                 textAlign: TextAlign.center,
//               ),
//             ),
//           ),
//         ),
//     ]);
//   }
//
//   Widget _buildList(List<ListingSummary> listings, double top) {
//     if (listings.isEmpty) {
//       return const Center(child: Text('No properties available yet.'));
//     }
//     return Container(
//       color: AppColors.background,
//       child: ListView.separated(
//         padding: EdgeInsets.fromLTRB(16, top + 72, 16, 16),
//         itemCount: listings.length,
//         separatorBuilder: (_, __) => const SizedBox(height: 12),
//         itemBuilder: (context, i) => ListingCard(
//           listing: listings[i],
//           onTap: () =>
//               context.push(AppRoutes.propertyDetailsPath(listings[i].id)),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildMap(List<ListingSummary> listings, double top) {
//     ListingSummary? selected;
//     for (final l in listings) {
//       if (l.id == _selectedId) selected = l;
//     }
//
//     final start = listings.isNotEmpty
//         ? LatLng(listings.first.latitude, listings.first.longitude)
//         : MapConfig.fallbackCenter;
//
//     return gm.GoogleMap(
//       initialCameraPosition: gm.CameraPosition(
//         target: start.toGoogle(),
//         zoom: listings.isNotEmpty ? 11 : 7,
//       ),
//       mapType: _type.googleType,
//       markers: _markers(listings),
//       polygons: _boundary(selected),
//       onMapCreated: (c) {
//         _map = c;
//         if (listings.isNotEmpty && !_fitted) {
//           _fitted = true;
//           WidgetsBinding.instance
//               .addPostFrameCallback((_) => _fitToListings(listings));
//         }
//       },
//       onTap: (_) => setState(() => _selectedId = null),
//       myLocationEnabled: _hasMyLocation,
//       myLocationButtonEnabled: false,
//       zoomControlsEnabled: false,
//       mapToolbarEnabled: false,
//       compassEnabled: true,
//       buildingsEnabled: true,
//       tiltGesturesEnabled: true,
//       rotateGesturesEnabled: true,
//       minMaxZoomPreference: const gm.MinMaxZoomPreference(3, 21),
//       padding: EdgeInsets.only(top: top + 64, bottom: 160),
//     );
//   }
// }
//
// class _MapCard extends ConsumerWidget {
//   const _MapCard(
//       {required this.listing, required this.selected, required this.onTap});
//
//   final ListingSummary listing;
//   final bool selected;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final saved = ref.watch(favouritesProvider).contains(listing.id);
//     return Material(
//       color: Colors.white,
//       elevation: selected ? 8 : 4,
//       shadowColor: Colors.black45,
//       borderRadius: BorderRadius.circular(18),
//       clipBehavior: Clip.antiAlias,
//       child: InkWell(
//         onTap: onTap,
//         child: Row(children: [
//           SizedBox(
//             width: 112,
//             height: double.infinity,
//             child: PropertyImage(
//               source: listing.imageAsset,
//               icon: listing.category.icon,
//               fit: BoxFit.cover,
//             ),
//           ),
//           Expanded(
//             child: Padding(
//               padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Text(listing.title,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                           fontWeight: FontWeight.w800, fontSize: 14)),
//                   const SizedBox(height: 2),
//                   Text(listing.locality,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                           fontSize: 11.5, color: AppColors.textSecondary)),
//                   const SizedBox(height: 6),
//                   Text(formatRupeesShort(listing.askingPrice),
//                       style: const TextStyle(
//                           fontWeight: FontWeight.w900,
//                           fontSize: 16,
//                           color: AppColors.royalBlue)),
//                   Text(
//                       '${formatArea(listing.areaSqFt)} sq.ft'
//                       '${listing.verified ? '  •  Verified' : ''}',
//                       style: const TextStyle(fontSize: 11)),
//                 ],
//               ),
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.only(right: 4),
//             child: Icon(
//               saved ? Icons.favorite_rounded : Icons.chevron_right_rounded,
//               color: saved ? AppColors.error : AppColors.textSecondary,
//             ),
//           ),
//         ]),
//       ),
//     );
//   }
// }
//
// class _SegButton extends StatelessWidget {
//   const _SegButton({
//     required this.label,
//     required this.icon,
//     required this.selected,
//     required this.onTap,
//   });
//
//   final String label;
//   final IconData icon;
//   final bool selected;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) => Expanded(
//         child: GestureDetector(
//           behavior: HitTestBehavior.opaque,
//           onTap: onTap,
//           child: AnimatedContainer(
//             duration: const Duration(milliseconds: 160),
//             padding: const EdgeInsets.symmetric(vertical: 8),
//             decoration: BoxDecoration(
//               color: selected ? AppColors.royalBlue : Colors.transparent,
//               borderRadius: BorderRadius.circular(26),
//             ),
//             child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
//               Icon(icon,
//                   size: 16,
//                   color: selected ? Colors.white : AppColors.textSecondary),
//               const SizedBox(width: 5),
//               Text(label,
//                   style: TextStyle(
//                     fontWeight: FontWeight.w800,
//                     fontSize: 12.5,
//                     color: selected ? Colors.white : AppColors.textSecondary,
//                   )),
//             ]),
//           ),
//         ),
//       );
// }
//
// class _MapRoundButton extends StatelessWidget {
//   const _MapRoundButton({
//     required this.icon,
//     required this.onTap,
//     this.tooltip,
//     this.busy = false,
//   });
//
//   final IconData icon;
//   final VoidCallback? onTap;
//   final String? tooltip;
//   final bool busy;
//
//   @override
//   Widget build(BuildContext context) => Tooltip(
//         message: tooltip ?? '',
//         child: Material(
//           color: Colors.white,
//           elevation: 4,
//           shape: const CircleBorder(),
//           child: InkWell(
//             customBorder: const CircleBorder(),
//             onTap: onTap,
//             child: SizedBox(
//               width: 44,
//               height: 44,
//               child: busy
//                   ? const Padding(
//                       padding: EdgeInsets.all(12),
//                       child: CircularProgressIndicator(strokeWidth: 2.5))
//                   : Icon(icon, color: AppColors.textPrimary),
//             ),
//           ),
//         ),
//       );
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gm;
import 'package:indo_estate/core/config/map_config.dart';
import 'package:indo_estate/features/maps/data/map_helpers.dart';
import 'package:latlong2/latlong.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/number_format.dart';
import '../../../core/widgets/property_image.dart';
import '../../favourites/data/favourites_provider.dart';
import '../../properties/data/nearby_listings_provider.dart';
import '../../properties/data/property_api_repository.dart';
import '../../properties/models/listing_summary.dart';
import '../../properties/models/property_category.dart';
import '../../properties/presentation/listing_card.dart';

class MapViewTab extends ConsumerStatefulWidget {
  const MapViewTab({super.key});

  @override
  ConsumerState<MapViewTab> createState() => _MapViewTabState();
}

class _MapViewTabState extends ConsumerState<MapViewTab> {
  final PageController _pages = PageController(viewportFraction: .88);
  gm.GoogleMapController? _map;

  final Map<String, gm.BitmapDescriptor> _icons = {};
  final Set<String> _loadingIcons = {};

  bool _showMap = true;
  bool _locating = false;
  bool _fitted = false;
  String? _selectedId;
  bool _hasMyLocation = false;
  PropertyMapType _type = PropertyMapType.hybrid;

  @override
  void dispose() {
    _pages.dispose();
    _map?.dispose();
    super.dispose();
  }

  Color _pinColor(PropertyCategory c) => switch (c) {
        PropertyCategory.agriculturalLand => AppColors.green,
        PropertyCategory.housesVillas => AppColors.error,
        PropertyCategory.apartmentsFlats => const Color(0xFF5B5BD6),
        PropertyCategory.residentialPlots => const Color(0xFF00897B),
        PropertyCategory.commercial => const Color(0xFFEF6C00),
        PropertyCategory.industrial => const Color(0xFF6D4C41),
      };

  String _iconKey(ListingSummary l, bool selected) =>
      '${l.priceText}|${_pinColor(l.category).toARGB32()}|$selected';

  void _ensureIcons(List<ListingSummary> listings) {
    for (final l in listings) {
      final selected = l.id == _selectedId;
      final key = _iconKey(l, selected);
      if (_icons.containsKey(key) || !_loadingIcons.add(key)) continue;
      MapMarkers.pricePill(
        text: l.priceText,
        color: _pinColor(l.category),
        selected: selected,
      ).then((icon) {
        if (!mounted) return;
        setState(() => _icons[key] = icon);
      });
    }
  }

  Set<gm.Marker> _markers(List<ListingSummary> listings) {
    return {
      for (var i = 0; i < listings.length; i++)
        gm.Marker(
          markerId: gm.MarkerId(listings[i].id),
          position: gm.LatLng(listings[i].latitude, listings[i].longitude),
          anchor: const Offset(.5, 1),
          icon: _icons[_iconKey(listings[i], listings[i].id == _selectedId)] ??
              gm.BitmapDescriptor.defaultMarkerWithHue(
                  hueOf(_pinColor(listings[i].category))),
          zIndex: listings[i].id == _selectedId ? 2 : 1,
          onTap: () => _select(listings, i),
        ),
    };
  }

  Set<gm.Polygon> _boundary(ListingSummary? selected) {
    final pts = selected?.boundaryPoints ?? const <LatLng>[];
    if (pts.length < 3) return const {};
    return {
      gm.Polygon(
        polygonId: gm.PolygonId('boundary-${selected!.id}'),
        points: [for (final p in pts) p.toGoogle()],
        fillColor: AppColors.green.withValues(alpha: .28),
        strokeColor: Colors.white,
        strokeWidth: 3,
      ),
    };
  }

  void _zoomBy(double d) => _map?.animateCamera(gm.CameraUpdate.zoomBy(d));

  void _fitToListings(List<ListingSummary> listings) {
    fitCameraTo(
      _map,
      [for (final l in listings) LatLng(l.latitude, l.longitude)],
      padding: 70,
      singleZoom: 15,
    );
  }

  void _select(List<ListingSummary> listings, int index,
      {bool movePage = true}) {
    if (index < 0 || index >= listings.length) return;
    final l = listings[index];
    setState(() => _selectedId = l.id);

    final pts = l.boundaryPoints;
    if (pts.length >= 3) {
      fitCameraTo(_map, pts, padding: 80, singleZoom: 18);
    } else {
      _map?.animateCamera(gm.CameraUpdate.newLatLngZoom(
          gm.LatLng(l.latitude, l.longitude), 17));
    }
    if (movePage && _pages.hasClients) {
      _pages.animateToPage(index,
          duration: const Duration(milliseconds: 260), curve: Curves.easeOut);
    }
  }

  Future<void> _showMyLocation() async {
    setState(() => _locating = true);
    try {
      ref.invalidate(buyerPositionProvider);
      final pos = await ref.read(buyerPositionProvider.future);
      if (!mounted) return;
      setState(() => _hasMyLocation = true);
      await _map?.animateCamera(gm.CameraUpdate.newLatLngZoom(
          gm.LatLng(pos.latitude, pos.longitude), 15));
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg),
        action: msg.toLowerCase().contains('blocked')
            ? const SnackBarAction(
                label: 'Settings', onPressed: Geolocator.openAppSettings)
            : null,
      ));
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _pickStyle() async {
    final t = await pickMapType(context, _type);
    if (t != null && mounted) setState(() => _type = t);
  }

  void _setShowMap(bool value) {
    setState(() {
      _showMap = value;
      if (!value) {
        _map = null;
        _fitted = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final listingsAsync = ref.watch(publicListingsProvider);
    final position = ref.watch(buyerPositionProvider).valueOrNull;
    if (position != null) _hasMyLocation = true;

    final listings = (listingsAsync.valueOrNull ?? const <ListingSummary>[])
        .where((l) => isValidCoordinate(l.latitude, l.longitude))
        .toList();

    if (_showMap) _ensureIcons(listings);

    final top = MediaQuery.of(context).padding.top;

    return Stack(children: [
      Positioned.fill(
        child: _showMap ? _buildMap(listings, top) : _buildList(listings, top),
      ),
      if (listingsAsync.isLoading)
        const Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: LinearProgressIndicator(minHeight: 3)),
      Positioned(
        left: 12,
        right: 12,
        top: top + 8,
        child: Row(children: [
          Expanded(
            child: Material(
              color: Colors.white,
              elevation: 4,
              shadowColor: Colors.black38,
              borderRadius: BorderRadius.circular(30),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Row(children: [
                  _SegButton(
                      label: 'Map',
                      icon: Icons.map_rounded,
                      selected: _showMap,
                      onTap: () => _setShowMap(true)),
                  _SegButton(
                      label: 'List (${listings.length})',
                      icon: Icons.view_list_rounded,
                      selected: !_showMap,
                      onTap: () => _setShowMap(false)),
                ]),
              ),
            ),
          ),
          if (_showMap) ...[
            const SizedBox(width: 8),
            Material(
              color: Colors.white,
              elevation: 4,
              shadowColor: Colors.black38,
              borderRadius: BorderRadius.circular(30),
              child: InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: _pickStyle,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.layers_rounded,
                        size: 18, color: AppColors.royalBlue),
                    const SizedBox(width: 6),
                    Text(_type.label,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 13)),
                  ]),
                ),
              ),
            ),
          ],
        ]),
      ),
      if (listingsAsync.hasError)
        Positioned(
          left: 12,
          right: 12,
          top: top + 64,
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(children: [
                Expanded(
                    child: Text(
                        'Could not load properties: ${listingsAsync.error}',
                        style: const TextStyle(fontSize: 12))),
                TextButton(
                    onPressed: () => ref.invalidate(publicListingsProvider),
                    child: const Text('Retry')),
              ]),
            ),
          ),
        ),
      if (_showMap)
        Positioned(
          right: 12,
          top: top + 70,
          child: Column(children: [
            _MapRoundButton(icon: Icons.add_rounded, onTap: () => _zoomBy(1)),
            const SizedBox(height: 8),
            _MapRoundButton(
                icon: Icons.remove_rounded, onTap: () => _zoomBy(-1)),
            const SizedBox(height: 8),
            _MapRoundButton(
                icon: Icons.zoom_out_map_rounded,
                tooltip: 'Show all properties',
                onTap: () => _fitToListings(listings)),
            const SizedBox(height: 8),
            _MapRoundButton(
                icon: Icons.my_location_rounded,
                tooltip: 'My location',
                busy: _locating,
                onTap: _locating ? null : _showMyLocation),
          ]),
        ),
      if (_showMap && listings.isNotEmpty)
        Positioned(
          left: 0,
          right: 0,
          bottom: 14,
          height: 132,
          child: PageView.builder(
            controller: _pages,
            itemCount: listings.length,
            onPageChanged: (i) => _select(listings, i, movePage: false),
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: _MapCard(
                listing: listings[i],
                selected: listings[i].id == _selectedId,
                onTap: () =>
                    context.push(AppRoutes.propertyDetailsPath(listings[i].id)),
              ),
            ),
          ),
        ),
      if (_showMap && listings.isEmpty && !listingsAsync.isLoading)
        const Positioned(
          left: 24,
          right: 24,
          bottom: 40,
          child: Material(
            color: Colors.white,
            elevation: 4,
            borderRadius: BorderRadius.all(Radius.circular(16)),
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'No properties with a map pin yet.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
    ]);
  }

  Widget _buildList(List<ListingSummary> listings, double top) {
    if (listings.isEmpty) {
      return const Center(child: Text('No properties available yet.'));
    }
    return Container(
      color: AppColors.background,
      child: ListView.separated(
        padding: EdgeInsets.fromLTRB(16, top + 72, 16, 16),
        itemCount: listings.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, i) => ListingCard(
          listing: listings[i],
          onTap: () =>
              context.push(AppRoutes.propertyDetailsPath(listings[i].id)),
        ),
      ),
    );
  }

  Widget _buildMap(List<ListingSummary> listings, double top) {
    ListingSummary? selected;
    for (final l in listings) {
      if (l.id == _selectedId) selected = l;
    }

    final start = listings.isNotEmpty
        ? LatLng(listings.first.latitude, listings.first.longitude)
        : MapConfig.fallbackCenter;

    return gm.GoogleMap(
      initialCameraPosition: gm.CameraPosition(
        target: start.toGoogle(),
        zoom: listings.isNotEmpty ? 11 : 7,
      ),
      mapType: _type.googleType,
      markers: _markers(listings),
      polygons: _boundary(selected),
      onMapCreated: (c) {
        _map = c;
        if (listings.isNotEmpty && !_fitted) {
          _fitted = true;
          WidgetsBinding.instance
              .addPostFrameCallback((_) => _fitToListings(listings));
        }
      },
      onTap: (_) => setState(() => _selectedId = null),
      myLocationEnabled: _hasMyLocation,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
      compassEnabled: true,
      buildingsEnabled: true,
      tiltGesturesEnabled: true,
      rotateGesturesEnabled: true,
      minMaxZoomPreference: const gm.MinMaxZoomPreference(3, 21),
      padding: EdgeInsets.only(top: top + 64, bottom: 160),
    );
  }
}

class _MapCard extends ConsumerWidget {
  const _MapCard(
      {required this.listing, required this.selected, required this.onTap});

  final ListingSummary listing;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(favouritesProvider).contains(listing.id);
    return Material(
      color: Colors.white,
      elevation: selected ? 8 : 4,
      shadowColor: Colors.black45,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Row(children: [
          SizedBox(
            width: 112,
            height: double.infinity,
            child: PropertyImage(
              source: listing.imageAsset,
              icon: listing.category.icon,
              fit: BoxFit.cover,
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(listing.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(listing.locality,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 11.5, color: AppColors.textSecondary)),
                  const SizedBox(height: 6),
                  Text(listing.priceText,
                      style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          color: AppColors.royalBlue)),
                  Text(
                      '${formatArea(listing.areaSqFt)} sq.ft'
                      '${listing.verified ? '  •  Verified' : ''}',
                      style: const TextStyle(fontSize: 11)),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Icon(
              saved ? Icons.favorite_rounded : Icons.chevron_right_rounded,
              color: saved ? AppColors.error : AppColors.textSecondary,
            ),
          ),
        ]),
      ),
    );
  }
}

class _SegButton extends StatelessWidget {
  const _SegButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: selected ? AppColors.royalBlue : Colors.transparent,
              borderRadius: BorderRadius.circular(26),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon,
                  size: 16,
                  color: selected ? Colors.white : AppColors.textSecondary),
              const SizedBox(width: 5),
              Text(label,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                    color: selected ? Colors.white : AppColors.textSecondary,
                  )),
            ]),
          ),
        ),
      );
}

class _MapRoundButton extends StatelessWidget {
  const _MapRoundButton({
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.busy = false,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final bool busy;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip ?? '',
        child: Material(
          color: Colors.white,
          elevation: 4,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 44,
              height: 44,
              child: busy
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(strokeWidth: 2.5))
                  : Icon(icon, color: AppColors.textPrimary),
            ),
          ),
        ),
      );
}
