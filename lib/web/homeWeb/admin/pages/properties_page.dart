// import 'dart:typed_data';
//
// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:indo_estate/features/maps/data/location_preview_map.dart';
//
// import '../data/admin_api_repository.dart';
// import '../data/admin_data_provider.dart';
// import '../models/admin_models.dart';
// import '../widgets/admin_widgets.dart';
//
// const _propertyCategories = [
//   'Agricultural Land',
//   'House & Villa',
//   'Apartment & Flats',
//   'Residential Plot',
//   'Commercial',
//   'Industrial',
// ];
//
// class PropertiesPage extends ConsumerStatefulWidget {
//   const PropertiesPage({super.key});
//
//   @override
//   ConsumerState<PropertiesPage> createState() => _PropertiesPageState();
// }
//
// class _PropertiesPageState extends ConsumerState<PropertiesPage> {
//   final _search = TextEditingController();
//
//   String _category = 'All categories';
//   String _status = 'All statuses';
//   bool _loading = true;
//   String? _loadError;
//
//   @override
//   void initState() {
//     super.initState();
//     Future.microtask(_loadProperties);
//   }
//
//   @override
//   void dispose() {
//     _search.dispose();
//     super.dispose();
//   }
//
//   Future<void> _loadProperties() async {
//     if (mounted) {
//       setState(() {
//         _loading = true;
//         _loadError = null;
//       });
//     }
//
//     try {
//       await refreshAdminProperties(ref);
//
//       if (!mounted) return;
//
//       setState(() => _loading = false);
//     } catch (error) {
//       if (!mounted) return;
//
//       setState(() {
//         _loading = false;
//         _loadError = error.toString();
//       });
//     }
//   }
//
//   Future<void> _openEditor([AdminProperty? property]) async {
//     await _editProperty(context, ref, property);
//
//     if (mounted) {
//       setState(() {});
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final all = ref.watch(adminPropertiesProvider);
//
//     final items = all.where((p) {
//       final query = _search.text.trim().toLowerCase();
//
//       final matchesSearch = query.isEmpty ||
//           [
//             p.title,
//             p.id,
//             p.location,
//             p.seller,
//             p.category,
//           ].any((value) => value.toLowerCase().contains(query));
//
//       return matchesSearch &&
//           (_category == 'All categories' || p.category == _category) &&
//           (_status == 'All statuses' || p.status == _status);
//     }).toList();
//
//     return AdminPageFrame(
//       children: [
//         AdminPageHeading(
//           title: 'Property management',
//           subtitle:
//               'Manage property listings, images, prices and property details.',
//           action: FilledButton.icon(
//             onPressed: () => _openEditor(),
//             icon: const Icon(Icons.add_home_work_outlined),
//             label: const Text('Add property'),
//           ),
//         ),
//         AdminResponsiveGrid(
//           maxColumns: 3,
//           children: [
//             AdminMetricCard(
//               title: 'All listings',
//               value: '${all.length}',
//               icon: Icons.apartment,
//             ),
//             AdminMetricCard(
//               title: 'Verified',
//               value: '${all.where((p) => p.status == 'Verified').length}',
//               icon: Icons.verified_outlined,
//               color: adminGreen,
//             ),
//             AdminMetricCard(
//               title: 'Awaiting review',
//               value: '${all.where((p) => p.status == 'Pending').length}',
//               icon: Icons.pending_actions,
//               color: const Color(0xFFE18A24),
//             ),
//           ],
//         ),
//         const SizedBox(height: 18),
//         AdminPanel(
//           title: 'Search and filters',
//           subtitle: 'Search using property name, ID, category or location.',
//           child: Wrap(
//             spacing: 12,
//             runSpacing: 10,
//             crossAxisAlignment: WrapCrossAlignment.center,
//             children: [
//               SizedBox(
//                 width: 280,
//                 child: TextField(
//                   controller: _search,
//                   onChanged: (_) => setState(() {}),
//                   decoration: const InputDecoration(
//                     prefixIcon: Icon(Icons.search),
//                     hintText: 'Search properties...',
//                     isDense: true,
//                   ),
//                 ),
//               ),
//               SizedBox(
//                 width: 190,
//                 child: DropdownButtonFormField<String>(
//                   initialValue: _category,
//                   isExpanded: true,
//                   decoration: const InputDecoration(
//                     labelText: 'Category',
//                     isDense: true,
//                   ),
//                   items: [
//                     'All categories',
//                     ..._propertyCategories,
//                   ].map((value) {
//                     return DropdownMenuItem(
//                       value: value,
//                       child: Text(
//                         value,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     );
//                   }).toList(),
//                   onChanged: (value) {
//                     setState(() {
//                       _category = value ?? 'All categories';
//                     });
//                   },
//                 ),
//               ),
//               SizedBox(
//                 width: 180,
//                 child: DropdownButtonFormField<String>(
//                   initialValue: _status,
//                   isExpanded: true,
//                   decoration: const InputDecoration(
//                     labelText: 'Status',
//                     isDense: true,
//                   ),
//                   items: const [
//                     'All statuses',
//                     'Pending',
//                     'Verified',
//                     'Rejected',
//                     'Needs Information',
//                   ].map((value) {
//                     return DropdownMenuItem(
//                       value: value,
//                       child: Text(value),
//                     );
//                   }).toList(),
//                   onChanged: (value) {
//                     setState(() {
//                       _status = value ?? 'All statuses';
//                     });
//                   },
//                 ),
//               ),
//               OutlinedButton.icon(
//                 onPressed: () {
//                   setState(() {
//                     _search.clear();
//                     _category = 'All categories';
//                     _status = 'All statuses';
//                   });
//                 },
//                 icon: const Icon(Icons.filter_alt_off),
//                 label: const Text('Clear filters'),
//               ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 16),
//         if (_loading)
//           const Center(
//             child: Padding(
//               padding: EdgeInsets.all(35),
//               child: CircularProgressIndicator(),
//             ),
//           )
//         else if (_loadError != null)
//           AdminEmptyState(
//             title: 'Unable to load properties',
//             message: _loadError!,
//           )
//         else if (items.isEmpty)
//           const AdminEmptyState(
//             title: 'No properties found',
//             message: 'Property records saved in the backend will appear here.',
//           )
//         else
//           AdminPanel(
//             title: 'Property listings',
//             subtitle: '${items.length} property records',
//             child: LayoutBuilder(
//               builder: (context, constraints) {
//                 if (constraints.maxWidth < 650) {
//                   return Column(
//                     children: items.map((property) {
//                       return _PropertyCard(
//                         property: property,
//                         onView: () => _viewProperty(context, property),
//                         onEdit: () => _openEditor(property),
//                         onDelete: () => _deleteProperty(context, ref, property),
//                       );
//                     }).toList(),
//                   );
//                 }
//
//                 return SingleChildScrollView(
//                   scrollDirection: Axis.horizontal,
//                   child: DataTable(
//                     dataRowMinHeight: 76,
//                     dataRowMaxHeight: 90,
//                     columnSpacing: 22,
//                     columns: const [
//                       DataColumn(label: Text('PROPERTY')),
//                       DataColumn(label: Text('CATEGORY')),
//                       DataColumn(label: Text('LOCATION')),
//                       DataColumn(label: Text('PRICE')),
//                       DataColumn(label: Text('AI MARKET PRICE')),
//                       DataColumn(label: Text('AREA')),
//                       DataColumn(label: Text('OWNER')),
//                       DataColumn(label: Text('STATUS')),
//                       DataColumn(label: Text('ACTIONS')),
//                     ],
//                     rows: items.map((property) {
//                       return DataRow(
//                         cells: [
//                           DataCell(
//                             SizedBox(
//                               width: 235,
//                               child: Row(
//                                 children: [
//                                   AdminPropertyImage(
//                                     property.imageUrl,
//                                     width: 65,
//                                     height: 55,
//                                   ),
//                                   const SizedBox(width: 10),
//                                   Expanded(
//                                     child: Column(
//                                       mainAxisAlignment:
//                                           MainAxisAlignment.center,
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         Text(
//                                           property.title,
//                                           maxLines: 1,
//                                           overflow: TextOverflow.ellipsis,
//                                           style: const TextStyle(
//                                             fontWeight: FontWeight.w800,
//                                           ),
//                                         ),
//                                         Text(
//                                           property.id,
//                                           style: const TextStyle(
//                                             fontSize: 10,
//                                             color: Colors.grey,
//                                           ),
//                                         ),
//                                         Text(
//                                           '${property.imageUrls.length} image(s)',
//                                           style: const TextStyle(
//                                             fontSize: 10,
//                                             color: Colors.grey,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                           DataCell(Text(property.category)),
//                           DataCell(Text(property.location)),
//                           DataCell(
//                             Text(formatAdminMoney(property.price)),
//                           ),
//                           DataCell(_MarketPriceCell(property: property)),
//                           DataCell(
//                             Text(
//                               '${property.areaSqFt.toStringAsFixed(0)} Sq.Ft',
//                             ),
//                           ),
//                           DataCell(
//                             Text(
//                               property.seller.isEmpty
//                                   ? 'Not provided'
//                                   : property.seller,
//                             ),
//                           ),
//                           DataCell(AdminStatus(property.status)),
//                           DataCell(
//                             Row(
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 IconButton(
//                                   tooltip: 'View',
//                                   onPressed: () =>
//                                       _viewProperty(context, property),
//                                   icon: const Icon(
//                                     Icons.visibility_outlined,
//                                   ),
//                                 ),
//                                 IconButton(
//                                   tooltip: 'Edit',
//                                   onPressed: () => _openEditor(property),
//                                   icon: const Icon(Icons.edit_outlined),
//                                 ),
//                                 IconButton(
//                                   tooltip: 'Delete',
//                                   onPressed: () => _deleteProperty(
//                                     context,
//                                     ref,
//                                     property,
//                                   ),
//                                   icon: const Icon(
//                                     Icons.delete_outline,
//                                     color: Colors.redAccent,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       );
//                     }).toList(),
//                   ),
//                 );
//               },
//             ),
//           ),
//       ],
//     );
//   }
// }
//
// class _PropertyCard extends StatelessWidget {
//   const _PropertyCard({
//     required this.property,
//     required this.onView,
//     required this.onEdit,
//     required this.onDelete,
//   });
//
//   final AdminProperty property;
//   final VoidCallback onView;
//   final VoidCallback onEdit;
//   final VoidCallback onDelete;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       padding: const EdgeInsets.all(13),
//       decoration: BoxDecoration(
//         border: Border.all(color: adminBorder),
//         borderRadius: BorderRadius.circular(14),
//       ),
//       child: Column(
//         children: [
//           Row(
//             children: [
//               AdminPropertyImage(
//                 property.imageUrl,
//                 width: 85,
//                 height: 72,
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       property.title,
//                       style: const TextStyle(
//                         fontWeight: FontWeight.w900,
//                       ),
//                     ),
//                     Text(
//                       property.location,
//                       style: const TextStyle(
//                         fontSize: 11,
//                         color: Colors.grey,
//                       ),
//                     ),
//                     Text(
//                       formatAdminMoney(property.price),
//                       style: const TextStyle(
//                         color: adminBlue,
//                         fontWeight: FontWeight.w900,
//                       ),
//                     ),
//                     if (property.marketPrice != null &&
//                         property.marketPrice! > 0)
//                       Text(
//                         'AI market ${formatAdminMoney(property.marketPrice!)}',
//                         style: const TextStyle(
//                           fontSize: 11,
//                           color: Colors.grey,
//                         ),
//                       ),
//                   ],
//                 ),
//               ),
//               AdminStatus(property.status),
//             ],
//           ),
//           const Divider(height: 22),
//           Row(
//             children: [
//               Text('${property.imageUrls.length} images'),
//               const Spacer(),
//               TextButton(
//                 onPressed: onView,
//                 child: const Text('View'),
//               ),
//               TextButton(
//                 onPressed: onEdit,
//                 child: const Text('Edit'),
//               ),
//               IconButton(
//                 onPressed: onDelete,
//                 icon: const Icon(
//                   Icons.delete_outline,
//                   color: Colors.redAccent,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class _PickedPropertyImage {
//   const _PickedPropertyImage({
//     required this.name,
//     required this.bytes,
//   });
//
//   final String name;
//   final Uint8List bytes;
// }
//
// class _PropertyDraft {
//   const _PropertyDraft({
//     required this.title,
//     required this.category,
//     required this.location,
//     required this.price,
//     required this.area,
//     required this.description,
//     required this.imageUrls,
//     required this.newImages,
//   });
//
//   final String title;
//   final String category;
//   final String location;
//   final int price;
//   final double area;
//   final String description;
//   final List<String> imageUrls;
//   final List<_PickedPropertyImage> newImages;
// }
//
// Future<void> _editProperty(
//   BuildContext context,
//   WidgetRef ref, [
//   AdminProperty? current,
// ]) async {
//   final formKey = GlobalKey<FormState>();
//
//   final title = TextEditingController(text: current?.title ?? '');
//   final location = TextEditingController(text: current?.location ?? '');
//   final price = TextEditingController(
//     text: current == null ? '' : current.price.toString(),
//   );
//   final area = TextEditingController(
//     text: current == null ? '' : current.areaSqFt.toStringAsFixed(0),
//   );
//   final description = TextEditingController(
//     text: current?.description ?? '',
//   );
//
//   String selectedCategory = current?.category ?? 'Agricultural Land';
//
//   final selectedImages = <String>[
//     ...(current?.imageUrls ?? <String>[]),
//   ];
//   final newImages = <_PickedPropertyImage>[];
//
//   final draft = await showDialog<_PropertyDraft>(
//     context: context,
//     barrierDismissible: false,
//     builder: (dialogContext) {
//       return StatefulBuilder(
//         builder: (dialogContext, setDialogState) {
//           Future<void> pickImages() async {
//             try {
//               final files = await FilePicker.pickFiles(
//                 type: FileType.image,
//               );
//               if (files.isEmpty) return;
//
//               final pickedImages = <_PickedPropertyImage>[];
//               for (final file in files) {
//                 final bytes = await file.readAsBytes();
//                 if (bytes.isEmpty) continue;
//                 pickedImages.add(
//                   _PickedPropertyImage(name: file.name, bytes: bytes),
//                 );
//               }
//
//               if (!dialogContext.mounted || pickedImages.isEmpty) return;
//               setDialogState(() => newImages.addAll(pickedImages));
//             } catch (error) {
//               if (!dialogContext.mounted) return;
//               ScaffoldMessenger.of(dialogContext).showSnackBar(
//                 SnackBar(content: Text('Unable to select images: $error')),
//               );
//             }
//           }
//
//           return AlertDialog(
//             title: Text(
//               current == null ? 'Add property' : 'Edit property',
//             ),
//             content: SizedBox(
//               width: 520,
//               child: Form(
//                 key: formKey,
//                 child: SingleChildScrollView(
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       _field(title, 'Property title'),
//                       const SizedBox(height: 12),
//                       DropdownButtonFormField<String>(
//                         initialValue: selectedCategory,
//                         isExpanded: true,
//                         decoration: const InputDecoration(
//                           labelText: 'Property category',
//                         ),
//                         items: _propertyCategories.map((category) {
//                           return DropdownMenuItem(
//                             value: category,
//                             child: Text(category),
//                           );
//                         }).toList(),
//                         onChanged: (value) {
//                           setDialogState(() {
//                             selectedCategory =
//                                 value ?? _propertyCategories.first;
//                           });
//                         },
//                       ),
//                       const SizedBox(height: 12),
//                       _field(location, 'Location / Locality'),
//                       const SizedBox(height: 12),
//                       _field(
//                         price,
//                         'Asking price (₹)',
//                         numeric: true,
//                       ),
//                       const SizedBox(height: 12),
//                       _field(
//                         area,
//                         'Area (Sq.Ft)',
//                         numeric: true,
//                       ),
//                       const SizedBox(height: 12),
//                       TextFormField(
//                         controller: description,
//                         maxLines: 4,
//                         decoration: const InputDecoration(
//                           labelText: 'Property description',
//                           alignLabelWithHint: true,
//                         ),
//                       ),
//                       const SizedBox(height: 18),
//                       Align(
//                         alignment: Alignment.centerLeft,
//                         child: Text(
//                           'Property images',
//                           style: Theme.of(context).textTheme.titleSmall,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       OutlinedButton.icon(
//                         onPressed: pickImages,
//                         icon: const Icon(Icons.add_photo_alternate_outlined),
//                         label: const Text('Select multiple images'),
//                       ),
//                       const SizedBox(height: 10),
//                       if (selectedImages.isEmpty && newImages.isEmpty)
//                         const Text(
//                           'No images selected.',
//                           style: TextStyle(
//                             color: Colors.grey,
//                             fontSize: 12,
//                           ),
//                         ),
//                       if (selectedImages.isNotEmpty || newImages.isNotEmpty)
//                         Wrap(
//                           spacing: 8,
//                           runSpacing: 8,
//                           children: [
//                             for (int i = 0; i < selectedImages.length; i++)
//                               _ImagePreview(
//                                 url: selectedImages[i],
//                                 onRemove: () {
//                                   setDialogState(() {
//                                     selectedImages.removeAt(i);
//                                   });
//                                 },
//                               ),
//                             for (int i = 0; i < newImages.length; i++)
//                               _NewImagePreview(
//                                 image: newImages[i],
//                                 onRemove: () {
//                                   setDialogState(() {
//                                     newImages.removeAt(i);
//                                   });
//                                 },
//                               ),
//                           ],
//                         ),
//                       if (newImages.isNotEmpty)
//                         Padding(
//                           padding: const EdgeInsets.only(top: 8),
//                           child: Text(
//                             '${newImages.length} new image(s) selected. '
//                             'They will upload when you save.',
//                             style: const TextStyle(
//                               fontSize: 11,
//                               color: adminBlue,
//                             ),
//                           ),
//                         ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(dialogContext),
//                 child: const Text('Cancel'),
//               ),
//               FilledButton.icon(
//                 onPressed: () {
//                   if (!formKey.currentState!.validate()) {
//                     return;
//                   }
//
//                   final parsedPrice = int.tryParse(price.text);
//                   final parsedArea = double.tryParse(area.text);
//
//                   if (parsedPrice == null ||
//                       parsedPrice <= 0 ||
//                       parsedArea == null ||
//                       parsedArea <= 0) {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(
//                         content: Text(
//                           'Enter a valid price and area.',
//                         ),
//                       ),
//                     );
//                     return;
//                   }
//
//                   Navigator.pop(
//                     dialogContext,
//                     _PropertyDraft(
//                       title: title.text.trim(),
//                       category: selectedCategory,
//                       location: location.text.trim(),
//                       price: parsedPrice,
//                       area: parsedArea,
//                       description: description.text.trim(),
//                       imageUrls: List<String>.from(selectedImages),
//                       newImages: List<_PickedPropertyImage>.from(newImages),
//                     ),
//                   );
//                 },
//                 icon: const Icon(Icons.save_outlined),
//                 label: const Text('Save property'),
//               ),
//             ],
//           );
//         },
//       );
//     },
//   );
//
//   title.dispose();
//   location.dispose();
//   price.dispose();
//   area.dispose();
//   description.dispose();
//
//   if (draft == null) return;
//
//   try {
//     final uploadedUrls = <String>[];
//
//     for (final file in draft.newImages) {
//       if (file.bytes.isEmpty) {
//         throw Exception(
//           'Could not read ${file.name}. Please select the image again.',
//         );
//       }
//
//       final response =
//           await ref.read(adminApiRepositoryProvider).uploadPropertyImage(
//                 bytes: file.bytes,
//                 fileName: file.name,
//               );
//
//       final url = response['url']?.toString() ?? '';
//
//       if (url.isEmpty) {
//         throw Exception('The server did not return an image URL.');
//       }
//
//       uploadedUrls.add(url);
//     }
//
//     final allImageUrls = [
//       ...draft.imageUrls,
//       ...uploadedUrls,
//     ];
//
//     final property = AdminProperty(
//       id: current?.id ?? '',
//       title: draft.title,
//       category: draft.category,
//       location: draft.location,
//       seller: current?.seller ?? '',
//       price: draft.price,
//       areaSqFt: draft.area,
//       imageUrl: allImageUrls.isEmpty ? '' : allImageUrls.first,
//       imageUrls: allImageUrls,
//       status: current?.status ?? 'Pending',
//       description: draft.description,
//       latitude: current?.latitude,
//       longitude: current?.longitude,
//     );
//
//     if (current == null) {
//       await addAdminProperty(ref, property);
//     } else {
//       await updateAdminProperty(ref, property);
//     }
//
//     if (context.mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             current == null
//                 ? 'Property created successfully.'
//                 : 'Property updated successfully.',
//           ),
//         ),
//       );
//     }
//   } catch (error) {
//     if (context.mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Could not save property: $error'),
//         ),
//       );
//     }
//   }
// }
//
// Widget _field(
//   TextEditingController controller,
//   String label, {
//   bool numeric = false,
// }) {
//   return TextFormField(
//     controller: controller,
//     keyboardType: numeric ? TextInputType.number : TextInputType.text,
//     decoration: InputDecoration(labelText: label),
//     validator: (value) {
//       if (value == null || value.trim().isEmpty) {
//         return 'This field is required';
//       }
//       return null;
//     },
//   );
// }
//
// class _ImagePreview extends StatelessWidget {
//   const _ImagePreview({
//     required this.url,
//     required this.onRemove,
//   });
//
//   final String url;
//   final VoidCallback onRemove;
//
//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: [
//         AdminPropertyImage(
//           url,
//           width: 90,
//           height: 75,
//         ),
//         Positioned(
//           right: 0,
//           top: 0,
//           child: IconButton.filled(
//             visualDensity: VisualDensity.compact,
//             style: IconButton.styleFrom(
//               backgroundColor: Colors.black54,
//               foregroundColor: Colors.white,
//             ),
//             onPressed: onRemove,
//             icon: const Icon(Icons.close, size: 15),
//           ),
//         ),
//       ],
//     );
//   }
// }
//
// class _NewImagePreview extends StatelessWidget {
//   const _NewImagePreview({
//     required this.image,
//     required this.onRemove,
//   });
//
//   final _PickedPropertyImage image;
//   final VoidCallback onRemove;
//
//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: [
//         Container(
//           width: 90,
//           height: 75,
//           clipBehavior: Clip.antiAlias,
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(10),
//             color: Colors.grey.shade200,
//           ),
//           child: Image.memory(
//             image.bytes,
//             fit: BoxFit.cover,
//             errorBuilder: (context, error, stackTrace) =>
//                 const Icon(Icons.image_not_supported_outlined),
//           ),
//         ),
//         Positioned(
//           right: 0,
//           top: 0,
//           child: IconButton.filled(
//             visualDensity: VisualDensity.compact,
//             style: IconButton.styleFrom(
//               backgroundColor: Colors.black54,
//               foregroundColor: Colors.white,
//             ),
//             onPressed: onRemove,
//             icon: const Icon(Icons.close, size: 15),
//           ),
//         ),
//       ],
//     );
//   }
// }
//
// Future<void> _deleteProperty(
//   BuildContext context,
//   WidgetRef ref,
//   AdminProperty property,
// ) async {
//   final confirmed = await showDialog<bool>(
//     context: context,
//     builder: (dialogContext) {
//       return AlertDialog(
//         title: const Text('Delete property?'),
//         content: Text(
//           'Are you sure you want to delete "${property.title}"? '
//           'This action cannot be undone.',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(dialogContext, false),
//             child: const Text('Cancel'),
//           ),
//           FilledButton(
//             style: FilledButton.styleFrom(
//               backgroundColor: Colors.redAccent,
//             ),
//             onPressed: () => Navigator.pop(dialogContext, true),
//             child: const Text('Yes, delete'),
//           ),
//         ],
//       );
//     },
//   );
//
//   if (confirmed != true) return;
//
//   try {
//     await deleteAdminProperty(ref, property.id);
//
//     if (context.mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Property deleted successfully.'),
//         ),
//       );
//     }
//   } catch (error) {
//     if (context.mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Delete failed: $error')),
//       );
//     }
//   }
// }
//
// Future<void> _viewProperty(
//   BuildContext context,
//   AdminProperty property,
// ) async {
//   final images = property.imageUrls.isNotEmpty
//       ? property.imageUrls
//       : property.imageUrl.trim().isNotEmpty
//           ? [property.imageUrl]
//           : <String>[];
//
//   var currentPage = 0;
//   final pageController = PageController();
//
//   try {
//     await showDialog<void>(
//       context: context,
//       builder: (dialogContext) {
//         return StatefulBuilder(
//           builder: (dialogContext, setDialogState) {
//             Widget detail(String label, String value) {
//               if (value.trim().isEmpty) {
//                 return const SizedBox.shrink();
//               }
//
//               return Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 6),
//                 child: Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     SizedBox(
//                       width: 125,
//                       child: Text(
//                         label,
//                         style: const TextStyle(
//                           color: Colors.black54,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                     Expanded(
//                       child: Text(
//                         value,
//                         style: const TextStyle(
//                           fontWeight: FontWeight.w700,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               );
//             }
//
//             return AlertDialog(
//               title: Row(
//                 children: [
//                   const Expanded(
//                     child: Text(
//                       'Property Details',
//                       style: TextStyle(fontWeight: FontWeight.w900),
//                     ),
//                   ),
//                   IconButton(
//                     tooltip: 'Close',
//                     onPressed: () => Navigator.pop(dialogContext),
//                     icon: const Icon(Icons.close),
//                   ),
//                 ],
//               ),
//               content: SizedBox(
//                 width: 680,
//                 child: SingleChildScrollView(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       SizedBox(
//                         height: 310,
//                         width: double.infinity,
//                         child: ClipRRect(
//                           borderRadius: BorderRadius.circular(14),
//                           child: images.isEmpty
//                               ? Container(
//                                   color: Colors.grey.shade200,
//                                   child: const Center(
//                                     child: Icon(
//                                       Icons.image_not_supported_outlined,
//                                       size: 55,
//                                       color: Colors.grey,
//                                     ),
//                                   ),
//                                 )
//                               : Stack(
//                                   fit: StackFit.expand,
//                                   children: [
//                                     PageView.builder(
//                                       controller: pageController,
//                                       itemCount: images.length,
//                                       onPageChanged: (index) {
//                                         setDialogState(() {
//                                           currentPage = index;
//                                         });
//                                       },
//                                       itemBuilder: (context, index) {
//                                         return Container(
//                                           color: Colors.grey.shade100,
//                                           child: Image.network(
//                                             images[index],
//                                             webHtmlElementStrategy:
//                                                 WebHtmlElementStrategy.fallback,
//                                             fit: BoxFit.contain,
//                                             width: double.infinity,
//                                             errorBuilder: (
//                                               context,
//                                               error,
//                                               stackTrace,
//                                             ) {
//                                               return const Center(
//                                                 child: Column(
//                                                   mainAxisSize:
//                                                       MainAxisSize.min,
//                                                   children: [
//                                                     Icon(
//                                                       Icons
//                                                           .broken_image_outlined,
//                                                       size: 45,
//                                                       color: Colors.grey,
//                                                     ),
//                                                     SizedBox(height: 8),
//                                                     Text(
//                                                       'Unable to load image',
//                                                     ),
//                                                   ],
//                                                 ),
//                                               );
//                                             },
//                                             loadingBuilder: (
//                                               context,
//                                               child,
//                                               progress,
//                                             ) {
//                                               if (progress == null) {
//                                                 return child;
//                                               }
//
//                                               return const Center(
//                                                 child:
//                                                     CircularProgressIndicator(),
//                                               );
//                                             },
//                                           ),
//                                         );
//                                       },
//                                     ),
//                                     if (images.length > 1 && currentPage > 0)
//                                       Positioned(
//                                         left: 10,
//                                         top: 0,
//                                         bottom: 0,
//                                         child: Center(
//                                           child: IconButton.filled(
//                                             tooltip: 'Previous image',
//                                             style: IconButton.styleFrom(
//                                               backgroundColor:
//                                                   Colors.black.withValues(
//                                                 alpha: 0.70,
//                                               ),
//                                               foregroundColor: Colors.white,
//                                             ),
//                                             onPressed: () {
//                                               pageController.previousPage(
//                                                 duration: const Duration(
//                                                   milliseconds: 300,
//                                                 ),
//                                                 curve: Curves.easeInOut,
//                                               );
//                                             },
//                                             icon: const Icon(
//                                               Icons.arrow_back_ios_new,
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                     if (images.length > 1 &&
//                                         currentPage < images.length - 1)
//                                       Positioned(
//                                         right: 10,
//                                         top: 0,
//                                         bottom: 0,
//                                         child: Center(
//                                           child: IconButton.filled(
//                                             tooltip: 'Next image',
//                                             style: IconButton.styleFrom(
//                                               backgroundColor:
//                                                   Colors.black.withValues(
//                                                 alpha: 0.70,
//                                               ),
//                                               foregroundColor: Colors.white,
//                                             ),
//                                             onPressed: () {
//                                               pageController.nextPage(
//                                                 duration: const Duration(
//                                                   milliseconds: 300,
//                                                 ),
//                                                 curve: Curves.easeInOut,
//                                               );
//                                             },
//                                             icon: const Icon(
//                                               Icons.arrow_forward_ios,
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                     if (images.length > 1)
//                                       Positioned(
//                                         right: 12,
//                                         bottom: 12,
//                                         child: Container(
//                                           padding: const EdgeInsets.symmetric(
//                                             horizontal: 12,
//                                             vertical: 7,
//                                           ),
//                                           decoration: BoxDecoration(
//                                             color: Colors.black87,
//                                             borderRadius:
//                                                 BorderRadius.circular(20),
//                                           ),
//                                           child: Text(
//                                             '${currentPage + 1}/${images.length}',
//                                             style: const TextStyle(
//                                               color: Colors.white,
//                                               fontWeight: FontWeight.bold,
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                   ],
//                                 ),
//                         ),
//                       ),
//                       const SizedBox(height: 18),
//                       Text(
//                         property.title,
//                         style: const TextStyle(
//                           fontSize: 21,
//                           fontWeight: FontWeight.w900,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       Text(
//                         formatAdminMoney(property.price),
//                         style: const TextStyle(
//                           fontSize: 22,
//                           fontWeight: FontWeight.w900,
//                           color: adminBlue,
//                         ),
//                       ),
//                       const SizedBox(height: 12),
//                       Row(
//                         children: [
//                           AdminStatus(property.status),
//                           const SizedBox(width: 10),
//                           Text(
//                             '${images.length} photo(s)',
//                             style: const TextStyle(
//                               color: Colors.black54,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ],
//                       ),
//                       const Divider(height: 28),
//                       detail('Property ID', property.id),
//                       detail('Category', property.category),
//                       detail('Location', property.location),
//                       detail('Seller', property.seller),
//                       detail(
//                         'Area',
//                         '${property.areaSqFt.toStringAsFixed(0)} Sq.Ft',
//                       ),
//                       detail(
//                         'Price',
//                         formatAdminMoney(property.price),
//                       ),
//                       if (property.marketPrice != null &&
//                           property.marketPrice! > 0) ...[
//                         detail(
//                           'AI market price',
//                           '${formatAdminMoney(property.marketPrice!)}'
//                               '${(property.marketRatePerSqFt ?? 0) > 0 ? ' (${formatAdminMoney(property.marketRatePerSqFt!)}/Sq.Ft)' : ''}',
//                         ),
//                         if (adminPriceGapLabel(property).isNotEmpty)
//                           detail(
//                               'Price vs market', adminPriceGapLabel(property)),
//                       ],
//                       if (property.latitude != null &&
//                           property.longitude != null) ...[
//                         detail(
//                           'GPS Location',
//                           '${property.latitude}, ${property.longitude}',
//                         ),
//                         const SizedBox(height: 8),
//                         LocationPreviewMap(
//                           latitude: property.latitude!,
//                           longitude: property.longitude!,
//                           title: property.title,
//                           height: 240,
//                         ),
//                         const SizedBox(height: 8),
//                       ],
//                       if (property.createdAt != null)
//                         detail(
//                           'Created',
//                           property.createdAt!.toLocal().toString(),
//                         ),
//                       if (property.description.trim().isNotEmpty) ...[
//                         const Divider(height: 28),
//                         const Text(
//                           'Property Description',
//                           style: TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.w900,
//                           ),
//                         ),
//                         const SizedBox(height: 8),
//                         Text(
//                           property.description,
//                           style: const TextStyle(height: 1.5),
//                         ),
//                       ],
//                     ],
//                   ),
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(dialogContext),
//                   child: const Text('Close'),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   } finally {
//     pageController.dispose();
//   }
// }
//
// String adminPriceGapLabel(AdminProperty p) {
//   final gap = p.priceGapPercent;
//   if (gap == null) return '';
//   if (gap.abs() < 5) return 'Fair price';
//   return '${gap.abs().round()}% ${gap < 0 ? 'below' : 'above'} market';
// }
//
// class _MarketPriceCell extends StatelessWidget {
//   const _MarketPriceCell({required this.property});
//
//   final AdminProperty property;
//
//   @override
//   Widget build(BuildContext context) {
//     final market = property.marketPrice;
//     if (market == null || market <= 0) return const Text('-');
//     final gap = property.priceGapPercent;
//     final label = adminPriceGapLabel(property);
//     final color = gap == null || gap.abs() < 5
//         ? Colors.blueGrey
//         : gap > 0
//             ? Colors.deepOrange
//             : Colors.green;
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           formatAdminMoney(market),
//           style: const TextStyle(fontWeight: FontWeight.w800),
//         ),
//         if (label.isNotEmpty)
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: 11,
//               fontWeight: FontWeight.w700,
//               color: color,
//             ),
//           ),
//       ],
//     );
//   }
// }

import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indo_estate/features/maps/data/location_preview_map.dart';

import '../data/admin_api_repository.dart';
import '../data/admin_data_provider.dart';
import '../models/admin_models.dart';
import '../widgets/admin_widgets.dart';

const _propertyCategories = [
  'Agricultural Land',
  'House & Villa',
  'Apartment & Flats',
  'Residential Plot',
  'Commercial',
  'Industrial',
];

class PropertiesPage extends ConsumerStatefulWidget {
  const PropertiesPage({super.key, this.initialSearch = ''});

  final String initialSearch;

  @override
  ConsumerState<PropertiesPage> createState() => _PropertiesPageState();
}

class _PropertiesPageState extends ConsumerState<PropertiesPage> {
  final _search = TextEditingController();

  String _category = 'All categories';
  String _status = 'All statuses';
  String _type = 'All types';
  bool _loading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _search.text = widget.initialSearch;
    Future.microtask(_loadProperties);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadProperties() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _loadError = null;
      });
    }

    try {
      await refreshAdminProperties(ref);

      if (!mounted) return;

      setState(() => _loading = false);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _loadError = error.toString();
      });
    }
  }

  Future<void> _openEditor([AdminProperty? property]) async {
    await _editProperty(context, ref, property);

    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(adminPropertiesProvider);

    final items = all.where((p) {
      final query = _search.text.trim().toLowerCase();

      final matchesSearch = query.isEmpty ||
          [
            p.title,
            p.id,
            p.location,
            p.seller,
            p.category,
          ].any((value) => value.toLowerCase().contains(query));

      return matchesSearch &&
          (_category == 'All categories' || p.category == _category) &&
          (_status == 'All statuses' || p.status == _status) &&
          (_type == 'All types' ||
              (_type == 'For Rent' ? p.isRent : !p.isRent));
    }).toList();

    return AdminPageFrame(
      children: [
        AdminPageHeading(
          title: 'Property management',
          subtitle:
              'Manage property listings, images, prices and property details.',
          action: FilledButton.icon(
            onPressed: () => _openEditor(),
            icon: const Icon(Icons.add_home_work_outlined),
            label: const Text('Add property'),
          ),
        ),
        AdminResponsiveGrid(
          maxColumns: 3,
          children: [
            AdminMetricCard(
              title: 'All listings',
              value: '${all.length}',
              icon: Icons.apartment,
            ),
            AdminMetricCard(
              title: 'Live (visible to buyers)',
              value:
                  '${all.where((p) => p.status == 'Published' || p.status == 'Verified').length}',
              icon: Icons.verified_outlined,
              color: adminGreen,
            ),
            AdminMetricCard(
              title: 'For rent',
              value: '${all.where((p) => p.isRent).length}',
              icon: Icons.key_rounded,
              color: const Color(0xFFE18A24),
            ),
          ],
        ),
        const SizedBox(height: 18),
        AdminPanel(
          title: 'Search and filters',
          subtitle: 'Search using property name, ID, category or location.',
          child: Wrap(
            spacing: 12,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 280,
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search properties...',
                    isDense: true,
                  ),
                ),
              ),
              SizedBox(
                width: 190,
                child: DropdownButtonFormField<String>(
                  initialValue: _category,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    isDense: true,
                  ),
                  items: [
                    'All categories',
                    ..._propertyCategories,
                  ].map((value) {
                    return DropdownMenuItem(
                      value: value,
                      child: Text(
                        value,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _category = value ?? 'All categories';
                    });
                  },
                ),
              ),
              SizedBox(
                width: 180,
                child: DropdownButtonFormField<String>(
                  initialValue: _status,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    isDense: true,
                  ),
                  items: const [
                    'All statuses',
                    'Published',
                    'Verified',
                    'Pending',
                    'Rejected',
                    'Needs Information',
                  ].map((value) {
                    return DropdownMenuItem(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _status = value ?? 'All statuses';
                    });
                  },
                ),
              ),
              SizedBox(
                width: 150,
                child: DropdownButtonFormField<String>(
                  initialValue: _type,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Listing type',
                    isDense: true,
                  ),
                  items: const ['All types', 'For Sale', 'For Rent']
                      .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                      .toList(),
                  onChanged: (value) =>
                      setState(() => _type = value ?? 'All types'),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    _search.clear();
                    _category = 'All categories';
                    _status = 'All statuses';
                    _type = 'All types';
                  });
                },
                icon: const Icon(Icons.filter_alt_off),
                label: const Text('Clear filters'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (_loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(35),
              child: CircularProgressIndicator(),
            ),
          )
        else if (_loadError != null)
          AdminEmptyState(
            title: 'Unable to load properties',
            message: _loadError!,
          )
        else if (items.isEmpty)
          const AdminEmptyState(
            title: 'No properties found',
            message: 'Property records saved in the backend will appear here.',
          )
        else
          AdminPanel(
            title: 'Property listings',
            subtitle: '${items.length} property records',
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 650) {
                  return Column(
                    children: items.map((property) {
                      return _PropertyCard(
                        property: property,
                        onView: () => _viewProperty(context, property),
                        onEdit: () => _openEditor(property),
                        onDelete: () => _deleteProperty(context, ref, property),
                      );
                    }).toList(),
                  );
                }

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    dataRowMinHeight: 76,
                    dataRowMaxHeight: 90,
                    columnSpacing: 22,
                    columns: const [
                      DataColumn(label: Text('PROPERTY')),
                      DataColumn(label: Text('CATEGORY')),
                      DataColumn(label: Text('LOCATION')),
                      DataColumn(label: Text('PRICE')),
                      DataColumn(label: Text('AI MARKET PRICE')),
                      DataColumn(label: Text('AREA')),
                      DataColumn(label: Text('OWNER')),
                      DataColumn(label: Text('STATUS')),
                      DataColumn(label: Text('ACTIONS')),
                    ],
                    rows: items.map((property) {
                      return DataRow(
                        cells: [
                          DataCell(
                            SizedBox(
                              width: 235,
                              child: Row(
                                children: [
                                  AdminPropertyImage(
                                    property.imageUrl,
                                    width: 65,
                                    height: 55,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          property.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        Text(
                                          property.id,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: Colors.grey,
                                          ),
                                        ),
                                        Text(
                                          '${property.imageUrls.length} image(s)',
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          DataCell(Text(property.category)),
                          DataCell(Text(property.location)),
                          DataCell(
                            Text(adminPriceText(property)),
                          ),
                          DataCell(_MarketPriceCell(property: property)),
                          DataCell(
                            Text(
                              '${property.areaSqFt.toStringAsFixed(0)} Sq.Ft',
                            ),
                          ),
                          DataCell(
                            Text(
                              property.seller.isEmpty
                                  ? 'Not provided'
                                  : property.seller,
                            ),
                          ),
                          DataCell(AdminStatus(property.status)),
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'View',
                                  onPressed: () =>
                                      _viewProperty(context, property),
                                  icon: const Icon(
                                    Icons.visibility_outlined,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Edit',
                                  onPressed: () => _openEditor(property),
                                  icon: const Icon(Icons.edit_outlined),
                                ),
                                IconButton(
                                  tooltip: 'Delete',
                                  onPressed: () => _deleteProperty(
                                    context,
                                    ref,
                                    property,
                                  ),
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.redAccent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _PropertyCard extends StatelessWidget {
  const _PropertyCard({
    required this.property,
    required this.onView,
    required this.onEdit,
    required this.onDelete,
  });

  final AdminProperty property;
  final VoidCallback onView;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        border: Border.all(color: adminBorder),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            children: [
              AdminPropertyImage(
                property.imageUrl,
                width: 85,
                height: 72,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      property.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      property.location,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      adminPriceText(property),
                      style: const TextStyle(
                        color: adminBlue,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (property.marketPrice != null &&
                        property.marketPrice! > 0)
                      Text(
                        'AI market ${formatAdminMoney(property.marketPrice!)}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                  ],
                ),
              ),
              AdminStatus(property.status),
            ],
          ),
          const Divider(height: 22),
          Row(
            children: [
              Text('${property.imageUrls.length} images'),
              const Spacer(),
              TextButton(
                onPressed: onView,
                child: const Text('View'),
              ),
              TextButton(
                onPressed: onEdit,
                child: const Text('Edit'),
              ),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.redAccent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PickedPropertyImage {
  const _PickedPropertyImage({
    required this.name,
    required this.bytes,
  });

  final String name;
  final Uint8List bytes;
}

class _PropertyDraft {
  const _PropertyDraft({
    required this.title,
    required this.category,
    required this.listingType,
    required this.location,
    required this.price,
    required this.area,
    required this.description,
    required this.imageUrls,
    required this.newImages,
  });

  final String title;
  final String category;
  final String listingType;
  final String location;
  final int price;
  final double area;
  final String description;
  final List<String> imageUrls;
  final List<_PickedPropertyImage> newImages;
}

Future<void> _editProperty(
  BuildContext context,
  WidgetRef ref, [
  AdminProperty? current,
]) async {
  final formKey = GlobalKey<FormState>();

  final title = TextEditingController(text: current?.title ?? '');
  final location = TextEditingController(text: current?.location ?? '');
  final price = TextEditingController(
    text: current == null ? '' : current.price.toString(),
  );
  final area = TextEditingController(
    text: current == null ? '' : current.areaSqFt.toStringAsFixed(0),
  );
  final description = TextEditingController(
    text: current?.description ?? '',
  );

  String selectedCategory = current?.category ?? 'Agricultural Land';
  String selectedListingType = current?.listingType ?? 'SALE';

  final selectedImages = <String>[
    ...(current?.imageUrls ?? <String>[]),
  ];
  final newImages = <_PickedPropertyImage>[];

  final draft = await showDialog<_PropertyDraft>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          Future<void> pickImages() async {
            try {
              final files = await FilePicker.pickFiles(
                type: FileType.image,
              );
              if (files.isEmpty) return;

              final pickedImages = <_PickedPropertyImage>[];
              for (final file in files) {
                final bytes = await file.readAsBytes();
                if (bytes.isEmpty) continue;
                pickedImages.add(
                  _PickedPropertyImage(name: file.name, bytes: bytes),
                );
              }

              if (!dialogContext.mounted || pickedImages.isEmpty) return;
              setDialogState(() => newImages.addAll(pickedImages));
            } catch (error) {
              if (!dialogContext.mounted) return;
              ScaffoldMessenger.of(dialogContext).showSnackBar(
                SnackBar(content: Text('Unable to select images: $error')),
              );
            }
          }

          return AlertDialog(
            title: Text(
              current == null ? 'Add property' : 'Edit property',
            ),
            content: SizedBox(
              width: 520,
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _field(title, 'Property title'),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedListingType,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Listing type',
                        ),
                        items: const [
                          DropdownMenuItem(
                              value: 'SALE', child: Text('For Sale')),
                          DropdownMenuItem(
                              value: 'RENT', child: Text('For Rent')),
                        ],
                        onChanged: (value) {
                          setDialogState(() {
                            selectedListingType = value ?? 'SALE';
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedCategory,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Property category',
                        ),
                        items: _propertyCategories.map((category) {
                          return DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setDialogState(() {
                            selectedCategory =
                                value ?? _propertyCategories.first;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      _field(location, 'Location / Locality'),
                      const SizedBox(height: 12),
                      _field(
                        price,
                        selectedListingType == 'RENT'
                            ? 'Monthly rent (₹)'
                            : 'Asking price (₹)',
                        numeric: true,
                      ),
                      const SizedBox(height: 12),
                      _field(
                        area,
                        'Area (Sq.Ft)',
                        numeric: true,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: description,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Property description',
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Property images',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: pickImages,
                        icon: const Icon(Icons.add_photo_alternate_outlined),
                        label: const Text('Select multiple images'),
                      ),
                      const SizedBox(height: 10),
                      if (selectedImages.isEmpty && newImages.isEmpty)
                        const Text(
                          'No images selected.',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      if (selectedImages.isNotEmpty || newImages.isNotEmpty)
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (int i = 0; i < selectedImages.length; i++)
                              _ImagePreview(
                                url: selectedImages[i],
                                onRemove: () {
                                  setDialogState(() {
                                    selectedImages.removeAt(i);
                                  });
                                },
                              ),
                            for (int i = 0; i < newImages.length; i++)
                              _NewImagePreview(
                                image: newImages[i],
                                onRemove: () {
                                  setDialogState(() {
                                    newImages.removeAt(i);
                                  });
                                },
                              ),
                          ],
                        ),
                      if (newImages.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            '${newImages.length} new image(s) selected. '
                            'They will upload when you save.',
                            style: const TextStyle(
                              fontSize: 11,
                              color: adminBlue,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              FilledButton.icon(
                onPressed: () {
                  if (!formKey.currentState!.validate()) {
                    return;
                  }

                  final parsedPrice = int.tryParse(price.text);
                  final parsedArea = double.tryParse(area.text);

                  if (parsedPrice == null ||
                      parsedPrice <= 0 ||
                      parsedArea == null ||
                      parsedArea <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Enter a valid price and area.',
                        ),
                      ),
                    );
                    return;
                  }

                  Navigator.pop(
                    dialogContext,
                    _PropertyDraft(
                      title: title.text.trim(),
                      category: selectedCategory,
                      listingType: selectedListingType,
                      location: location.text.trim(),
                      price: parsedPrice,
                      area: parsedArea,
                      description: description.text.trim(),
                      imageUrls: List<String>.from(selectedImages),
                      newImages: List<_PickedPropertyImage>.from(newImages),
                    ),
                  );
                },
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save property'),
              ),
            ],
          );
        },
      );
    },
  );

  title.dispose();
  location.dispose();
  price.dispose();
  area.dispose();
  description.dispose();

  if (draft == null) return;

  try {
    final uploadedUrls = <String>[];

    for (final file in draft.newImages) {
      if (file.bytes.isEmpty) {
        throw Exception(
          'Could not read ${file.name}. Please select the image again.',
        );
      }

      final response =
          await ref.read(adminApiRepositoryProvider).uploadPropertyImage(
                bytes: file.bytes,
                fileName: file.name,
              );

      final url = response['url']?.toString() ?? '';

      if (url.isEmpty) {
        throw Exception('The server did not return an image URL.');
      }

      uploadedUrls.add(url);
    }

    final allImageUrls = [
      ...draft.imageUrls,
      ...uploadedUrls,
    ];

    final property = AdminProperty(
      id: current?.id ?? '',
      title: draft.title,
      category: draft.category,
      listingType: draft.listingType,
      location: draft.location,
      seller: current?.seller ?? '',
      price: draft.price,
      areaSqFt: draft.area,
      imageUrl: allImageUrls.isEmpty ? '' : allImageUrls.first,
      imageUrls: allImageUrls,
      status: current?.status ?? 'Published',
      description: draft.description,
      latitude: current?.latitude,
      longitude: current?.longitude,
    );

    if (current == null) {
      await addAdminProperty(ref, property);
    } else {
      await updateAdminProperty(ref, property);
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            current == null
                ? 'Property created successfully.'
                : 'Property updated successfully.',
          ),
        ),
      );
    }
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save property: $error'),
        ),
      );
    }
  }
}

Widget _field(
  TextEditingController controller,
  String label, {
  bool numeric = false,
}) {
  return TextFormField(
    controller: controller,
    keyboardType: numeric ? TextInputType.number : TextInputType.text,
    decoration: InputDecoration(labelText: label),
    validator: (value) {
      if (value == null || value.trim().isEmpty) {
        return 'This field is required';
      }
      return null;
    },
  );
}

class _ImagePreview extends StatelessWidget {
  const _ImagePreview({
    required this.url,
    required this.onRemove,
  });

  final String url;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AdminPropertyImage(
          url,
          width: 90,
          height: 75,
        ),
        Positioned(
          right: 0,
          top: 0,
          child: IconButton.filled(
            visualDensity: VisualDensity.compact,
            style: IconButton.styleFrom(
              backgroundColor: Colors.black54,
              foregroundColor: Colors.white,
            ),
            onPressed: onRemove,
            icon: const Icon(Icons.close, size: 15),
          ),
        ),
      ],
    );
  }
}

class _NewImagePreview extends StatelessWidget {
  const _NewImagePreview({
    required this.image,
    required this.onRemove,
  });

  final _PickedPropertyImage image;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 90,
          height: 75,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.grey.shade200,
          ),
          child: Image.memory(
            image.bytes,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.image_not_supported_outlined),
          ),
        ),
        Positioned(
          right: 0,
          top: 0,
          child: IconButton.filled(
            visualDensity: VisualDensity.compact,
            style: IconButton.styleFrom(
              backgroundColor: Colors.black54,
              foregroundColor: Colors.white,
            ),
            onPressed: onRemove,
            icon: const Icon(Icons.close, size: 15),
          ),
        ),
      ],
    );
  }
}

Future<void> _deleteProperty(
  BuildContext context,
  WidgetRef ref,
  AdminProperty property,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Delete property?'),
        content: Text(
          'Are you sure you want to delete "${property.title}"? '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.redAccent,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Yes, delete'),
          ),
        ],
      );
    },
  );

  if (confirmed != true) return;

  try {
    await deleteAdminProperty(ref, property.id);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Property deleted successfully.'),
        ),
      );
    }
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete failed: $error')),
      );
    }
  }
}

Future<void> _viewProperty(
  BuildContext context,
  AdminProperty property,
) async {
  final images = property.imageUrls.isNotEmpty
      ? property.imageUrls
      : property.imageUrl.trim().isNotEmpty
          ? [property.imageUrl]
          : <String>[];

  var currentPage = 0;
  final pageController = PageController();

  try {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            Widget detail(String label, String value) {
              if (value.trim().isEmpty) {
                return const SizedBox.shrink();
              }

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 125,
                      child: Text(
                        label,
                        style: const TextStyle(
                          color: Colors.black54,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        value,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            return AlertDialog(
              title: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Property Details',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(dialogContext),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              content: SizedBox(
                width: 680,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 310,
                        width: double.infinity,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: images.isEmpty
                              ? Container(
                                  color: Colors.grey.shade200,
                                  child: const Center(
                                    child: Icon(
                                      Icons.image_not_supported_outlined,
                                      size: 55,
                                      color: Colors.grey,
                                    ),
                                  ),
                                )
                              : Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    PageView.builder(
                                      controller: pageController,
                                      itemCount: images.length,
                                      onPageChanged: (index) {
                                        setDialogState(() {
                                          currentPage = index;
                                        });
                                      },
                                      itemBuilder: (context, index) {
                                        return Container(
                                          color: Colors.grey.shade100,
                                          child: Image.network(
                                            images[index],
                                            webHtmlElementStrategy:
                                                WebHtmlElementStrategy.fallback,
                                            fit: BoxFit.contain,
                                            width: double.infinity,
                                            errorBuilder: (
                                              context,
                                              error,
                                              stackTrace,
                                            ) {
                                              return const Center(
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      Icons
                                                          .broken_image_outlined,
                                                      size: 45,
                                                      color: Colors.grey,
                                                    ),
                                                    SizedBox(height: 8),
                                                    Text(
                                                      'Unable to load image',
                                                    ),
                                                  ],
                                                ),
                                              );
                                            },
                                            loadingBuilder: (
                                              context,
                                              child,
                                              progress,
                                            ) {
                                              if (progress == null) {
                                                return child;
                                              }

                                              return const Center(
                                                child:
                                                    CircularProgressIndicator(),
                                              );
                                            },
                                          ),
                                        );
                                      },
                                    ),
                                    if (images.length > 1 && currentPage > 0)
                                      Positioned(
                                        left: 10,
                                        top: 0,
                                        bottom: 0,
                                        child: Center(
                                          child: IconButton.filled(
                                            tooltip: 'Previous image',
                                            style: IconButton.styleFrom(
                                              backgroundColor:
                                                  Colors.black.withValues(
                                                alpha: 0.70,
                                              ),
                                              foregroundColor: Colors.white,
                                            ),
                                            onPressed: () {
                                              pageController.previousPage(
                                                duration: const Duration(
                                                  milliseconds: 300,
                                                ),
                                                curve: Curves.easeInOut,
                                              );
                                            },
                                            icon: const Icon(
                                              Icons.arrow_back_ios_new,
                                            ),
                                          ),
                                        ),
                                      ),
                                    if (images.length > 1 &&
                                        currentPage < images.length - 1)
                                      Positioned(
                                        right: 10,
                                        top: 0,
                                        bottom: 0,
                                        child: Center(
                                          child: IconButton.filled(
                                            tooltip: 'Next image',
                                            style: IconButton.styleFrom(
                                              backgroundColor:
                                                  Colors.black.withValues(
                                                alpha: 0.70,
                                              ),
                                              foregroundColor: Colors.white,
                                            ),
                                            onPressed: () {
                                              pageController.nextPage(
                                                duration: const Duration(
                                                  milliseconds: 300,
                                                ),
                                                curve: Curves.easeInOut,
                                              );
                                            },
                                            icon: const Icon(
                                              Icons.arrow_forward_ios,
                                            ),
                                          ),
                                        ),
                                      ),
                                    if (images.length > 1)
                                      Positioned(
                                        right: 12,
                                        bottom: 12,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 7,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.black87,
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            '${currentPage + 1}/${images.length}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        property.title,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        adminPriceText(property),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: adminBlue,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          AdminStatus(property.status),
                          const SizedBox(width: 10),
                          Text(
                            '${images.length} photo(s)',
                            style: const TextStyle(
                              color: Colors.black54,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 28),
                      detail('Property ID', property.id),
                      detail(
                          'Listing', property.isRent ? 'For Rent' : 'For Sale'),
                      detail('Category', property.category),
                      detail('Location', property.location),
                      detail('Seller', property.seller),
                      detail(
                        'Area',
                        '${property.areaSqFt.toStringAsFixed(0)} Sq.Ft',
                      ),
                      detail(
                        property.isRent ? 'Monthly rent' : 'Price',
                        adminPriceText(property),
                      ),
                      if (property.marketPrice != null &&
                          property.marketPrice! > 0) ...[
                        detail(
                          'AI market price',
                          '${formatAdminMoney(property.marketPrice!)}'
                              '${(property.marketRatePerSqFt ?? 0) > 0 ? ' (${formatAdminMoney(property.marketRatePerSqFt!)}/Sq.Ft)' : ''}',
                        ),
                        if (adminPriceGapLabel(property).isNotEmpty)
                          detail(
                              'Price vs market', adminPriceGapLabel(property)),
                      ],
                      if (property.latitude != null &&
                          property.longitude != null) ...[
                        detail(
                          'GPS Location',
                          '${property.latitude}, ${property.longitude}',
                        ),
                        const SizedBox(height: 8),
                        LocationPreviewMap(
                          latitude: property.latitude!,
                          longitude: property.longitude!,
                          title: property.title,
                          height: 240,
                        ),
                        const SizedBox(height: 8),
                      ],
                      if (property.createdAt != null)
                        detail(
                          'Created',
                          property.createdAt!.toLocal().toString(),
                        ),
                      if (property.description.trim().isNotEmpty) ...[
                        const Divider(height: 28),
                        const Text(
                          'Property Description',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          property.description,
                          style: const TextStyle(height: 1.5),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Close'),
                ),
              ],
            );
          },
        );
      },
    );
  } finally {
    pageController.dispose();
  }
}

String adminPriceText(AdminProperty p) =>
    p.isRent ? '${formatAdminMoney(p.price)}/mo' : formatAdminMoney(p.price);

String adminPriceGapLabel(AdminProperty p) {
  final gap = p.priceGapPercent;
  if (gap == null) return '';
  if (gap.abs() < 5) return 'Fair price';
  return '${gap.abs().round()}% ${gap < 0 ? 'below' : 'above'} market';
}

class _MarketPriceCell extends StatelessWidget {
  const _MarketPriceCell({required this.property});

  final AdminProperty property;

  @override
  Widget build(BuildContext context) {
    final market = property.marketPrice;
    if (market == null || market <= 0) return const Text('-');
    final gap = property.priceGapPercent;
    final label = adminPriceGapLabel(property);
    final color = gap == null || gap.abs() < 5
        ? Colors.blueGrey
        : gap > 0
            ? Colors.deepOrange
            : Colors.green;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          formatAdminMoney(market),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        if (label.isNotEmpty)
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
      ],
    );
  }
}
