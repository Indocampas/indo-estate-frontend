import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gm;
import 'package:indo_estate/features/maps/data/map_helpers.dart';
import 'package:latlong2/latlong.dart';


class LocationPreviewMap extends StatefulWidget {
  const LocationPreviewMap({
    super.key,
    required this.latitude,
    required this.longitude,
    this.title,
    this.height = 220,
  });

  final double latitude;
  final double longitude;
  final String? title;
  final double height;

  @override
  State<LocationPreviewMap> createState() => _LocationPreviewMapState();
}

class _LocationPreviewMapState extends State<LocationPreviewMap> {
  PropertyMapType _type = PropertyMapType.hybrid;

  LatLng get _point => LatLng(widget.latitude, widget.longitude);

  @override
  Widget build(BuildContext context) {
    if (!isValidCoordinate(widget.latitude, widget.longitude)) {
      return const SizedBox.shrink();
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          height: widget.height,
          child: Stack(children: [
            gm.GoogleMap(
              key: ValueKey('${widget.latitude},${widget.longitude},$_type'),
              initialCameraPosition:
              gm.CameraPosition(target: _point.toGoogle(), zoom: 17),
              mapType: _type.googleType,
              markers: {
                gm.Marker(
                  markerId: const gm.MarkerId('pin'),
                  position: _point.toGoogle(),
                  infoWindow: gm.InfoWindow(title: widget.title),
                ),
              },
              zoomControlsEnabled: true,
              mapToolbarEnabled: false,
              myLocationButtonEnabled: false,
              buildingsEnabled: true,
              gestureRecognizers: {
                Factory<OneSequenceGestureRecognizer>(
                        () => EagerGestureRecognizer()),
              },
            ),
            Positioned(
              top: 8,
              left: 8,
              child: Material(
                color: Colors.white,
                elevation: 3,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () async {
                    final t = await pickMapType(context, _type);
                    if (t != null && mounted) setState(() => _type = t);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(_type.icon, size: 15, color: Colors.blue),
                      const SizedBox(width: 5),
                      Text(_type.label,
                          style: const TextStyle(
                              fontSize: 11.5, fontWeight: FontWeight.w800)),
                    ]),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
      const SizedBox(height: 8),
      Wrap(spacing: 8, children: [
        OutlinedButton.icon(
          onPressed: () => openInGoogleMaps(_point),
          icon: const Icon(Icons.map_outlined, size: 16),
          label: const Text('Open in Google Maps'),
        ),
        TextButton.icon(
          onPressed: () => openDirections(_point),
          icon: const Icon(Icons.directions_rounded, size: 16),
          label: const Text('Directions'),
        ),
      ]),
    ]);
  }
}
