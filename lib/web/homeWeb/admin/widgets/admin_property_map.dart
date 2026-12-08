// import 'package:flutter/material.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart' as gm;
// import 'package:indo_estate/core/config/map_config.dart';
// import 'package:indo_estate/features/maps/data/map_helpers.dart';
// import 'package:latlong2/latlong.dart';
//
// import '../models/admin_models.dart';
// import 'admin_widgets.dart';
//
// class AdminPropertyMap extends StatefulWidget {
//   const AdminPropertyMap(
//       {super.key, required this.properties, this.height = 380, this.onOpen});
//
//   final List<AdminProperty> properties;
//   final VoidCallback? onOpen;
//   final double height;
//
//   @override
//   State<AdminPropertyMap> createState() => _AdminPropertyMapState();
// }
//
// class _AdminPropertyMapState extends State<AdminPropertyMap> {
//   gm.GoogleMapController? _controller;
//   PropertyMapType _type = PropertyMapType.hybrid;
//   AdminProperty? _selected;
//
//   Color _color(String status) => switch (status) {
//         'Verified' => const Color(0xFF278B4A),
//         'Rejected' => const Color(0xFFE34B4B),
//         'Needs Information' => const Color(0xFF8A5AD6),
//         _ => const Color(0xFFE18A24),
//       };
//
//   double _hue(String status) => switch (status) {
//         'Verified' => gm.BitmapDescriptor.hueGreen,
//         'Rejected' => gm.BitmapDescriptor.hueRed,
//         'Needs Information' => gm.BitmapDescriptor.hueViolet,
//         _ => gm.BitmapDescriptor.hueOrange,
//       };
//
//   List<AdminProperty> get _pinned => widget.properties
//       .where((p) => isValidCoordinate(p.latitude, p.longitude))
//       .toList();
//
//   void _fit() {
//     fitCameraTo(
//       _controller,
//       [for (final p in _pinned) LatLng(p.latitude!, p.longitude!)],
//       padding: 50,
//       singleZoom: 14,
//     );
//   }
//
//   @override
//   void didUpdateWidget(covariant AdminPropertyMap old) {
//     super.didUpdateWidget(old);
//     if (old.properties.length != widget.properties.length) {
//       WidgetsBinding.instance.addPostFrameCallback((_) => _fit());
//     }
//   }
//
//   @override
//   void dispose() {
//     _controller?.dispose();
//     super.dispose();
//   }
//
//   Set<gm.Marker> _markers(List<AdminProperty> pins) => {
//         for (final p in pins)
//           gm.Marker(
//             markerId: gm.MarkerId(p.id),
//             position: gm.LatLng(p.latitude!, p.longitude!),
//             icon: gm.BitmapDescriptor.defaultMarkerWithHue(_hue(p.status)),
//             infoWindow: gm.InfoWindow(title: p.title, snippet: p.status),
//             onTap: () {
//               setState(() => _selected = p);
//               _controller?.animateCamera(gm.CameraUpdate.newLatLngZoom(
//                   gm.LatLng(p.latitude!, p.longitude!), 16));
//             },
//           ),
//       };
//
//   @override
//   Widget build(BuildContext context) {
//     final pins = _pinned;
//     final start = pins.isEmpty
//         ? MapConfig.fallbackCenter
//         : LatLng(pins.first.latitude!, pins.first.longitude!);
//
//     return ClipRRect(
//       borderRadius: BorderRadius.circular(14),
//       child: SizedBox(
//         height: widget.height,
//         child: Stack(children: [
//           gm.GoogleMap(
//             initialCameraPosition: gm.CameraPosition(
//                 target: start.toGoogle(), zoom: pins.isEmpty ? 6.5 : 9),
//             mapType: _type.googleType,
//             markers: _markers(pins),
//             onMapCreated: (c) {
//               _controller = c;
//               WidgetsBinding.instance.addPostFrameCallback((_) => _fit());
//             },
//             onTap: (_) => setState(() => _selected = null),
//             zoomControlsEnabled: true,
//             mapToolbarEnabled: false,
//             myLocationButtonEnabled: false,
//             buildingsEnabled: true,
//             padding: EdgeInsets.only(bottom: _selected == null ? 0 : 72),
//           ),
//           Positioned(
//             right: 10,
//             top: 10,
//             child: Column(children: [
//               _Btn(Icons.zoom_out_map_rounded, 'Show all', _fit),
//               const SizedBox(height: 8),
//               _Btn(_type.icon, 'Map type', () async {
//                 final t = await pickMapType(context, _type);
//                 if (t != null && mounted) setState(() => _type = t);
//               }),
//             ]),
//           ),
//           Positioned(
//             left: 10,
//             top: 10,
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//               decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(20),
//                   boxShadow: const [
//                     BoxShadow(color: Colors.black26, blurRadius: 4)
//                   ]),
//               child: Row(mainAxisSize: MainAxisSize.min, children: [
//                 for (final s in const [
//                   'Verified',
//                   'Pending',
//                   'Needs Information',
//                   'Rejected',
//                 ]) ...[
//                   Icon(Icons.circle, size: 10, color: _color(s)),
//                   const SizedBox(width: 4),
//                   Text(s == 'Needs Information' ? 'Needs info' : s,
//                       style: const TextStyle(
//                           fontSize: 10, fontWeight: FontWeight.w700)),
//                   const SizedBox(width: 8),
//                 ],
//               ]),
//             ),
//           ),
//           if (_selected != null)
//             Positioned(
//               left: 10,
//               right: 10,
//               bottom: 10,
//               child: Material(
//                 color: Colors.white,
//                 elevation: 4,
//                 borderRadius: BorderRadius.circular(12),
//                 child: Padding(
//                   padding: const EdgeInsets.all(10),
//                   child: Row(children: [
//                     Expanded(
//                       child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(_selected!.title,
//                                 maxLines: 1,
//                                 overflow: TextOverflow.ellipsis,
//                                 style: const TextStyle(
//                                     fontWeight: FontWeight.w900, fontSize: 13)),
//                             Text(
//                                 '${_selected!.location} • ${formatAdminMoney(_selected!.price)}',
//                                 maxLines: 1,
//                                 overflow: TextOverflow.ellipsis,
//                                 style: const TextStyle(
//                                     fontSize: 11, color: adminStone)),
//                           ]),
//                     ),
//                     AdminStatus(_selected!.status),
//                     IconButton(
//                       tooltip: 'Open in Google Maps',
//                       icon: const Icon(Icons.open_in_new_rounded, size: 18),
//                       onPressed: () => openInGoogleMaps(
//                           LatLng(_selected!.latitude!, _selected!.longitude!)),
//                     ),
//                     if (widget.onOpen != null)
//                       TextButton(
//                           onPressed: widget.onOpen,
//                           child: const Text('Manage')),
//                   ]),
//                 ),
//               ),
//             ),
//           if (pins.isEmpty)
//             const Center(
//                 child: Material(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.all(Radius.circular(12)),
//                     child: Padding(
//                         padding: EdgeInsets.all(14),
//                         child: Text('No properties with a GPS pin yet.')))),
//         ]),
//       ),
//     );
//   }
// }
//
// class _Btn extends StatelessWidget {
//   const _Btn(this.icon, this.tip, this.onTap);
//
//   final IconData icon;
//   final String tip;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) => Tooltip(
//         message: tip,
//         child: Material(
//           color: Colors.white,
//           elevation: 3,
//           shape: const CircleBorder(),
//           child: InkWell(
//             customBorder: const CircleBorder(),
//             onTap: onTap,
//             child: SizedBox(
//                 width: 38,
//                 height: 38,
//                 child: Icon(icon, color: adminBlue, size: 20)),
//           ),
//         ),
//       );
// }

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gm;
import 'package:indo_estate/core/config/map_config.dart';
import 'package:indo_estate/features/maps/data/map_helpers.dart';
import 'package:latlong2/latlong.dart';

import '../models/admin_models.dart';
import 'admin_widgets.dart';

class AdminPropertyMap extends StatefulWidget {
  const AdminPropertyMap(
      {super.key, required this.properties, this.height = 380, this.onOpen});

  final List<AdminProperty> properties;
  final VoidCallback? onOpen;
  final double height;

  @override
  State<AdminPropertyMap> createState() => _AdminPropertyMapState();
}

class _AdminPropertyMapState extends State<AdminPropertyMap> {
  gm.GoogleMapController? _controller;
  PropertyMapType _type = PropertyMapType.hybrid;
  AdminProperty? _selected;

  Color _color(String status) => switch (status) {
        'Verified' || 'Published' => const Color(0xFF278B4A),
        'Rejected' => const Color(0xFFE34B4B),
        'Needs Information' => const Color(0xFF8A5AD6),
        _ => const Color(0xFFE18A24),
      };

  double _hue(String status) => switch (status) {
        'Verified' || 'Published' => gm.BitmapDescriptor.hueGreen,
        'Rejected' => gm.BitmapDescriptor.hueRed,
        'Needs Information' => gm.BitmapDescriptor.hueViolet,
        _ => gm.BitmapDescriptor.hueOrange,
      };

  List<AdminProperty> get _pinned => widget.properties
      .where((p) => isValidCoordinate(p.latitude, p.longitude))
      .toList();

  void _fit() {
    fitCameraTo(
      _controller,
      [for (final p in _pinned) LatLng(p.latitude!, p.longitude!)],
      padding: 50,
      singleZoom: 14,
    );
  }

  @override
  void didUpdateWidget(covariant AdminPropertyMap old) {
    super.didUpdateWidget(old);
    if (old.properties.length != widget.properties.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _fit());
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Set<gm.Marker> _markers(List<AdminProperty> pins) => {
        for (final p in pins)
          gm.Marker(
            markerId: gm.MarkerId(p.id),
            position: gm.LatLng(p.latitude!, p.longitude!),
            icon: gm.BitmapDescriptor.defaultMarkerWithHue(_hue(p.status)),
            infoWindow: gm.InfoWindow(title: p.title, snippet: p.status),
            onTap: () {
              setState(() => _selected = p);
              _controller?.animateCamera(gm.CameraUpdate.newLatLngZoom(
                  gm.LatLng(p.latitude!, p.longitude!), 16));
            },
          ),
      };

  @override
  Widget build(BuildContext context) {
    final pins = _pinned;
    final start = pins.isEmpty
        ? MapConfig.fallbackCenter
        : LatLng(pins.first.latitude!, pins.first.longitude!);

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: widget.height,
        child: Stack(children: [
          gm.GoogleMap(
            initialCameraPosition: gm.CameraPosition(
                target: start.toGoogle(), zoom: pins.isEmpty ? 6.5 : 9),
            mapType: _type.googleType,
            markers: _markers(pins),
            onMapCreated: (c) {
              _controller = c;
              WidgetsBinding.instance.addPostFrameCallback((_) => _fit());
            },
            onTap: (_) => setState(() => _selected = null),
            zoomControlsEnabled: true,
            mapToolbarEnabled: false,
            myLocationButtonEnabled: false,
            buildingsEnabled: true,
            padding: EdgeInsets.only(bottom: _selected == null ? 0 : 72),
          ),
          Positioned(
            right: 10,
            top: 10,
            child: Column(children: [
              _Btn(Icons.zoom_out_map_rounded, 'Show all', _fit),
              const SizedBox(height: 8),
              _Btn(_type.icon, 'Map type', () async {
                final t = await pickMapType(context, _type);
                if (t != null && mounted) setState(() => _type = t);
              }),
            ]),
          ),
          Positioned(
            left: 10,
            top: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 4)
                  ]),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                for (final s in const [
                  'Published',
                  'Verified',
                  'Pending',
                  'Needs Information',
                  'Rejected',
                ]) ...[
                  Icon(Icons.circle, size: 10, color: _color(s)),
                  const SizedBox(width: 4),
                  Text(s == 'Needs Information' ? 'Needs info' : s,
                      style: const TextStyle(
                          fontSize: 10, fontWeight: FontWeight.w700)),
                  const SizedBox(width: 8),
                ],
              ]),
            ),
          ),
          if (_selected != null)
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Material(
                color: Colors.white,
                elevation: 4,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(children: [
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_selected!.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w900, fontSize: 13)),
                            Text(
                                '${_selected!.location} • ${formatAdminMoney(_selected!.price)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 11, color: adminStone)),
                          ]),
                    ),
                    AdminStatus(_selected!.status),
                    IconButton(
                      tooltip: 'Open in Google Maps',
                      icon: const Icon(Icons.open_in_new_rounded, size: 18),
                      onPressed: () => openInGoogleMaps(
                          LatLng(_selected!.latitude!, _selected!.longitude!)),
                    ),
                    if (widget.onOpen != null)
                      TextButton(
                          onPressed: widget.onOpen,
                          child: const Text('Manage')),
                  ]),
                ),
              ),
            ),
          if (pins.isEmpty)
            const Center(
                child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                    child: Padding(
                        padding: EdgeInsets.all(14),
                        child: Text('No properties with a GPS pin yet.')))),
        ]),
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  const _Btn(this.icon, this.tip, this.onTap);

  final IconData icon;
  final String tip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tip,
        child: Material(
          color: Colors.white,
          elevation: 3,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
                width: 38,
                height: 38,
                child: Icon(icon, color: adminBlue, size: 20)),
          ),
        ),
      );
}
