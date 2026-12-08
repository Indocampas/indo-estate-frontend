// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:flutter_map/flutter_map.dart';
// import 'package:latlong2/latlong.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
//
// import '../../../app/router/app_router.dart';
// import '../../../app/theme/app_colors.dart';
// import '../../../core/utils/number_format.dart';
// import '../../../core/utils/ui_helpers.dart';
// import '../../../core/widgets/primary_button.dart';
// import '../../../core/widgets/step_indicator.dart';
// import '../../measurement/conversions/area_measurement.dart';
// import '../../measurement/utils/polygon_measurement.dart';
// import '../data/photo_picker_service.dart';
// import '../data/property_draft_provider.dart';
//
// class CaptureMeasureScreen extends ConsumerStatefulWidget {
//   const CaptureMeasureScreen({super.key});
//
//   @override
//   ConsumerState<CaptureMeasureScreen> createState() =>
//       _CaptureMeasureScreenState();
// }
//
// class _CaptureMeasureScreenState extends ConsumerState<CaptureMeasureScreen> {
//   final _picker = PhotoPickerService();
//   String? _error;
//   bool _busy = false;
//
//   Future<void> _takePhoto() async {
//     setState(() => _busy = true);
//     try {
//       final photo = await _picker.takePhoto();
//       if (photo == null || !mounted) return;
//       _reportAdded(
//         ref.read(propertyDraftProvider.notifier).addPhotos([photo]),
//         1,
//       );
//     } on PhotoPickerException catch (e) {
//       if (mounted) showInfo(context, e.message);
//     } finally {
//       if (mounted) setState(() => _busy = false);
//     }
//   }
//
//   Future<void> _pickFromGallery() async {
//     setState(() => _busy = true);
//     try {
//       final photos = await _picker.pickFromGallery();
//       if (photos.isEmpty || !mounted) return;
//       _reportAdded(
//         ref.read(propertyDraftProvider.notifier).addPhotos(photos),
//         photos.length,
//       );
//     } on PhotoPickerException catch (e) {
//       if (mounted) showInfo(context, e.message);
//     } finally {
//       if (mounted) setState(() => _busy = false);
//     }
//   }
//
//   void _reportAdded(int added, int tried) {
//     setState(() => _error = null);
//     if (added == 0) {
//       showInfo(context,
//           'Nothing was added. The photo is already in the list or the limit is reached.');
//     } else if (added < tried) {
//       showInfo(context, 'Added $added. Duplicate photos were skipped.');
//     }
//   }
//
//   Future<void> _openMapMeasurement() async {
//     final draftNow = ref.read(propertyDraftProvider);
//     final result = await Navigator.of(context).push<BoundaryResult>(
//       MaterialPageRoute(
//         builder: (_) => MapBoundaryScreen(
//           initialPoints: draftNow.boundaryPoints,
//           initialPin: draftNow.pin,
//         ),
//       ),
//     );
//     if (!mounted || result == null) return;
//     final points = result.points;
//     final areaSqFt = _polygonAreaSqFt(points);
//     if (points.length < 3 || areaSqFt <= 0) {
//       final pin = result.pin;
//       if (pin == null) {
//         showInfo(context,
//             'Mark at least three corners, or drop a pin / enter latitude and longitude.');
//         return;
//       }
//       final area = await _askManualArea();
//       if (!mounted || area == null) return;
//       ref
//           .read(propertyDraftProvider.notifier)
//           .setPinOnlyMeasurement(areaSqFt: area, pin: pin);
//       setState(() => _error = null);
//       return;
//     }
//     ref.read(propertyDraftProvider.notifier).setMapMeasurement(
//           areaSqFt: areaSqFt,
//           boundaryPoints: points,
//           pin: result.pin,
//         );
//     setState(() => _error = null);
//   }
//
//   Future<double?> _askManualArea() async {
//     final controller = TextEditingController();
//     var unit = 'Acre';
//     const factors = {
//       'Sq.Ft': 1.0,
//       'Cent': 435.6,
//       'Guntha': 1089.0,
//       'Acre': 43560.0,
//       'Sq.M': 10.7639,
//     };
//     final result = await showDialog<double>(
//       context: context,
//       builder: (ctx) => StatefulBuilder(
//         builder: (ctx, setLocal) => AlertDialog(
//           title: const Text('Enter land area'),
//           content: Column(mainAxisSize: MainAxisSize.min, children: [
//             const Text(
//                 'The pin marks the exact location. Enter the total land area as per your documents.',
//                 style: TextStyle(fontSize: 13)),
//             const SizedBox(height: 12),
//             Row(children: [
//               Expanded(
//                 child: TextField(
//                   controller: controller,
//                   autofocus: true,
//                   keyboardType:
//                       const TextInputType.numberWithOptions(decimal: true),
//                   decoration: const InputDecoration(labelText: 'Area'),
//                 ),
//               ),
//               const SizedBox(width: 12),
//               DropdownButton<String>(
//                 value: unit,
//                 items: [
//                   for (final u in factors.keys)
//                     DropdownMenuItem(value: u, child: Text(u)),
//                 ],
//                 onChanged: (v) => setLocal(() => unit = v ?? unit),
//               ),
//             ]),
//           ]),
//           actions: [
//             TextButton(
//                 onPressed: () => Navigator.pop(ctx),
//                 child: const Text('Cancel')),
//             FilledButton(
//               onPressed: () {
//                 final v = double.tryParse(controller.text.trim());
//                 if (v == null || v <= 0) return;
//                 Navigator.pop(ctx, v * factors[unit]!);
//               },
//               child: const Text('Save'),
//             ),
//           ],
//         ),
//       ),
//     );
//     controller.dispose();
//     return result;
//   }
//
//   double _polygonAreaSqFt(List<LatLng> points) =>
//       PolygonMeasurement.areaSquareFeet(points);
//
//   void _confirm() {
//     final draft = ref.read(propertyDraftProvider);
//     if (draft.photos.isEmpty) {
//       setState(() => _error = 'Add at least one photo of the property.');
//       return;
//     }
//     if (draft.areaSqFt == null ||
//         draft.areaSqFt! <= 0 ||
//         draft.measurementSource != MeasurementSource.mapPolygon ||
//         (draft.boundaryPoints.length < 3 && draft.pin == null)) {
//       setState(() => _error =
//           'Mark the land corners on the map, or drop a pin and enter the area.');
//       return;
//     }
//     setState(() => _error = null);
//     context.push(AppRoutes.valuation);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final textTheme = Theme.of(context).textTheme;
//     final photos = ref.watch(propertyDraftProvider.select((d) => d.photos));
//     final area = ref.watch(propertyDraftProvider.select((d) => d.areaSqFt));
//     final measure = area == null ? null : AreaMeasurement(area);
//     final boundaryCount =
//         ref.watch(propertyDraftProvider.select((d) => d.boundaryPoints.length));
//
//     return Scaffold(
//       backgroundColor: AppColors.surface,
//       appBar: AppBar(
//         backgroundColor: AppColors.surface,
//         elevation: 0,
//         scrolledUnderElevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_rounded),
//           onPressed: () => context.pop(),
//         ),
//         title: const Text('Capture & Measure',
//             style: TextStyle(fontWeight: FontWeight.w700)),
//         centerTitle: true,
//       ),
//       body: SafeArea(
//         child: Center(
//           child: ConstrainedBox(
//             constraints: const BoxConstraints(maxWidth: 640),
//             child: ListView(
//               padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
//               children: [
//                 const StepIndicator(total: 4, current: 2),
//                 const SizedBox(height: 20),
//                 _PhotoSection(
//                   photos: photos,
//                   busy: _busy,
//                   onCamera: _takePhoto,
//                   onGallery: _pickFromGallery,
//                   onRemove: (i) =>
//                       ref.read(propertyDraftProvider.notifier).removePhotoAt(i),
//                 ),
//                 const SizedBox(height: 20),
//                 Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: AppColors.background,
//                     borderRadius: BorderRadius.circular(16),
//                     border: Border.all(color: AppColors.border),
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text('Land Measurement',
//                           style: textTheme.titleMedium?.copyWith(fontSize: 17)),
//                       const SizedBox(height: 10),
//                       Text(
//                         area == null
//                             ? 'Not measured'
//                             : '${formatArea(area)} Sq.Ft',
//                         style: const TextStyle(
//                           fontSize: 30,
//                           fontWeight: FontWeight.w800,
//                           color: AppColors.royalBlueDark,
//                         ),
//                       ),
//                       Text(
//                         measure == null
//                             ? 'Mark the land corners on the map to calculate area'
//                             : '(≈ ${formatDecimal(measure.acres, 3)} Acres) • $boundaryCount corners',
//                         style: textTheme.bodySmall,
//                       ),
//                       const SizedBox(height: 16),
//                       if (measure != null) ...[
//                         const SizedBox(height: 14),
//                         Wrap(
//                           spacing: 8,
//                           runSpacing: 8,
//                           children: [
//                             _UnitChip(
//                                 '${formatDecimal(measure.squareMetres, 1)} Sq.m'),
//                             _UnitChip(
//                                 '${formatDecimal(measure.cents, 2)} Cents'),
//                             _UnitChip(
//                                 '${formatDecimal(measure.hectares, 4)} Hectares'),
//                           ],
//                         ),
//                       ],
//                       const SizedBox(height: 16),
//                       OutlinedButton.icon(
//                         onPressed: _busy ? null : _openMapMeasurement,
//                         icon: const Icon(Icons.map_outlined),
//                         label: Text(area == null
//                             ? 'Mark Land Boundary on Map'
//                             : 'Edit Land Boundary'),
//                       ),
//                       if (measure != null) ...[
//                         const SizedBox(height: 8),
//                         Text(
//                             'Boundary edges are calculated from the marked corners.',
//                             style: textTheme.bodySmall),
//                         const SizedBox(height: 6),
//                         Row(children: [
//                           const Icon(Icons.place_rounded,
//                               size: 16, color: AppColors.error),
//                           const SizedBox(width: 4),
//                           Expanded(
//                             child: Text(
//                               ref.watch(propertyDraftProvider
//                                           .select((d) => d.locationCenter)) ==
//                                       null
//                                   ? 'Property pin not set'
//                                   : 'Property pin: ${ref.watch(propertyDraftProvider.select((d) => d.locationCenter))!.latitude.toStringAsFixed(6)}, '
//                                       '${ref.watch(propertyDraftProvider.select((d) => d.locationCenter))!.longitude.toStringAsFixed(6)}',
//                               style: textTheme.bodySmall,
//                             ),
//                           ),
//                         ]),
//                       ],
//                       const SizedBox(height: 12),
//                       const Text(
//                         'Map-based area is an estimate, not a certified survey. Confirm the boundary against official land records.',
//                         style: TextStyle(
//                             fontSize: 12, color: AppColors.textSecondary),
//                       ),
//                       if (_error != null) ...[
//                         const SizedBox(height: 10),
//                         Text(_error!,
//                             style: const TextStyle(color: AppColors.error)),
//                       ],
//                       const SizedBox(height: 16),
//                       SizedBox(
//                         width: double.infinity,
//                         child: PrimaryButton(
//                             label: 'Confirm', onPressed: _confirm),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class BoundaryResult {
//   const BoundaryResult({required this.points, this.pin});
//
//   final List<LatLng> points;
//
//   final LatLng? pin;
// }
//
// enum _BoundaryMapType { hybrid, satellite, street, terrain }
//
// enum _EditMode { boundary, pin }
//
// class MapBoundaryScreen extends StatefulWidget {
//   const MapBoundaryScreen({
//     super.key,
//     this.initialPoints = const [],
//     this.initialPin,
//   });
//
//   final List<LatLng> initialPoints;
//   final LatLng? initialPin;
//
//   @override
//   State<MapBoundaryScreen> createState() => _MapBoundaryScreenState();
// }
//
// class _MapBoundaryScreenState extends State<MapBoundaryScreen> {
//   static const LatLng _defaultCenter = LatLng(20.5937, 78.9629);
//   static const _esri = 'https://server.arcgisonline.com/ArcGIS/rest/services';
//   static const _ua = 'com.indocampas.indoestate';
//
//   final MapController _mapController = MapController();
//   final _searchController = TextEditingController();
//
//   late List<LatLng> _points;
//   LatLng? _pin;
//   bool _locating = false;
//   bool _searching = false;
//   bool _mapReady = false;
//   _BoundaryMapType _type = _BoundaryMapType.hybrid;
//   _EditMode _mode = _EditMode.boundary;
//   List<_PlaceHit> _hits = const [];
//
//   @override
//   void initState() {
//     super.initState();
//     _points = [...widget.initialPoints];
//     _pin = widget.initialPin;
//     if (_points.isEmpty && _pin == null) {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         if (mounted) _goToMyLocation();
//       });
//     }
//   }
//
//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }
//
//   TileLayer _tile(
//     String key,
//     String url, {
//     List<String> subdomains = const [],
//     int maxNative = 17,
//   }) =>
//       TileLayer(
//         key: ValueKey(key),
//         urlTemplate: url,
//         subdomains: subdomains,
//         userAgentPackageName: _ua,
//         maxNativeZoom: maxNative,
//         maxZoom: 23,
//       );
//
//   List<Widget> _tiles() {
//     switch (_type) {
//       case _BoundaryMapType.street:
//         return [
//           _tile('street', 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
//               maxNative: 19)
//         ];
//       case _BoundaryMapType.satellite:
//         return [
//           _tile('sat', '$_esri/World_Imagery/MapServer/tile/{z}/{y}/{x}')
//         ];
//       case _BoundaryMapType.hybrid:
//         return [
//           _tile('hyb-sat', '$_esri/World_Imagery/MapServer/tile/{z}/{y}/{x}'),
//           _tile('hyb-places',
//               '$_esri/Reference/World_Boundaries_and_Places/MapServer/tile/{z}/{y}/{x}'),
//           _tile('hyb-roads',
//               '$_esri/Reference/World_Transportation/MapServer/tile/{z}/{y}/{x}'),
//         ];
//       case _BoundaryMapType.terrain:
//         return [
//           _tile('terrain', '$_esri/World_Topo_Map/MapServer/tile/{z}/{y}/{x}')
//         ];
//     }
//   }
//
//   String get _attribution => switch (_type) {
//         _BoundaryMapType.street => '© OpenStreetMap contributors',
//         _BoundaryMapType.terrain => '© Esri, HERE, Garmin, USGS',
//         _ => 'Imagery & labels © Esri, Vantor, Earthstar Geographics',
//       };
//
//   static String _typeName(_BoundaryMapType t) => switch (t) {
//         _BoundaryMapType.hybrid => 'Satellite + names',
//         _BoundaryMapType.satellite => 'Satellite',
//         _BoundaryMapType.street => 'Street',
//         _BoundaryMapType.terrain => 'Terrain',
//       };
//
//   Future<void> _goToMyLocation() async {
//     if (_locating) return;
//     setState(() => _locating = true);
//     try {
//       final enabled = await Geolocator.isLocationServiceEnabled();
//       if (!enabled) {
//         throw Exception('Turn on your device location service and try again.');
//       }
//       var permission = await Geolocator.checkPermission();
//       if (permission == LocationPermission.denied) {
//         permission = await Geolocator.requestPermission();
//       }
//       if (permission == LocationPermission.denied ||
//           permission == LocationPermission.deniedForever) {
//         throw Exception('Allow location permission to centre the map here.');
//       }
//       Position? position;
//       try {
//         position = await Geolocator.getCurrentPosition(
//           locationSettings: const LocationSettings(
//             accuracy: LocationAccuracy.high,
//             timeLimit: Duration(seconds: 12),
//           ),
//         );
//       } catch (_) {
//         try {
//           position = await Geolocator.getCurrentPosition(
//             locationSettings: const LocationSettings(
//               accuracy: LocationAccuracy.medium,
//               timeLimit: Duration(seconds: 8),
//             ),
//           );
//         } catch (_) {
//           position = await Geolocator.getLastKnownPosition();
//         }
//       }
//       if (position == null) {
//         throw Exception(
//             'Could not get your location. Move outdoors and retry.');
//       }
//       if (!mounted) return;
//       _move(LatLng(position.latitude, position.longitude), 18);
//     } catch (error) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//               content: Text(error.toString().replaceFirst('Exception: ', ''))),
//         );
//       }
//     } finally {
//       if (mounted) setState(() => _locating = false);
//     }
//   }
//
//   void _move(LatLng point, double zoom) {
//     if (!_mapReady) return;
//     _mapController.move(point, zoom);
//   }
//
//   Future<void> _search() async {
//     final q = _searchController.text.trim();
//     if (q.isEmpty) return;
//     FocusScope.of(context).unfocus();
//     setState(() {
//       _searching = true;
//       _hits = const [];
//     });
//     try {
//       final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
//         'q': q,
//         'format': 'jsonv2',
//         'limit': '6',
//       });
//       final response = await http.get(uri, headers: {
//         'User-Agent': 'indo_estate_app',
//         'Accept': 'application/json',
//       }).timeout(const Duration(seconds: 15));
//       if (response.statusCode != 200) throw Exception('Search failed');
//       final list = jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
//       final hits = <_PlaceHit>[
//         for (final item in list)
//           if (item is Map &&
//               double.tryParse('${item['lat']}') != null &&
//               double.tryParse('${item['lon']}') != null)
//             _PlaceHit(
//               name: '${item['display_name'] ?? q}',
//               point: LatLng(double.parse('${item['lat']}'),
//                   double.parse('${item['lon']}')),
//             ),
//       ];
//       if (!mounted) return;
//       setState(() => _hits = hits);
//       if (hits.isEmpty) {
//         ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(content: Text('No place found. Try another name.')));
//       }
//     } catch (_) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
//             content: Text('Could not search right now. Check your internet.')));
//       }
//     } finally {
//       if (mounted) setState(() => _searching = false);
//     }
//   }
//
//   Future<void> _enterCoordinates() async {
//     final lat =
//         TextEditingController(text: _pin?.latitude.toStringAsFixed(6) ?? '');
//     final lng =
//         TextEditingController(text: _pin?.longitude.toStringAsFixed(6) ?? '');
//     String? error;
//
//     final result = await showDialog<LatLng>(
//       context: context,
//       builder: (dialogContext) => StatefulBuilder(
//         builder: (context, setDialog) => AlertDialog(
//           title: const Text('Enter latitude & longitude'),
//           content: Column(mainAxisSize: MainAxisSize.min, children: [
//             const Text(
//                 'Type the exact coordinates of the property (for example from Google Maps: long-press the spot and copy the numbers).',
//                 style: TextStyle(fontSize: 12)),
//             const SizedBox(height: 12),
//             TextField(
//               controller: lat,
//               keyboardType: const TextInputType.numberWithOptions(
//                   decimal: true, signed: true),
//               decoration: const InputDecoration(
//                   labelText: 'Latitude', hintText: 'e.g. 11.934100'),
//             ),
//             const SizedBox(height: 10),
//             TextField(
//               controller: lng,
//               keyboardType: const TextInputType.numberWithOptions(
//                   decimal: true, signed: true),
//               decoration: const InputDecoration(
//                   labelText: 'Longitude', hintText: 'e.g. 79.830000'),
//             ),
//             if (error != null) ...[
//               const SizedBox(height: 8),
//               Text(error!, style: const TextStyle(color: AppColors.error)),
//             ],
//           ]),
//           actions: [
//             TextButton(
//                 onPressed: () => Navigator.pop(dialogContext),
//                 child: const Text('Cancel')),
//             FilledButton(
//               onPressed: () {
//                 final la =
//                     double.tryParse(lat.text.trim().replaceAll(',', '.'));
//                 final lo =
//                     double.tryParse(lng.text.trim().replaceAll(',', '.'));
//                 if (la == null ||
//                     lo == null ||
//                     la < -90 ||
//                     la > 90 ||
//                     lo < -180 ||
//                     lo > 180) {
//                   setDialog(() => error =
//                       'Latitude must be -90..90 and longitude -180..180.');
//                   return;
//                 }
//                 Navigator.pop(dialogContext, LatLng(la, lo));
//               },
//               child: const Text('Set pin'),
//             ),
//           ],
//         ),
//       ),
//     );
//     lat.dispose();
//     lng.dispose();
//     if (result != null && mounted) {
//       setState(() => _pin = result);
//       _move(result, 18);
//     }
//   }
//
//   void _onTap(TapPosition tapPosition, LatLng point) {
//     setState(() {
//       _hits = const [];
//       if (_mode == _EditMode.pin) {
//         _pin = point;
//       } else {
//         _points.add(point);
//       }
//     });
//   }
//
//   double get _areaSqFt => PolygonMeasurement.areaSquareFeet(_points);
//
//   double _edgeFeet(LatLng a, LatLng b) =>
//       PolygonMeasurement.edgeLengthFeet(a, b);
//
//   LatLng? get _effectivePin {
//     if (_pin != null) return _pin;
//     if (_points.length >= 3) {
//       var lat = 0.0, lng = 0.0;
//       for (final p in _points) {
//         lat += p.latitude;
//         lng += p.longitude;
//       }
//       return LatLng(lat / _points.length, lng / _points.length);
//     }
//     return null;
//   }
//
//   void _pickMapType() {
//     showModalBottomSheet<void>(
//       context: context,
//       showDragHandle: true,
//       builder: (sheetContext) => SafeArea(
//         child: Column(mainAxisSize: MainAxisSize.min, children: [
//           for (final t in _BoundaryMapType.values)
//             ListTile(
//               leading: Icon(switch (t) {
//                 _BoundaryMapType.hybrid => Icons.layers_outlined,
//                 _BoundaryMapType.satellite => Icons.satellite_alt,
//                 _BoundaryMapType.street => Icons.map_outlined,
//                 _BoundaryMapType.terrain => Icons.terrain,
//               }),
//               title: Text(_typeName(t)),
//               subtitle: t == _BoundaryMapType.hybrid
//                   ? const Text(
//                       'Best for farm land: photo with village & road names')
//                   : null,
//               trailing: _type == t
//                   ? const Icon(Icons.check_circle, color: AppColors.royalBlue)
//                   : null,
//               onTap: () {
//                 setState(() => _type = t);
//                 Navigator.pop(sheetContext);
//               },
//             ),
//         ]),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final lines = <Polyline>[];
//     if (_points.length >= 2) {
//       lines
//           .add(Polyline(points: _points, strokeWidth: 4, color: Colors.yellow));
//     }
//     if (_points.length >= 3) {
//       lines.add(Polyline(
//           points: [..._points, _points.first],
//           strokeWidth: 3,
//           color: Colors.lightGreenAccent));
//     }
//     final pin = _effectivePin;
//     final pinIsManual = _pin != null;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Mark Land Boundary & Pin'),
//         actions: [
//           IconButton(
//             tooltip: 'Map type',
//             onPressed: _pickMapType,
//             icon: const Icon(Icons.layers_outlined),
//           ),
//           IconButton(
//             tooltip: 'My current location',
//             onPressed: _locating ? null : _goToMyLocation,
//             icon: _locating
//                 ? const SizedBox(
//                     width: 18,
//                     height: 18,
//                     child: CircularProgressIndicator(strokeWidth: 2))
//                 : const Icon(Icons.my_location_rounded),
//           ),
//         ],
//       ),
//       body: Column(children: [
//         Padding(
//           padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
//           child: TextField(
//             controller: _searchController,
//             textInputAction: TextInputAction.search,
//             onSubmitted: (_) => _search(),
//             decoration: InputDecoration(
//               isDense: true,
//               hintText: 'Search village, street or place name',
//               prefixIcon: const Icon(Icons.search_rounded),
//               suffixIcon: _searching
//                   ? const Padding(
//                       padding: EdgeInsets.all(12),
//                       child: SizedBox(
//                           width: 16,
//                           height: 16,
//                           child: CircularProgressIndicator(strokeWidth: 2)),
//                     )
//                   : IconButton(
//                       icon: const Icon(Icons.arrow_forward_rounded),
//                       onPressed: _search),
//             ),
//           ),
//         ),
//         if (_hits.isNotEmpty)
//           Container(
//             constraints: const BoxConstraints(maxHeight: 170),
//             margin: const EdgeInsets.symmetric(horizontal: 12),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(color: AppColors.border),
//             ),
//             child: ListView(
//               shrinkWrap: true,
//               children: [
//                 for (final h in _hits)
//                   ListTile(
//                     dense: true,
//                     leading: const Icon(Icons.place_outlined, size: 20),
//                     title: Text(h.name,
//                         maxLines: 2, overflow: TextOverflow.ellipsis),
//                     onTap: () {
//                       setState(() => _hits = const []);
//                       _move(h.point, 17);
//                     },
//                   ),
//               ],
//             ),
//           ),
//         Padding(
//           padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
//           child: Row(children: [
//             Expanded(
//               child: SegmentedButton<_EditMode>(
//                 showSelectedIcon: false,
//                 segments: const [
//                   ButtonSegment(
//                       value: _EditMode.boundary,
//                       icon: Icon(Icons.crop_free_rounded, size: 18),
//                       label: Text('Mark corners')),
//                   ButtonSegment(
//                       value: _EditMode.pin,
//                       icon: Icon(Icons.place_rounded, size: 18),
//                       label: Text('Drop pin')),
//                 ],
//                 selected: {_mode},
//                 onSelectionChanged: (s) => setState(() => _mode = s.first),
//               ),
//             ),
//           ]),
//         ),
//         Expanded(
//           child: Stack(children: [
//             Positioned.fill(
//               child: FlutterMap(
//                 mapController: _mapController,
//                 options: MapOptions(
//                   initialCenter: _pin ??
//                       (_points.isNotEmpty ? _points.first : _defaultCenter),
//                   initialZoom: (_pin != null || _points.isNotEmpty) ? 17 : 5,
//                   minZoom: 3,
//                   maxZoom: 23,
//                   onMapReady: () => _mapReady = true,
//                   onTap: _onTap,
//                 ),
//                 children: [
//                   ..._tiles(),
//                   if (lines.isNotEmpty) PolylineLayer(polylines: lines),
//                   MarkerLayer(markers: [
//                     for (var i = 0; i < _points.length; i++)
//                       Marker(
//                         point: _points[i],
//                         width: 30,
//                         height: 30,
//                         child: Container(
//                           decoration: BoxDecoration(
//                               color: Colors.blue,
//                               shape: BoxShape.circle,
//                               border:
//                                   Border.all(color: Colors.white, width: 2)),
//                           alignment: Alignment.center,
//                           child: Text('${i + 1}',
//                               style: const TextStyle(
//                                   color: Colors.white,
//                                   fontSize: 12,
//                                   fontWeight: FontWeight.bold)),
//                         ),
//                       ),
//                     if (pin != null)
//                       Marker(
//                         point: pin,
//                         width: 60,
//                         height: 60,
//                         alignment: Alignment.topCenter,
//                         child: Icon(Icons.location_on,
//                             size: 56,
//                             color:
//                                 pinIsManual ? Colors.redAccent : Colors.orange,
//                             shadows: const [
//                               Shadow(color: Colors.black54, blurRadius: 6)
//                             ]),
//                       ),
//                   ]),
//                   RichAttributionWidget(
//                     alignment: AttributionAlignment.bottomRight,
//                     attributions: [TextSourceAttribution(_attribution)],
//                   ),
//                 ],
//               ),
//             ),
//             Positioned(
//               left: 12,
//               top: 12,
//               child: Container(
//                 padding:
//                     const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withValues(alpha: .93),
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Text(_typeName(_type),
//                     style: const TextStyle(
//                         fontSize: 11, fontWeight: FontWeight.w800)),
//               ),
//             ),
//             Positioned(
//               right: 12,
//               top: 12,
//               child: Column(children: [
//                 _MiniButton(
//                     icon: Icons.add_rounded,
//                     tooltip: 'Zoom in',
//                     onTap: () => _move(_mapController.camera.center,
//                         (_mapController.camera.zoom + 1).clamp(3.0, 21.0))),
//                 const SizedBox(height: 8),
//                 _MiniButton(
//                     icon: Icons.remove_rounded,
//                     tooltip: 'Zoom out',
//                     onTap: () => _move(_mapController.camera.center,
//                         (_mapController.camera.zoom - 1).clamp(3.0, 21.0))),
//                 const SizedBox(height: 8),
//                 _MiniButton(
//                     icon: Icons.pin_drop_outlined,
//                     tooltip: 'Put the pin at the map centre',
//                     onTap: () =>
//                         setState(() => _pin = _mapController.camera.center)),
//                 const SizedBox(height: 8),
//                 _MiniButton(
//                     icon: Icons.edit_location_alt_outlined,
//                     tooltip: 'Enter latitude & longitude',
//                     onTap: _enterCoordinates),
//               ]),
//             ),
//           ]),
//         ),
//         Container(
//           padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
//           color: Colors.white,
//           child: SafeArea(
//             top: false,
//             child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Text(
//                     _mode == _EditMode.boundary
//                         ? 'Tap each land corner in order (at least 3).'
//                         : 'Tap the exact spot to drop the property pin.',
//                     style: const TextStyle(fontSize: 12),
//                   ),
//                   const SizedBox(height: 4),
//                   Row(children: [
//                     Text('${_points.length} corners',
//                         style: const TextStyle(fontWeight: FontWeight.w700)),
//                     if (_points.length >= 3) ...[
//                       const Text('  •  '),
//                       Text('${formatArea(_areaSqFt)} Sq.Ft',
//                           style: const TextStyle(
//                               fontWeight: FontWeight.w800,
//                               color: AppColors.royalBlueDark)),
//                     ],
//                     const Spacer(),
//                     TextButton(
//                         onPressed: _points.isEmpty
//                             ? null
//                             : () => setState(() => _points.removeLast()),
//                         child: const Text('Undo')),
//                     TextButton(
//                         onPressed: (_points.isEmpty && _pin == null)
//                             ? null
//                             : () => setState(() {
//                                   _points.clear();
//                                   _pin = null;
//                                 }),
//                         child: const Text('Clear all')),
//                   ]),
//                   Text(
//                     pin == null
//                         ? 'Pin: not set'
//                         : 'Pin ${pinIsManual ? '' : '(auto - centre of land) '}: '
//                             '${pin.latitude.toStringAsFixed(6)}, ${pin.longitude.toStringAsFixed(6)}',
//                     style: const TextStyle(
//                         fontSize: 12, color: AppColors.textSecondary),
//                   ),
//                   if (_points.length >= 2)
//                     SizedBox(
//                       height: 46,
//                       child: ListView.builder(
//                         itemCount: _points.length >= 3
//                             ? _points.length
//                             : _points.length - 1,
//                         itemBuilder: (context, index) {
//                           final next = _points[(index + 1) % _points.length];
//                           return Text(
//                               'Edge ${index + 1}: ${formatDecimal(_edgeFeet(_points[index], next), 1)} ft',
//                               style: const TextStyle(fontSize: 11));
//                         },
//                       ),
//                     ),
//                   const SizedBox(height: 6),
//                   SizedBox(
//                     width: double.infinity,
//                     child: FilledButton(
//                       onPressed: (_points.length < 3 && _pin == null)
//                           ? null
//                           : () => Navigator.of(context).pop(BoundaryResult(
//                               points: _points, pin: _pin ?? _effectivePin)),
//                       child: Text(_points.length >= 3
//                           ? 'Use This Boundary & Pin'
//                           : 'Use Pin Only (agricultural land)'),
//                     ),
//                   ),
//                 ]),
//           ),
//         ),
//       ]),
//     );
//   }
// }
//
// class _PlaceHit {
//   const _PlaceHit({required this.name, required this.point});
//
//   final String name;
//   final LatLng point;
// }
//
// class _MiniButton extends StatelessWidget {
//   const _MiniButton({required this.icon, required this.onTap, this.tooltip});
//
//   final IconData icon;
//   final VoidCallback onTap;
//   final String? tooltip;
//
//   @override
//   Widget build(BuildContext context) => Tooltip(
//         message: tooltip ?? '',
//         child: Material(
//           color: Colors.white,
//           elevation: 3,
//           shape: const CircleBorder(),
//           child: InkWell(
//             customBorder: const CircleBorder(),
//             onTap: onTap,
//             child: SizedBox(
//                 width: 40,
//                 height: 40,
//                 child: Icon(icon, color: AppColors.textPrimary)),
//           ),
//         ),
//       );
// }
//
// class _PhotoSection extends StatelessWidget {
//   const _PhotoSection({
//     required this.photos,
//     required this.busy,
//     required this.onCamera,
//     required this.onGallery,
//     required this.onRemove,
//   });
//
//   final List<CapturedPhoto> photos;
//   final bool busy;
//   final VoidCallback onCamera;
//   final VoidCallback onGallery;
//   final ValueChanged<int> onRemove;
//
//   @override
//   Widget build(BuildContext context) {
//     final full = photos.length >= kMaxPropertyPhotos;
//     final canAdd = !busy && !full;
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         ClipRRect(
//           borderRadius: BorderRadius.circular(16),
//           child: SizedBox(
//             height: 200,
//             width: double.infinity,
//             child: photos.isEmpty
//                 ? Container(
//                     decoration: const BoxDecoration(
//                       gradient: LinearGradient(
//                         begin: Alignment.topCenter,
//                         end: Alignment.bottomCenter,
//                         colors: [Color(0xFFCFE8C8), Color(0xFF8CC47E)],
//                       ),
//                     ),
//                     child: const Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(Icons.add_a_photo_rounded,
//                             size: 44, color: AppColors.royalBlueDark),
//                         SizedBox(height: 8),
//                         Text('Add photos of your property',
//                             style: TextStyle(
//                                 fontWeight: FontWeight.w700,
//                                 color: AppColors.textPrimary)),
//                       ],
//                     ),
//                   )
//                 : Stack(
//                     fit: StackFit.expand,
//                     children: [
//                       Image.memory(
//                         photos.first.bytes,
//                         fit: BoxFit.cover,
//                         cacheWidth: 1200,
//                         gaplessPlayback: true,
//                       ),
//                       const Positioned(
//                         left: 10,
//                         top: 10,
//                         child: _Tag(text: 'Cover photo'),
//                       ),
//                       if (busy)
//                         const Center(child: CircularProgressIndicator()),
//                     ],
//                   ),
//           ),
//         ),
//         const SizedBox(height: 12),
//         Row(
//           children: [
//             Expanded(
//               child: FilledButton.icon(
//                 onPressed: canAdd ? onCamera : null,
//                 icon: const Icon(Icons.photo_camera_rounded),
//                 label: const Text('Take Photo'),
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: OutlinedButton.icon(
//                 onPressed: canAdd ? onGallery : null,
//                 icon: const Icon(Icons.photo_library_outlined),
//                 label: const Text('Gallery'),
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 8),
//         Text(
//           '${photos.length}/$kMaxPropertyPhotos photos'
//           '${full ? ' (limit reached)' : ''}',
//           style: Theme.of(context).textTheme.bodySmall,
//         ),
//         if (photos.isNotEmpty) ...[
//           const SizedBox(height: 8),
//           SizedBox(
//             height: 76,
//             child: ListView.separated(
//               scrollDirection: Axis.horizontal,
//               itemCount: photos.length,
//               separatorBuilder: (_, __) => const SizedBox(width: 8),
//               itemBuilder: (context, i) => Stack(
//                 children: [
//                   ClipRRect(
//                     borderRadius: BorderRadius.circular(10),
//                     child: Image.memory(
//                       photos[i].bytes,
//                       width: 76,
//                       height: 76,
//                       fit: BoxFit.cover,
//                       cacheWidth: 200,
//                       gaplessPlayback: true,
//                     ),
//                   ),
//                   Positioned(
//                     right: 2,
//                     top: 2,
//                     child: InkWell(
//                       onTap: () => onRemove(i),
//                       child: Container(
//                         padding: const EdgeInsets.all(2),
//                         decoration: const BoxDecoration(
//                           color: Colors.black54,
//                           shape: BoxShape.circle,
//                         ),
//                         child: const Icon(Icons.close_rounded,
//                             size: 14, color: Colors.white),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ],
//     );
//   }
// }
//
// class _Tag extends StatelessWidget {
//   const _Tag({required this.text});
//
//   final String text;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: Colors.black54,
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Text(text,
//           style: const TextStyle(
//               color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
//     );
//   }
// }
//
// class _UnitChip extends StatelessWidget {
//   const _UnitChip(this.text);
//
//   final String text;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//       decoration: BoxDecoration(
//         color: AppColors.skyBlue,
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Text(text,
//           style: const TextStyle(
//               fontSize: 12,
//               fontWeight: FontWeight.w600,
//               color: AppColors.royalBlueDark)),
//     );
//   }
// }

// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:google_maps_flutter/google_maps_flutter.dart' as gm;
// import 'package:indo_estate/core/config/map_config.dart';
// import 'package:indo_estate/features/maps/data/map_helpers.dart';
// import 'package:latlong2/latlong.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
//
// import '../../../app/router/app_router.dart';
// import '../../../app/theme/app_colors.dart';
// import '../../../core/utils/number_format.dart';
// import '../../../core/utils/ui_helpers.dart';
// import '../../../core/widgets/primary_button.dart';
// import '../../../core/widgets/step_indicator.dart';
// import '../../measurement/conversions/area_measurement.dart';
// import '../../measurement/utils/polygon_measurement.dart';
// import '../data/photo_picker_service.dart';
// import '../data/property_draft_provider.dart';
//
// class CaptureMeasureScreen extends ConsumerStatefulWidget {
//   const CaptureMeasureScreen({super.key});
//
//   @override
//   ConsumerState<CaptureMeasureScreen> createState() =>
//       _CaptureMeasureScreenState();
// }
//
// class _CaptureMeasureScreenState extends ConsumerState<CaptureMeasureScreen> {
//   final _picker = PhotoPickerService();
//   String? _error;
//   bool _busy = false;
//
//   Future<void> _takePhoto() async {
//     setState(() => _busy = true);
//     try {
//       final photo = await _picker.takePhoto();
//       if (photo == null || !mounted) return;
//       _reportAdded(
//         ref.read(propertyDraftProvider.notifier).addPhotos([photo]),
//         1,
//       );
//     } on PhotoPickerException catch (e) {
//       if (mounted) showInfo(context, e.message);
//     } finally {
//       if (mounted) setState(() => _busy = false);
//     }
//   }
//
//   Future<void> _pickFromGallery() async {
//     setState(() => _busy = true);
//     try {
//       final photos = await _picker.pickFromGallery();
//       if (photos.isEmpty || !mounted) return;
//       _reportAdded(
//         ref.read(propertyDraftProvider.notifier).addPhotos(photos),
//         photos.length,
//       );
//     } on PhotoPickerException catch (e) {
//       if (mounted) showInfo(context, e.message);
//     } finally {
//       if (mounted) setState(() => _busy = false);
//     }
//   }
//
//   void _reportAdded(int added, int tried) {
//     setState(() => _error = null);
//     if (added == 0) {
//       showInfo(context,
//           'Nothing was added. The photo is already in the list or the limit is reached.');
//     } else if (added < tried) {
//       showInfo(context, 'Added $added. Duplicate photos were skipped.');
//     }
//   }
//
//   Future<void> _openMapMeasurement() async {
//     final draftNow = ref.read(propertyDraftProvider);
//     final result = await Navigator.of(context).push<BoundaryResult>(
//       MaterialPageRoute(
//         builder: (_) => MapBoundaryScreen(
//           initialPoints: draftNow.boundaryPoints,
//           initialPin: draftNow.pin,
//         ),
//       ),
//     );
//     if (!mounted || result == null) return;
//     final points = result.points;
//     final areaSqFt = _polygonAreaSqFt(points);
//     if (points.length < 3 || areaSqFt <= 0) {
//       final pin = result.pin;
//       if (pin == null) {
//         showInfo(context,
//             'Mark at least three corners, or drop a pin / enter latitude and longitude.');
//         return;
//       }
//       final area = await _askManualArea();
//       if (!mounted || area == null) return;
//       ref
//           .read(propertyDraftProvider.notifier)
//           .setPinOnlyMeasurement(areaSqFt: area, pin: pin);
//       setState(() => _error = null);
//       return;
//     }
//     ref.read(propertyDraftProvider.notifier).setMapMeasurement(
//           areaSqFt: areaSqFt,
//           boundaryPoints: points,
//           pin: result.pin,
//         );
//     setState(() => _error = null);
//   }
//
//   Future<double?> _askManualArea() async {
//     final controller = TextEditingController();
//     var unit = 'Acre';
//     const factors = {
//       'Sq.Ft': 1.0,
//       'Cent': 435.6,
//       'Guntha': 1089.0,
//       'Acre': 43560.0,
//       'Sq.M': 10.7639,
//     };
//     final result = await showDialog<double>(
//       context: context,
//       builder: (ctx) => StatefulBuilder(
//         builder: (ctx, setLocal) => AlertDialog(
//           title: const Text('Enter land area'),
//           content: Column(mainAxisSize: MainAxisSize.min, children: [
//             const Text(
//                 'The pin marks the exact location. Enter the total land area as per your documents.',
//                 style: TextStyle(fontSize: 13)),
//             const SizedBox(height: 12),
//             Row(children: [
//               Expanded(
//                 child: TextField(
//                   controller: controller,
//                   autofocus: true,
//                   keyboardType:
//                       const TextInputType.numberWithOptions(decimal: true),
//                   decoration: const InputDecoration(labelText: 'Area'),
//                 ),
//               ),
//               const SizedBox(width: 12),
//               DropdownButton<String>(
//                 value: unit,
//                 items: [
//                   for (final u in factors.keys)
//                     DropdownMenuItem(value: u, child: Text(u)),
//                 ],
//                 onChanged: (v) => setLocal(() => unit = v ?? unit),
//               ),
//             ]),
//           ]),
//           actions: [
//             TextButton(
//                 onPressed: () => Navigator.pop(ctx),
//                 child: const Text('Cancel')),
//             FilledButton(
//               onPressed: () {
//                 final v = double.tryParse(controller.text.trim());
//                 if (v == null || v <= 0) return;
//                 Navigator.pop(ctx, v * factors[unit]!);
//               },
//               child: const Text('Save'),
//             ),
//           ],
//         ),
//       ),
//     );
//     controller.dispose();
//     return result;
//   }
//
//   double _polygonAreaSqFt(List<LatLng> points) =>
//       PolygonMeasurement.areaSquareFeet(points);
//
//   void _confirm() {
//     final draft = ref.read(propertyDraftProvider);
//     if (draft.photos.isEmpty) {
//       setState(() => _error = 'Add at least one photo of the property.');
//       return;
//     }
//     if (draft.areaSqFt == null ||
//         draft.areaSqFt! <= 0 ||
//         draft.measurementSource != MeasurementSource.mapPolygon ||
//         (draft.boundaryPoints.length < 3 && draft.pin == null)) {
//       setState(() => _error =
//           'Mark the land corners on the map, or drop a pin and enter the area.');
//       return;
//     }
//     setState(() => _error = null);
//     context.push(AppRoutes.valuation);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final textTheme = Theme.of(context).textTheme;
//     final photos = ref.watch(propertyDraftProvider.select((d) => d.photos));
//     final area = ref.watch(propertyDraftProvider.select((d) => d.areaSqFt));
//     final measure = area == null ? null : AreaMeasurement(area);
//     final boundaryCount =
//         ref.watch(propertyDraftProvider.select((d) => d.boundaryPoints.length));
//
//     return Scaffold(
//       backgroundColor: AppColors.surface,
//       appBar: AppBar(
//         backgroundColor: AppColors.surface,
//         elevation: 0,
//         scrolledUnderElevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_rounded),
//           onPressed: () => context.pop(),
//         ),
//         title: const Text('Capture & Measure',
//             style: TextStyle(fontWeight: FontWeight.w700)),
//         centerTitle: true,
//       ),
//       body: SafeArea(
//         child: Center(
//           child: ConstrainedBox(
//             constraints: const BoxConstraints(maxWidth: 640),
//             child: ListView(
//               padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
//               children: [
//                 const StepIndicator(total: 4, current: 2),
//                 const SizedBox(height: 20),
//                 _PhotoSection(
//                   photos: photos,
//                   busy: _busy,
//                   onCamera: _takePhoto,
//                   onGallery: _pickFromGallery,
//                   onRemove: (i) =>
//                       ref.read(propertyDraftProvider.notifier).removePhotoAt(i),
//                 ),
//                 const SizedBox(height: 20),
//                 Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: AppColors.background,
//                     borderRadius: BorderRadius.circular(16),
//                     border: Border.all(color: AppColors.border),
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text('Land Measurement',
//                           style: textTheme.titleMedium?.copyWith(fontSize: 17)),
//                       const SizedBox(height: 10),
//                       Text(
//                         area == null
//                             ? 'Not measured'
//                             : '${formatArea(area)} Sq.Ft',
//                         style: const TextStyle(
//                           fontSize: 30,
//                           fontWeight: FontWeight.w800,
//                           color: AppColors.royalBlueDark,
//                         ),
//                       ),
//                       Text(
//                         measure == null
//                             ? 'Mark the land corners on the map to calculate area'
//                             : '(≈ ${formatDecimal(measure.acres, 3)} Acres) • $boundaryCount corners',
//                         style: textTheme.bodySmall,
//                       ),
//                       const SizedBox(height: 16),
//                       if (measure != null) ...[
//                         const SizedBox(height: 14),
//                         Wrap(
//                           spacing: 8,
//                           runSpacing: 8,
//                           children: [
//                             _UnitChip(
//                                 '${formatDecimal(measure.squareMetres, 1)} Sq.m'),
//                             _UnitChip(
//                                 '${formatDecimal(measure.cents, 2)} Cents'),
//                             _UnitChip(
//                                 '${formatDecimal(measure.hectares, 4)} Hectares'),
//                           ],
//                         ),
//                       ],
//                       const SizedBox(height: 16),
//                       OutlinedButton.icon(
//                         onPressed: _busy ? null : _openMapMeasurement,
//                         icon: const Icon(Icons.map_outlined),
//                         label: Text(area == null
//                             ? 'Mark Land Boundary on Map'
//                             : 'Edit Land Boundary'),
//                       ),
//                       if (measure != null) ...[
//                         const SizedBox(height: 8),
//                         Text(
//                             'Boundary edges are calculated from the marked corners.',
//                             style: textTheme.bodySmall),
//                         const SizedBox(height: 6),
//                         Row(children: [
//                           const Icon(Icons.place_rounded,
//                               size: 16, color: AppColors.error),
//                           const SizedBox(width: 4),
//                           Expanded(
//                             child: Text(
//                               ref.watch(propertyDraftProvider
//                                           .select((d) => d.locationCenter)) ==
//                                       null
//                                   ? 'Property pin not set'
//                                   : 'Property pin: ${ref.watch(propertyDraftProvider.select((d) => d.locationCenter))!.latitude.toStringAsFixed(6)}, '
//                                       '${ref.watch(propertyDraftProvider.select((d) => d.locationCenter))!.longitude.toStringAsFixed(6)}',
//                               style: textTheme.bodySmall,
//                             ),
//                           ),
//                         ]),
//                       ],
//                       const SizedBox(height: 12),
//                       const Text(
//                         'Map-based area is an estimate, not a certified survey. Confirm the boundary against official land records.',
//                         style: TextStyle(
//                             fontSize: 12, color: AppColors.textSecondary),
//                       ),
//                       if (_error != null) ...[
//                         const SizedBox(height: 10),
//                         Text(_error!,
//                             style: const TextStyle(color: AppColors.error)),
//                       ],
//                       const SizedBox(height: 16),
//                       SizedBox(
//                         width: double.infinity,
//                         child: PrimaryButton(
//                             label: 'Confirm', onPressed: _confirm),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class BoundaryResult {
//   const BoundaryResult({required this.points, this.pin});
//
//   final List<LatLng> points;
//
//   final LatLng? pin;
// }
//
// class MapBoundaryScreen extends StatefulWidget {
//   const MapBoundaryScreen({
//     super.key,
//     this.initialPoints = const [],
//     this.initialPin,
//   });
//
//   final List<LatLng> initialPoints;
//   final LatLng? initialPin;
//
//   @override
//   State<MapBoundaryScreen> createState() => _MapBoundaryScreenState();
// }
//
// enum _EditMode { boundary, pin }
//
// class _MapBoundaryScreenState extends State<MapBoundaryScreen> {
//   static const LatLng _defaultCenter = LatLng(20.5937, 78.9629);
//   static const Color _cornerColor = Colors.blue;
//
//   gm.GoogleMapController? _map;
//   final _searchController = TextEditingController();
//
//   late List<LatLng> _points;
//   LatLng? _pin;
//   late LatLng _cameraCentre;
//   bool _locating = false;
//   bool _searching = false;
//   PropertyMapType _type = PropertyMapType.hybrid;
//   _EditMode _mode = _EditMode.boundary;
//   List<_PlaceHit> _hits = const [];
//   final Map<int, gm.BitmapDescriptor> _cornerIcons = {};
//   final Set<int> _loadingIcons = {};
//
//   @override
//   void initState() {
//     super.initState();
//     _points = [...widget.initialPoints];
//     _pin = widget.initialPin;
//     _cameraCentre =
//         _pin ?? (_points.isNotEmpty ? _points.first : _defaultCenter);
//     if (_points.isEmpty && _pin == null) {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         if (mounted) _goToMyLocation();
//       });
//     }
//   }
//
//   @override
//   void dispose() {
//     _searchController.dispose();
//     _map?.dispose();
//     super.dispose();
//   }
//
//   void _ensureCornerIcons() {
//     for (var i = 0; i < _points.length; i++) {
//       if (_cornerIcons.containsKey(i) || !_loadingIcons.add(i)) continue;
//       MapMarkers.numbered(number: i + 1, color: _cornerColor).then((icon) {
//         if (!mounted) return;
//         setState(() => _cornerIcons[i] = icon);
//       });
//     }
//   }
//
//   Future<void> _goToMyLocation() async {
//     if (_locating) return;
//     setState(() => _locating = true);
//     try {
//       final enabled = await Geolocator.isLocationServiceEnabled();
//       if (!enabled) {
//         throw Exception('Turn on your device location service and try again.');
//       }
//       var permission = await Geolocator.checkPermission();
//       if (permission == LocationPermission.denied) {
//         permission = await Geolocator.requestPermission();
//       }
//       if (permission == LocationPermission.denied ||
//           permission == LocationPermission.deniedForever) {
//         throw Exception('Allow location permission to centre the map here.');
//       }
//       Position? position;
//       try {
//         position = await Geolocator.getCurrentPosition(
//           locationSettings: const LocationSettings(
//             accuracy: LocationAccuracy.high,
//             timeLimit: Duration(seconds: 12),
//           ),
//         );
//       } catch (_) {
//         try {
//           position = await Geolocator.getCurrentPosition(
//             locationSettings: const LocationSettings(
//               accuracy: LocationAccuracy.medium,
//               timeLimit: Duration(seconds: 8),
//             ),
//           );
//         } catch (_) {
//           position = await Geolocator.getLastKnownPosition();
//         }
//       }
//       if (position == null) {
//         throw Exception(
//             'Could not get your location. Move outdoors and retry.');
//       }
//       if (!mounted) return;
//       _move(LatLng(position.latitude, position.longitude), 18);
//     } catch (error) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//               content: Text(error.toString().replaceFirst('Exception: ', ''))),
//         );
//       }
//     } finally {
//       if (mounted) setState(() => _locating = false);
//     }
//   }
//
//   void _move(LatLng point, double zoom) {
//     _map?.animateCamera(gm.CameraUpdate.newLatLngZoom(point.toGoogle(), zoom));
//   }
//
//   Future<void> _search() async {
//     final q = _searchController.text.trim();
//     if (q.isEmpty) return;
//     FocusScope.of(context).unfocus();
//     if (!MapConfig.hasKey) {
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
//           content: Text('Add your Google Maps key in map_config.dart first.')));
//       return;
//     }
//     setState(() {
//       _searching = true;
//       _hits = const [];
//     });
//     try {
//       final uri = Uri.https('maps.googleapis.com', '/maps/api/geocode/json', {
//         'address': q,
//         'region': 'in',
//         'key': MapConfig.apiKey,
//       });
//       final response = await http.get(uri).timeout(const Duration(seconds: 15));
//       if (response.statusCode != 200) throw Exception('Search failed');
//       final body =
//           jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
//       final status = '${body['status']}';
//       if (status != 'OK' && status != 'ZERO_RESULTS') {
//         throw Exception('${body['error_message'] ?? status}');
//       }
//       final results = (body['results'] as List<dynamic>? ?? const []);
//       final hits = <_PlaceHit>[];
//       for (final item in results.take(6)) {
//         if (item is! Map) continue;
//         final loc = (item['geometry'] as Map?)?['location'] as Map?;
//         final lat = (loc?['lat'] as num?)?.toDouble();
//         final lng = (loc?['lng'] as num?)?.toDouble();
//         if (lat == null || lng == null) continue;
//         hits.add(_PlaceHit(
//           name: '${item['formatted_address'] ?? q}',
//           point: LatLng(lat, lng),
//         ));
//       }
//       if (!mounted) return;
//       setState(() => _hits = hits);
//       if (hits.isEmpty) {
//         ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(content: Text('No place found. Try another name.')));
//       }
//     } catch (_) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
//             content: Text('Could not search right now. Check your internet.')));
//       }
//     } finally {
//       if (mounted) setState(() => _searching = false);
//     }
//   }
//
//   Future<void> _enterCoordinates() async {
//     final lat =
//         TextEditingController(text: _pin?.latitude.toStringAsFixed(6) ?? '');
//     final lng =
//         TextEditingController(text: _pin?.longitude.toStringAsFixed(6) ?? '');
//     String? error;
//
//     final result = await showDialog<LatLng>(
//       context: context,
//       builder: (dialogContext) => StatefulBuilder(
//         builder: (context, setDialog) => AlertDialog(
//           title: const Text('Enter latitude & longitude'),
//           content: Column(mainAxisSize: MainAxisSize.min, children: [
//             const Text(
//                 'Type the exact coordinates of the property (for example from Google Maps: long-press the spot and copy the numbers).',
//                 style: TextStyle(fontSize: 12)),
//             const SizedBox(height: 12),
//             TextField(
//               controller: lat,
//               keyboardType: const TextInputType.numberWithOptions(
//                   decimal: true, signed: true),
//               decoration: const InputDecoration(
//                   labelText: 'Latitude', hintText: 'e.g. 11.934100'),
//             ),
//             const SizedBox(height: 10),
//             TextField(
//               controller: lng,
//               keyboardType: const TextInputType.numberWithOptions(
//                   decimal: true, signed: true),
//               decoration: const InputDecoration(
//                   labelText: 'Longitude', hintText: 'e.g. 79.830000'),
//             ),
//             if (error != null) ...[
//               const SizedBox(height: 8),
//               Text(error!, style: const TextStyle(color: AppColors.error)),
//             ],
//           ]),
//           actions: [
//             TextButton(
//                 onPressed: () => Navigator.pop(dialogContext),
//                 child: const Text('Cancel')),
//             FilledButton(
//               onPressed: () {
//                 final la =
//                     double.tryParse(lat.text.trim().replaceAll(',', '.'));
//                 final lo =
//                     double.tryParse(lng.text.trim().replaceAll(',', '.'));
//                 if (la == null ||
//                     lo == null ||
//                     la < -90 ||
//                     la > 90 ||
//                     lo < -180 ||
//                     lo > 180) {
//                   setDialog(() => error =
//                       'Latitude must be -90..90 and longitude -180..180.');
//                   return;
//                 }
//                 Navigator.pop(dialogContext, LatLng(la, lo));
//               },
//               child: const Text('Set pin'),
//             ),
//           ],
//         ),
//       ),
//     );
//     lat.dispose();
//     lng.dispose();
//     if (result != null && mounted) {
//       setState(() => _pin = result);
//       _move(result, 18);
//     }
//   }
//
//   void _onTap(gm.LatLng tapped) {
//     final point = tapped.toLatLng();
//     setState(() {
//       _hits = const [];
//       if (_mode == _EditMode.pin) {
//         _pin = point;
//       } else {
//         _points.add(point);
//       }
//     });
//   }
//
//   double get _areaSqFt => PolygonMeasurement.areaSquareFeet(_points);
//
//   double _edgeFeet(LatLng a, LatLng b) =>
//       PolygonMeasurement.edgeLengthFeet(a, b);
//
//   LatLng? get _effectivePin {
//     if (_pin != null) return _pin;
//     if (_points.length >= 3) return centreOf(_points);
//     return null;
//   }
//
//   Future<void> _pickMapType() async {
//     final t = await pickMapType(context, _type);
//     if (t != null && mounted) setState(() => _type = t);
//   }
//
//   Set<gm.Marker> _markers(LatLng? pin, bool pinIsManual) => {
//         for (var i = 0; i < _points.length; i++)
//           gm.Marker(
//             markerId: gm.MarkerId('corner-$i'),
//             position: _points[i].toGoogle(),
//             anchor: const Offset(.5, .5),
//             draggable: true,
//             onDragEnd: (p) => setState(() => _points[i] = p.toLatLng()),
//             icon: _cornerIcons[i] ??
//                 gm.BitmapDescriptor.defaultMarkerWithHue(
//                     gm.BitmapDescriptor.hueAzure),
//           ),
//         if (pin != null)
//           gm.Marker(
//             markerId: const gm.MarkerId('pin'),
//             position: pin.toGoogle(),
//             draggable: pinIsManual,
//             onDragEnd: (p) => setState(() => _pin = p.toLatLng()),
//             icon: gm.BitmapDescriptor.defaultMarkerWithHue(pinIsManual
//                 ? gm.BitmapDescriptor.hueRed
//                 : gm.BitmapDescriptor.hueOrange),
//           ),
//       };
//
//   @override
//   Widget build(BuildContext context) {
//     _ensureCornerIcons();
//
//     final pin = _effectivePin;
//     final pinIsManual = _pin != null;
//
//     final polylines = <gm.Polyline>{
//       if (_points.length >= 2 && _points.length < 3)
//         gm.Polyline(
//           polylineId: const gm.PolylineId('path'),
//           points: [for (final p in _points) p.toGoogle()],
//           width: 4,
//           color: Colors.yellow,
//         ),
//     };
//     final polygons = <gm.Polygon>{
//       if (_points.length >= 3)
//         gm.Polygon(
//           polygonId: const gm.PolygonId('land'),
//           points: [for (final p in _points) p.toGoogle()],
//           fillColor: Colors.lightGreenAccent.withValues(alpha: .18),
//           strokeColor: Colors.lightGreenAccent,
//           strokeWidth: 3,
//         ),
//     };
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Mark Land Boundary & Pin'),
//         actions: [
//           IconButton(
//             tooltip: 'Map type',
//             onPressed: _pickMapType,
//             icon: const Icon(Icons.layers_outlined),
//           ),
//           IconButton(
//             tooltip: 'My current location',
//             onPressed: _locating ? null : _goToMyLocation,
//             icon: _locating
//                 ? const SizedBox(
//                     width: 18,
//                     height: 18,
//                     child: CircularProgressIndicator(strokeWidth: 2))
//                 : const Icon(Icons.my_location_rounded),
//           ),
//         ],
//       ),
//       body: Column(children: [
//         Padding(
//           padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
//           child: TextField(
//             controller: _searchController,
//             textInputAction: TextInputAction.search,
//             onSubmitted: (_) => _search(),
//             decoration: InputDecoration(
//               isDense: true,
//               hintText: 'Search village, street or place name',
//               prefixIcon: const Icon(Icons.search_rounded),
//               suffixIcon: _searching
//                   ? const Padding(
//                       padding: EdgeInsets.all(12),
//                       child: SizedBox(
//                           width: 16,
//                           height: 16,
//                           child: CircularProgressIndicator(strokeWidth: 2)),
//                     )
//                   : IconButton(
//                       icon: const Icon(Icons.arrow_forward_rounded),
//                       onPressed: _search),
//             ),
//           ),
//         ),
//         if (_hits.isNotEmpty)
//           Container(
//             constraints: const BoxConstraints(maxHeight: 170),
//             margin: const EdgeInsets.symmetric(horizontal: 12),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(color: AppColors.border),
//             ),
//             child: ListView(
//               shrinkWrap: true,
//               children: [
//                 for (final h in _hits)
//                   ListTile(
//                     dense: true,
//                     leading: const Icon(Icons.place_outlined, size: 20),
//                     title: Text(h.name,
//                         maxLines: 2, overflow: TextOverflow.ellipsis),
//                     onTap: () {
//                       setState(() => _hits = const []);
//                       _move(h.point, 17);
//                     },
//                   ),
//               ],
//             ),
//           ),
//         Padding(
//           padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
//           child: Row(children: [
//             Expanded(
//               child: SegmentedButton<_EditMode>(
//                 showSelectedIcon: false,
//                 segments: const [
//                   ButtonSegment(
//                       value: _EditMode.boundary,
//                       icon: Icon(Icons.crop_free_rounded, size: 18),
//                       label: Text('Mark corners')),
//                   ButtonSegment(
//                       value: _EditMode.pin,
//                       icon: Icon(Icons.place_rounded, size: 18),
//                       label: Text('Drop pin')),
//                 ],
//                 selected: {_mode},
//                 onSelectionChanged: (s) => setState(() => _mode = s.first),
//               ),
//             ),
//           ]),
//         ),
//         Expanded(
//           child: Stack(children: [
//             Positioned.fill(
//               child: gm.GoogleMap(
//                 initialCameraPosition: gm.CameraPosition(
//                   target: _cameraCentre.toGoogle(),
//                   zoom: (_pin != null || _points.isNotEmpty) ? 17 : 5,
//                 ),
//                 mapType: _type.googleType,
//                 markers: _markers(pin, pinIsManual),
//                 polylines: polylines,
//                 polygons: polygons,
//                 onMapCreated: (c) {
//                   _map = c;
//                   if (_points.length >= 2) {
//                     WidgetsBinding.instance.addPostFrameCallback((_) =>
//                         fitCameraTo(_map, _points,
//                             padding: 60, singleZoom: 18));
//                   }
//                 },
//                 onCameraMove: (p) => _cameraCentre = p.target.toLatLng(),
//                 onTap: _onTap,
//                 zoomControlsEnabled: false,
//                 mapToolbarEnabled: false,
//                 myLocationEnabled: false,
//                 myLocationButtonEnabled: false,
//                 compassEnabled: true,
//                 buildingsEnabled: true,
//                 minMaxZoomPreference: const gm.MinMaxZoomPreference(3, 21),
//               ),
//             ),
//             Positioned(
//               left: 12,
//               top: 12,
//               child: Container(
//                 padding:
//                     const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withValues(alpha: .93),
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Text(_type.label,
//                     style: const TextStyle(
//                         fontSize: 11, fontWeight: FontWeight.w800)),
//               ),
//             ),
//             Positioned(
//               right: 12,
//               top: 12,
//               child: Column(children: [
//                 _MiniButton(
//                     icon: Icons.add_rounded,
//                     tooltip: 'Zoom in',
//                     onTap: () => _map?.animateCamera(gm.CameraUpdate.zoomIn())),
//                 const SizedBox(height: 8),
//                 _MiniButton(
//                     icon: Icons.remove_rounded,
//                     tooltip: 'Zoom out',
//                     onTap: () =>
//                         _map?.animateCamera(gm.CameraUpdate.zoomOut())),
//                 const SizedBox(height: 8),
//                 _MiniButton(
//                     icon: Icons.pin_drop_outlined,
//                     tooltip: 'Put the pin at the map centre',
//                     onTap: () => setState(() => _pin = _cameraCentre)),
//                 const SizedBox(height: 8),
//                 _MiniButton(
//                     icon: Icons.edit_location_alt_outlined,
//                     tooltip: 'Enter latitude & longitude',
//                     onTap: _enterCoordinates),
//               ]),
//             ),
//           ]),
//         ),
//         Container(
//           padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
//           color: Colors.white,
//           child: SafeArea(
//             top: false,
//             child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Text(
//                     _mode == _EditMode.boundary
//                         ? 'Tap each land corner in order (at least 3). Drag a corner to adjust it.'
//                         : 'Tap the exact spot to drop the property pin. Drag the pin to adjust it.',
//                     style: const TextStyle(fontSize: 12),
//                   ),
//                   const SizedBox(height: 4),
//                   Row(children: [
//                     Text('${_points.length} corners',
//                         style: const TextStyle(fontWeight: FontWeight.w700)),
//                     if (_points.length >= 3) ...[
//                       const Text('  •  '),
//                       Text('${formatArea(_areaSqFt)} Sq.Ft',
//                           style: const TextStyle(
//                               fontWeight: FontWeight.w800,
//                               color: AppColors.royalBlueDark)),
//                     ],
//                     const Spacer(),
//                     TextButton(
//                         onPressed: _points.isEmpty
//                             ? null
//                             : () => setState(() => _points.removeLast()),
//                         child: const Text('Undo')),
//                     TextButton(
//                         onPressed: (_points.isEmpty && _pin == null)
//                             ? null
//                             : () => setState(() {
//                                   _points.clear();
//                                   _pin = null;
//                                 }),
//                         child: const Text('Clear all')),
//                   ]),
//                   Text(
//                     pin == null
//                         ? 'Pin: not set'
//                         : 'Pin ${pinIsManual ? '' : '(auto - centre of land) '}: '
//                             '${pin.latitude.toStringAsFixed(6)}, ${pin.longitude.toStringAsFixed(6)}',
//                     style: const TextStyle(
//                         fontSize: 12, color: AppColors.textSecondary),
//                   ),
//                   if (_points.length >= 2)
//                     SizedBox(
//                       height: 46,
//                       child: ListView.builder(
//                         itemCount: _points.length >= 3
//                             ? _points.length
//                             : _points.length - 1,
//                         itemBuilder: (context, index) {
//                           final next = _points[(index + 1) % _points.length];
//                           return Text(
//                               'Edge ${index + 1}: ${formatDecimal(_edgeFeet(_points[index], next), 1)} ft',
//                               style: const TextStyle(fontSize: 11));
//                         },
//                       ),
//                     ),
//                   const SizedBox(height: 6),
//                   SizedBox(
//                     width: double.infinity,
//                     child: FilledButton(
//                       onPressed: (_points.length < 3 && _pin == null)
//                           ? null
//                           : () => Navigator.of(context).pop(BoundaryResult(
//                               points: _points, pin: _pin ?? _effectivePin)),
//                       child: Text(_points.length >= 3
//                           ? 'Use This Boundary & Pin'
//                           : 'Use Pin Only (agricultural land)'),
//                     ),
//                   ),
//                 ]),
//           ),
//         ),
//       ]),
//     );
//   }
// }
//
// class _PlaceHit {
//   const _PlaceHit({required this.name, required this.point});
//
//   final String name;
//   final LatLng point;
// }
//
// class _MiniButton extends StatelessWidget {
//   const _MiniButton({required this.icon, required this.onTap, this.tooltip});
//
//   final IconData icon;
//   final VoidCallback onTap;
//   final String? tooltip;
//
//   @override
//   Widget build(BuildContext context) => Tooltip(
//         message: tooltip ?? '',
//         child: Material(
//           color: Colors.white,
//           elevation: 3,
//           shape: const CircleBorder(),
//           child: InkWell(
//             customBorder: const CircleBorder(),
//             onTap: onTap,
//             child: SizedBox(
//                 width: 40,
//                 height: 40,
//                 child: Icon(icon, color: AppColors.textPrimary)),
//           ),
//         ),
//       );
// }
//
// class _PhotoSection extends StatelessWidget {
//   const _PhotoSection({
//     required this.photos,
//     required this.busy,
//     required this.onCamera,
//     required this.onGallery,
//     required this.onRemove,
//   });
//
//   final List<CapturedPhoto> photos;
//   final bool busy;
//   final VoidCallback onCamera;
//   final VoidCallback onGallery;
//   final ValueChanged<int> onRemove;
//
//   @override
//   Widget build(BuildContext context) {
//     final full = photos.length >= kMaxPropertyPhotos;
//     final canAdd = !busy && !full;
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         ClipRRect(
//           borderRadius: BorderRadius.circular(16),
//           child: SizedBox(
//             height: 200,
//             width: double.infinity,
//             child: photos.isEmpty
//                 ? Container(
//                     decoration: const BoxDecoration(
//                       gradient: LinearGradient(
//                         begin: Alignment.topCenter,
//                         end: Alignment.bottomCenter,
//                         colors: [Color(0xFFCFE8C8), Color(0xFF8CC47E)],
//                       ),
//                     ),
//                     child: const Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(Icons.add_a_photo_rounded,
//                             size: 44, color: AppColors.royalBlueDark),
//                         SizedBox(height: 8),
//                         Text('Add photos of your property',
//                             style: TextStyle(
//                                 fontWeight: FontWeight.w700,
//                                 color: AppColors.textPrimary)),
//                       ],
//                     ),
//                   )
//                 : Stack(
//                     fit: StackFit.expand,
//                     children: [
//                       Image.memory(
//                         photos.first.bytes,
//                         fit: BoxFit.cover,
//                         cacheWidth: 1200,
//                         gaplessPlayback: true,
//                       ),
//                       const Positioned(
//                         left: 10,
//                         top: 10,
//                         child: _Tag(text: 'Cover photo'),
//                       ),
//                       if (busy)
//                         const Center(child: CircularProgressIndicator()),
//                     ],
//                   ),
//           ),
//         ),
//         const SizedBox(height: 12),
//         Row(
//           children: [
//             Expanded(
//               child: FilledButton.icon(
//                 onPressed: canAdd ? onCamera : null,
//                 icon: const Icon(Icons.photo_camera_rounded),
//                 label: const Text('Take Photo'),
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: OutlinedButton.icon(
//                 onPressed: canAdd ? onGallery : null,
//                 icon: const Icon(Icons.photo_library_outlined),
//                 label: const Text('Gallery'),
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 8),
//         Text(
//           '${photos.length}/$kMaxPropertyPhotos photos'
//           '${full ? ' (limit reached)' : ''}',
//           style: Theme.of(context).textTheme.bodySmall,
//         ),
//         if (photos.isNotEmpty) ...[
//           const SizedBox(height: 8),
//           SizedBox(
//             height: 76,
//             child: ListView.separated(
//               scrollDirection: Axis.horizontal,
//               itemCount: photos.length,
//               separatorBuilder: (_, __) => const SizedBox(width: 8),
//               itemBuilder: (context, i) => Stack(
//                 children: [
//                   ClipRRect(
//                     borderRadius: BorderRadius.circular(10),
//                     child: Image.memory(
//                       photos[i].bytes,
//                       width: 76,
//                       height: 76,
//                       fit: BoxFit.cover,
//                       cacheWidth: 200,
//                       gaplessPlayback: true,
//                     ),
//                   ),
//                   Positioned(
//                     right: 2,
//                     top: 2,
//                     child: InkWell(
//                       onTap: () => onRemove(i),
//                       child: Container(
//                         padding: const EdgeInsets.all(2),
//                         decoration: const BoxDecoration(
//                           color: Colors.black54,
//                           shape: BoxShape.circle,
//                         ),
//                         child: const Icon(Icons.close_rounded,
//                             size: 14, color: Colors.white),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ],
//     );
//   }
// }
//
// class _Tag extends StatelessWidget {
//   const _Tag({required this.text});
//
//   final String text;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: Colors.black54,
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Text(
//         text,
//         style: const TextStyle(
//             color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
//       ),
//     );
//   }
// }
//
// class _UnitChip extends StatelessWidget {
//   const _UnitChip(this.text);
//
//   final String text;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//       decoration: BoxDecoration(
//         color: AppColors.skyBlue,
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Text(
//         text,
//         style: const TextStyle(
//             fontSize: 12,
//             fontWeight: FontWeight.w600,
//             color: AppColors.royalBlueDark),
//       ),
//     );
//   }
// }

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_maps_flutter/google_maps_flutter.dart' as gm;
import 'package:indo_estate/core/config/map_config.dart';
import 'package:indo_estate/features/maps/data/map_helpers.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/number_format.dart';
import '../../../core/utils/ui_helpers.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/step_indicator.dart';
import '../../measurement/conversions/area_measurement.dart';
import '../../measurement/utils/polygon_measurement.dart';
import '../data/photo_picker_service.dart';
import '../data/property_draft_provider.dart';

class CaptureMeasureScreen extends ConsumerStatefulWidget {
  const CaptureMeasureScreen({super.key});

  @override
  ConsumerState<CaptureMeasureScreen> createState() =>
      _CaptureMeasureScreenState();
}

class _CaptureMeasureScreenState extends ConsumerState<CaptureMeasureScreen> {
  final _picker = PhotoPickerService();
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      if (ref.read(propertyDraftProvider).submittedPropertyId != null) {
        ref.read(propertyDraftProvider.notifier).reset();
      }
    });
  }

  Future<void> _takePhoto() async {
    setState(() => _busy = true);
    try {
      final photo = await _picker.takePhoto();
      if (photo == null || !mounted) return;
      _reportAdded(
        ref.read(propertyDraftProvider.notifier).addPhotos([photo]),
        1,
      );
    } on PhotoPickerException catch (e) {
      if (mounted) showInfo(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickFromGallery() async {
    setState(() => _busy = true);
    try {
      final photos = await _picker.pickFromGallery();
      if (photos.isEmpty || !mounted) return;
      _reportAdded(
        ref.read(propertyDraftProvider.notifier).addPhotos(photos),
        photos.length,
      );
    } on PhotoPickerException catch (e) {
      if (mounted) showInfo(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _reportAdded(int added, int tried) {
    setState(() => _error = null);
    if (added == 0) {
      showInfo(context,
          'Nothing was added. The photo is already in the list or the limit is reached.');
    } else if (added < tried) {
      showInfo(context, 'Added $added. Duplicate photos were skipped.');
    }
  }

  Future<void> _openMapMeasurement() async {
    final draftNow = ref.read(propertyDraftProvider);
    final result = await Navigator.of(context).push<BoundaryResult>(
      MaterialPageRoute(
        builder: (_) => MapBoundaryScreen(
          initialPoints: draftNow.boundaryPoints,
          initialPin: draftNow.pin,
        ),
      ),
    );
    if (!mounted || result == null) return;
    final points = result.points;
    final areaSqFt = _polygonAreaSqFt(points);
    if (points.length < 3 || areaSqFt <= 0) {
      final pin = result.pin;
      if (pin == null) {
        showInfo(context,
            'Mark at least three corners, or drop a pin / enter latitude and longitude.');
        return;
      }
      final area = await _askManualArea();
      if (!mounted || area == null) return;
      ref
          .read(propertyDraftProvider.notifier)
          .setPinOnlyMeasurement(areaSqFt: area, pin: pin);
      setState(() => _error = null);
      return;
    }
    ref.read(propertyDraftProvider.notifier).setMapMeasurement(
          areaSqFt: areaSqFt,
          boundaryPoints: points,
          pin: result.pin,
        );
    setState(() => _error = null);
  }

  Future<double?> _askManualArea() async {
    final controller = TextEditingController();
    var unit = 'Acre';
    const factors = {
      'Sq.Ft': 1.0,
      'Cent': 435.6,
      'Guntha': 1089.0,
      'Acre': 43560.0,
      'Sq.M': 10.7639,
    };
    final result = await showDialog<double>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Enter land area'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text(
                'The pin marks the exact location. Enter the total land area as per your documents.',
                style: TextStyle(fontSize: 13)),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  autofocus: true,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Area'),
                ),
              ),
              const SizedBox(width: 12),
              DropdownButton<String>(
                value: unit,
                items: [
                  for (final u in factors.keys)
                    DropdownMenuItem(value: u, child: Text(u)),
                ],
                onChanged: (v) => setLocal(() => unit = v ?? unit),
              ),
            ]),
          ]),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final v = double.tryParse(controller.text.trim());
                if (v == null || v <= 0) return;
                Navigator.pop(ctx, v * factors[unit]!);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    return result;
  }

  double _polygonAreaSqFt(List<LatLng> points) =>
      PolygonMeasurement.areaSquareFeet(points);

  void _confirm() {
    final draft = ref.read(propertyDraftProvider);
    if (draft.photos.isEmpty) {
      setState(() => _error = 'Add at least one photo of the property.');
      return;
    }
    if (draft.areaSqFt == null ||
        draft.areaSqFt! <= 0 ||
        draft.measurementSource != MeasurementSource.mapPolygon ||
        (draft.boundaryPoints.length < 3 && draft.pin == null)) {
      setState(() => _error =
          'Mark the land corners on the map, or drop a pin and enter the area.');
      return;
    }
    setState(() => _error = null);
    context.push(AppRoutes.valuation);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final photos = ref.watch(propertyDraftProvider.select((d) => d.photos));
    final area = ref.watch(propertyDraftProvider.select((d) => d.areaSqFt));
    final measure = area == null ? null : AreaMeasurement(area);
    final boundaryCount =
        ref.watch(propertyDraftProvider.select((d) => d.boundaryPoints.length));

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Capture & Measure',
            style: TextStyle(fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                const StepIndicator(total: 4, current: 2),
                const SizedBox(height: 20),
                _PhotoSection(
                  photos: photos,
                  busy: _busy,
                  onCamera: _takePhoto,
                  onGallery: _pickFromGallery,
                  onRemove: (i) =>
                      ref.read(propertyDraftProvider.notifier).removePhotoAt(i),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Land Measurement',
                          style: textTheme.titleMedium?.copyWith(fontSize: 17)),
                      const SizedBox(height: 10),
                      Text(
                        area == null
                            ? 'Not measured'
                            : '${formatArea(area)} Sq.Ft',
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: AppColors.royalBlueDark,
                        ),
                      ),
                      Text(
                        measure == null
                            ? 'Mark the land corners on the map to calculate area'
                            : '(≈ ${formatDecimal(measure.acres, 3)} Acres) • $boundaryCount corners',
                        style: textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      if (measure != null) ...[
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _UnitChip(
                                '${formatDecimal(measure.squareMetres, 1)} Sq.m'),
                            _UnitChip(
                                '${formatDecimal(measure.cents, 2)} Cents'),
                            _UnitChip(
                                '${formatDecimal(measure.hectares, 4)} Hectares'),
                          ],
                        ),
                      ],
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: _busy ? null : _openMapMeasurement,
                        icon: const Icon(Icons.map_outlined),
                        label: Text(area == null
                            ? 'Mark Land Boundary on Map'
                            : 'Edit Land Boundary'),
                      ),
                      if (measure != null) ...[
                        const SizedBox(height: 8),
                        Text(
                            'Boundary edges are calculated from the marked corners.',
                            style: textTheme.bodySmall),
                        const SizedBox(height: 6),
                        Row(children: [
                          const Icon(Icons.place_rounded,
                              size: 16, color: AppColors.error),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              ref.watch(propertyDraftProvider
                                          .select((d) => d.locationCenter)) ==
                                      null
                                  ? 'Property pin not set'
                                  : 'Property pin: ${ref.watch(propertyDraftProvider.select((d) => d.locationCenter))!.latitude.toStringAsFixed(6)}, '
                                      '${ref.watch(propertyDraftProvider.select((d) => d.locationCenter))!.longitude.toStringAsFixed(6)}',
                              style: textTheme.bodySmall,
                            ),
                          ),
                        ]),
                      ],
                      const SizedBox(height: 12),
                      const Text(
                        'Map-based area is an estimate, not a certified survey. Confirm the boundary against official land records.',
                        style: TextStyle(
                            fontSize: 12, color: AppColors.textSecondary),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 10),
                        Text(_error!,
                            style: const TextStyle(color: AppColors.error)),
                      ],
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: PrimaryButton(
                            label: 'Confirm', onPressed: _confirm),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BoundaryResult {
  const BoundaryResult({required this.points, this.pin});

  final List<LatLng> points;

  final LatLng? pin;
}

class MapBoundaryScreen extends StatefulWidget {
  const MapBoundaryScreen({
    super.key,
    this.initialPoints = const [],
    this.initialPin,
  });

  final List<LatLng> initialPoints;
  final LatLng? initialPin;

  @override
  State<MapBoundaryScreen> createState() => _MapBoundaryScreenState();
}

enum _EditMode { boundary, pin }

class _MapBoundaryScreenState extends State<MapBoundaryScreen> {
  static const LatLng _defaultCenter = LatLng(20.5937, 78.9629);
  static const Color _cornerColor = Colors.blue;

  gm.GoogleMapController? _map;
  final _searchController = TextEditingController();

  late List<LatLng> _points;
  LatLng? _pin;
  late LatLng _cameraCentre;
  bool _locating = false;
  bool _searching = false;
  PropertyMapType _type = PropertyMapType.hybrid;
  _EditMode _mode = _EditMode.boundary;
  List<_PlaceHit> _hits = const [];
  final Map<int, gm.BitmapDescriptor> _cornerIcons = {};
  final Set<int> _loadingIcons = {};

  @override
  void initState() {
    super.initState();
    _points = [...widget.initialPoints];
    _pin = widget.initialPin;
    _cameraCentre =
        _pin ?? (_points.isNotEmpty ? _points.first : _defaultCenter);
    if (_points.isEmpty && _pin == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _goToMyLocation();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _map?.dispose();
    super.dispose();
  }

  void _ensureCornerIcons() {
    for (var i = 0; i < _points.length; i++) {
      if (_cornerIcons.containsKey(i) || !_loadingIcons.add(i)) continue;
      MapMarkers.numbered(number: i + 1, color: _cornerColor).then((icon) {
        if (!mounted) return;
        setState(() => _cornerIcons[i] = icon);
      });
    }
  }

  Future<void> _goToMyLocation() async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        throw Exception('Turn on your device location service and try again.');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Allow location permission to centre the map here.');
      }
      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 12),
          ),
        );
      } catch (_) {
        try {
          position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.medium,
              timeLimit: Duration(seconds: 8),
            ),
          );
        } catch (_) {
          position = await Geolocator.getLastKnownPosition();
        }
      }
      if (position == null) {
        throw Exception(
            'Could not get your location. Move outdoors and retry.');
      }
      if (!mounted) return;
      _move(LatLng(position.latitude, position.longitude), 18);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(error.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _move(LatLng point, double zoom) {
    _map?.animateCamera(gm.CameraUpdate.newLatLngZoom(point.toGoogle(), zoom));
  }

  Future<void> _search() async {
    final q = _searchController.text.trim();
    if (q.isEmpty) return;
    FocusScope.of(context).unfocus();
    if (!MapConfig.hasKey) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Add your Google Maps key in map_config.dart first.')));
      return;
    }
    setState(() {
      _searching = true;
      _hits = const [];
    });
    try {
      final uri = Uri.https('maps.googleapis.com', '/maps/api/geocode/json', {
        'address': q,
        'region': 'in',
        'key': MapConfig.apiKey,
      });
      final response = await http.get(uri).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) throw Exception('Search failed');
      final body =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final status = '${body['status']}';
      if (status != 'OK' && status != 'ZERO_RESULTS') {
        throw Exception('${body['error_message'] ?? status}');
      }
      final results = (body['results'] as List<dynamic>? ?? const []);
      final hits = <_PlaceHit>[];
      for (final item in results.take(6)) {
        if (item is! Map) continue;
        final loc = (item['geometry'] as Map?)?['location'] as Map?;
        final lat = (loc?['lat'] as num?)?.toDouble();
        final lng = (loc?['lng'] as num?)?.toDouble();
        if (lat == null || lng == null) continue;
        hits.add(_PlaceHit(
          name: '${item['formatted_address'] ?? q}',
          point: LatLng(lat, lng),
        ));
      }
      if (!mounted) return;
      setState(() => _hits = hits);
      if (hits.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No place found. Try another name.')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Could not search right now. Check your internet.')));
      }
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<void> _enterCoordinates() async {
    final lat =
        TextEditingController(text: _pin?.latitude.toStringAsFixed(6) ?? '');
    final lng =
        TextEditingController(text: _pin?.longitude.toStringAsFixed(6) ?? '');
    String? error;

    final result = await showDialog<LatLng>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialog) => AlertDialog(
          title: const Text('Enter latitude & longitude'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text(
                'Type the exact coordinates of the property (for example from Google Maps: long-press the spot and copy the numbers).',
                style: TextStyle(fontSize: 12)),
            const SizedBox(height: 12),
            TextField(
              controller: lat,
              keyboardType: const TextInputType.numberWithOptions(
                  decimal: true, signed: true),
              decoration: const InputDecoration(
                  labelText: 'Latitude', hintText: 'e.g. 11.934100'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: lng,
              keyboardType: const TextInputType.numberWithOptions(
                  decimal: true, signed: true),
              decoration: const InputDecoration(
                  labelText: 'Longitude', hintText: 'e.g. 79.830000'),
            ),
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(error!, style: const TextStyle(color: AppColors.error)),
            ],
          ]),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final la =
                    double.tryParse(lat.text.trim().replaceAll(',', '.'));
                final lo =
                    double.tryParse(lng.text.trim().replaceAll(',', '.'));
                if (la == null ||
                    lo == null ||
                    la < -90 ||
                    la > 90 ||
                    lo < -180 ||
                    lo > 180) {
                  setDialog(() => error =
                      'Latitude must be -90..90 and longitude -180..180.');
                  return;
                }
                Navigator.pop(dialogContext, LatLng(la, lo));
              },
              child: const Text('Set pin'),
            ),
          ],
        ),
      ),
    );
    lat.dispose();
    lng.dispose();
    if (result != null && mounted) {
      setState(() => _pin = result);
      _move(result, 18);
    }
  }

  void _onTap(gm.LatLng tapped) {
    final point = tapped.toLatLng();
    setState(() {
      _hits = const [];
      if (_mode == _EditMode.pin) {
        _pin = point;
      } else {
        _points.add(point);
      }
    });
  }

  double get _areaSqFt => PolygonMeasurement.areaSquareFeet(_points);

  double _edgeFeet(LatLng a, LatLng b) =>
      PolygonMeasurement.edgeLengthFeet(a, b);

  LatLng? get _effectivePin {
    if (_pin != null) return _pin;
    if (_points.length >= 3) return centreOf(_points);
    return null;
  }

  Future<void> _pickMapType() async {
    final t = await pickMapType(context, _type);
    if (t != null && mounted) setState(() => _type = t);
  }

  Set<gm.Marker> _markers(LatLng? pin, bool pinIsManual) => {
        for (var i = 0; i < _points.length; i++)
          gm.Marker(
            markerId: gm.MarkerId('corner-$i'),
            position: _points[i].toGoogle(),
            anchor: const Offset(.5, .5),
            draggable: true,
            onDragEnd: (p) => setState(() => _points[i] = p.toLatLng()),
            icon: _cornerIcons[i] ??
                gm.BitmapDescriptor.defaultMarkerWithHue(
                    gm.BitmapDescriptor.hueAzure),
          ),
        if (pin != null)
          gm.Marker(
            markerId: const gm.MarkerId('pin'),
            position: pin.toGoogle(),
            draggable: pinIsManual,
            onDragEnd: (p) => setState(() => _pin = p.toLatLng()),
            icon: gm.BitmapDescriptor.defaultMarkerWithHue(pinIsManual
                ? gm.BitmapDescriptor.hueRed
                : gm.BitmapDescriptor.hueOrange),
          ),
      };

  @override
  Widget build(BuildContext context) {
    _ensureCornerIcons();

    final pin = _effectivePin;
    final pinIsManual = _pin != null;

    final polylines = <gm.Polyline>{
      if (_points.length >= 2 && _points.length < 3)
        gm.Polyline(
          polylineId: const gm.PolylineId('path'),
          points: [for (final p in _points) p.toGoogle()],
          width: 4,
          color: Colors.yellow,
        ),
    };
    final polygons = <gm.Polygon>{
      if (_points.length >= 3)
        gm.Polygon(
          polygonId: const gm.PolygonId('land'),
          points: [for (final p in _points) p.toGoogle()],
          fillColor: Colors.lightGreenAccent.withValues(alpha: .18),
          strokeColor: Colors.lightGreenAccent,
          strokeWidth: 3,
        ),
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mark Land Boundary & Pin'),
        actions: [
          IconButton(
            tooltip: 'Map type',
            onPressed: _pickMapType,
            icon: const Icon(Icons.layers_outlined),
          ),
          IconButton(
            tooltip: 'My current location',
            onPressed: _locating ? null : _goToMyLocation,
            icon: _locating
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.my_location_rounded),
          ),
        ],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            decoration: InputDecoration(
              isDense: true,
              hintText: 'Search village, street or place name',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searching
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2)),
                    )
                  : IconButton(
                      icon: const Icon(Icons.arrow_forward_rounded),
                      onPressed: _search),
            ),
          ),
        ),
        if (_hits.isNotEmpty)
          Container(
            constraints: const BoxConstraints(maxHeight: 170),
            margin: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final h in _hits)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.place_outlined, size: 20),
                    title: Text(h.name,
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                    onTap: () {
                      setState(() => _hits = const []);
                      _move(h.point, 17);
                    },
                  ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
          child: Row(children: [
            Expanded(
              child: SegmentedButton<_EditMode>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                      value: _EditMode.boundary,
                      icon: Icon(Icons.crop_free_rounded, size: 18),
                      label: Text('Mark corners')),
                  ButtonSegment(
                      value: _EditMode.pin,
                      icon: Icon(Icons.place_rounded, size: 18),
                      label: Text('Drop pin')),
                ],
                selected: {_mode},
                onSelectionChanged: (s) => setState(() => _mode = s.first),
              ),
            ),
          ]),
        ),
        Expanded(
          child: Stack(children: [
            Positioned.fill(
              child: gm.GoogleMap(
                initialCameraPosition: gm.CameraPosition(
                  target: _cameraCentre.toGoogle(),
                  zoom: (_pin != null || _points.isNotEmpty) ? 17 : 5,
                ),
                mapType: _type.googleType,
                markers: _markers(pin, pinIsManual),
                polylines: polylines,
                polygons: polygons,
                onMapCreated: (c) {
                  _map = c;
                  if (_points.length >= 2) {
                    WidgetsBinding.instance.addPostFrameCallback((_) =>
                        fitCameraTo(_map, _points,
                            padding: 60, singleZoom: 18));
                  }
                },
                onCameraMove: (p) => _cameraCentre = p.target.toLatLng(),
                onTap: _onTap,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                myLocationEnabled: false,
                myLocationButtonEnabled: false,
                compassEnabled: true,
                buildingsEnabled: true,
                minMaxZoomPreference: const gm.MinMaxZoomPreference(3, 21),
              ),
            ),
            Positioned(
              left: 12,
              top: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .93),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(_type.label,
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w800)),
              ),
            ),
            Positioned(
              right: 12,
              top: 12,
              child: Column(children: [
                _MiniButton(
                    icon: Icons.add_rounded,
                    tooltip: 'Zoom in',
                    onTap: () => _map?.animateCamera(gm.CameraUpdate.zoomIn())),
                const SizedBox(height: 8),
                _MiniButton(
                    icon: Icons.remove_rounded,
                    tooltip: 'Zoom out',
                    onTap: () =>
                        _map?.animateCamera(gm.CameraUpdate.zoomOut())),
                const SizedBox(height: 8),
                _MiniButton(
                    icon: Icons.pin_drop_outlined,
                    tooltip: 'Put the pin at the map centre',
                    onTap: () => setState(() => _pin = _cameraCentre)),
                const SizedBox(height: 8),
                _MiniButton(
                    icon: Icons.edit_location_alt_outlined,
                    tooltip: 'Enter latitude & longitude',
                    onTap: _enterCoordinates),
              ]),
            ),
          ]),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
          color: Colors.white,
          child: SafeArea(
            top: false,
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _mode == _EditMode.boundary
                        ? 'Tap each land corner in order (at least 3). Drag a corner to adjust it.'
                        : 'Tap the exact spot to drop the property pin. Drag the pin to adjust it.',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Row(children: [
                    Text('${_points.length} corners',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    if (_points.length >= 3) ...[
                      const Text('  •  '),
                      Text('${formatArea(_areaSqFt)} Sq.Ft',
                          style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.royalBlueDark)),
                    ],
                    const Spacer(),
                    TextButton(
                        onPressed: _points.isEmpty
                            ? null
                            : () => setState(() => _points.removeLast()),
                        child: const Text('Undo')),
                    TextButton(
                        onPressed: (_points.isEmpty && _pin == null)
                            ? null
                            : () => setState(() {
                                  _points.clear();
                                  _pin = null;
                                }),
                        child: const Text('Clear all')),
                  ]),
                  Text(
                    pin == null
                        ? 'Pin: not set'
                        : 'Pin ${pinIsManual ? '' : '(auto - centre of land) '}: '
                            '${pin.latitude.toStringAsFixed(6)}, ${pin.longitude.toStringAsFixed(6)}',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
                  if (_points.length >= 2)
                    SizedBox(
                      height: 46,
                      child: ListView.builder(
                        itemCount: _points.length >= 3
                            ? _points.length
                            : _points.length - 1,
                        itemBuilder: (context, index) {
                          final next = _points[(index + 1) % _points.length];
                          return Text(
                              'Edge ${index + 1}: ${formatDecimal(_edgeFeet(_points[index], next), 1)} ft',
                              style: const TextStyle(fontSize: 11));
                        },
                      ),
                    ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: (_points.length < 3 && _pin == null)
                          ? null
                          : () => Navigator.of(context).pop(BoundaryResult(
                              points: _points, pin: _pin ?? _effectivePin)),
                      child: Text(_points.length >= 3
                          ? 'Use This Boundary & Pin'
                          : 'Use Pin Only (agricultural land)'),
                    ),
                  ),
                ]),
          ),
        ),
      ]),
    );
  }
}

class _PlaceHit {
  const _PlaceHit({required this.name, required this.point});

  final String name;
  final LatLng point;
}

class _MiniButton extends StatelessWidget {
  const _MiniButton({required this.icon, required this.onTap, this.tooltip});

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip ?? '',
        child: Material(
          color: Colors.white,
          elevation: 3,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(icon, color: AppColors.textPrimary)),
          ),
        ),
      );
}

class _PhotoSection extends StatelessWidget {
  const _PhotoSection({
    required this.photos,
    required this.busy,
    required this.onCamera,
    required this.onGallery,
    required this.onRemove,
  });

  final List<CapturedPhoto> photos;
  final bool busy;
  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final full = photos.length >= kMaxPropertyPhotos;
    final canAdd = !busy && !full;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 200,
            width: double.infinity,
            child: photos.isEmpty
                ? Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFCFE8C8), Color(0xFF8CC47E)],
                      ),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo_rounded,
                            size: 44, color: AppColors.royalBlueDark),
                        SizedBox(height: 8),
                        Text('Add photos of your property',
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary)),
                      ],
                    ),
                  )
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.memory(
                        photos.first.bytes,
                        fit: BoxFit.cover,
                        cacheWidth: 1200,
                        gaplessPlayback: true,
                      ),
                      const Positioned(
                        left: 10,
                        top: 10,
                        child: _Tag(text: 'Cover photo'),
                      ),
                      if (busy)
                        const Center(child: CircularProgressIndicator()),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: canAdd ? onCamera : null,
                icon: const Icon(Icons.photo_camera_rounded),
                label: const Text('Take Photo'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: canAdd ? onGallery : null,
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Gallery'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '${photos.length}/$kMaxPropertyPhotos photos'
          '${full ? ' (limit reached)' : ''}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (photos.isNotEmpty) ...[
          const SizedBox(height: 8),
          SizedBox(
            height: 76,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: photos.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) => Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.memory(
                      photos[i].bytes,
                      width: 76,
                      height: 76,
                      fit: BoxFit.cover,
                      cacheWidth: 200,
                      gaplessPlayback: true,
                    ),
                  ),
                  Positioned(
                    right: 2,
                    top: 2,
                    child: InkWell(
                      onTap: () => onRemove(i),
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close_rounded,
                            size: 14, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
            color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _UnitChip extends StatelessWidget {
  const _UnitChip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.skyBlue,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.royalBlueDark),
      ),
    );
  }
}
