// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart' as gm;
// import 'package:indo_estate/features/settings/presentation/office_contact_info.dart';
// import 'package:url_launcher/url_launcher.dart';
//
// import '../../../app/router/app_router.dart';
// import '../../../app/theme/app_colors.dart';
// import '../../../core/utils/login_guard.dart';
// import '../../../core/widgets/primary_button.dart';
// import '../../authentication/data/auth_repository.dart';
// import '../../final/presentation/final_screen.dart';
// import '../../../core/auth/auth_provider.dart';
//
// class ContactUsScreen extends ConsumerStatefulWidget {
//   const ContactUsScreen({super.key});
//
//   @override
//   ConsumerState<ContactUsScreen> createState() => _ContactUsScreenState();
// }
//
// class _ContactUsScreenState extends ConsumerState<ContactUsScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _subject = TextEditingController();
//   final _message = TextEditingController();
//   final _name = TextEditingController();
//   final _phone = TextEditingController();
//   bool _sending = false;
//   String? _error;
//
//   OfficeContact get _office => officeContact;
//
//   @override
//   void dispose() {
//     _subject.dispose();
//     _message.dispose();
//     _name.dispose();
//     _phone.dispose();
//     super.dispose();
//   }
//
//   void _toast(String text) {
//     if (!mounted) return;
//     ScaffoldMessenger.of(context)
//       ..hideCurrentSnackBar()
//       ..showSnackBar(SnackBar(content: Text(text)));
//   }
//
//   Future<void> _open(Uri uri, {String failure = 'Could not open this.'}) async {
//     try {
//       final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
//       if (!ok) _toast(failure);
//     } catch (_) {
//       _toast(failure);
//     }
//   }
//
//   Future<void> _call() => _open(
//         Uri(scheme: 'tel', path: _office.phone.replaceAll(' ', '')),
//         failure: 'Could not start the call.',
//       );
//
//   Future<void> _email() => _open(
//         Uri(
//           scheme: 'mailto',
//           path: _office.email,
//           query:
//               'subject=${Uri.encodeComponent('Enquiry from Indo Campas app')}',
//         ),
//         failure: 'No email app found.',
//       );
//
//   Future<void> _whatsapp() {
//     final digits = _office.whatsapp.replaceAll(RegExp(r'[^0-9]'), '');
//     final text = Uri.encodeComponent('Hello, I need help with Indo Campas.');
//     return _open(
//       Uri.parse('https://wa.me/$digits?text=$text'),
//       failure: 'WhatsApp is not installed.',
//     );
//   }
//
//   Future<void> _directions() => _open(
//         Uri.parse('https://www.google.com/maps/dir/?api=1'
//             '&destination=${_office.latitude},${_office.longitude}'),
//         failure: 'Could not open maps.',
//       );
//
//   Future<void> _openMap() => _open(
//         Uri.parse('https://www.google.com/maps/search/?api=1'
//             '&query=${_office.latitude},${_office.longitude}'),
//         failure: 'Could not open maps.',
//       );
//
//   Future<void> _copyAddress() async {
//     await Clipboard.setData(ClipboardData(text: _office.fullAddress));
//     _toast('Address copied');
//   }
//
//   // Future<void> _send() async {
//   //   if (!_formKey.currentState!.validate()) return;
//   //   if (!ensureLoggedIn(context, ref, action: 'send a message to our team')) {
//   //     return;
//   //   }
//   //
//   //   setState(() {
//   //     _sending = true;
//   //     _error = null;
//   //   });
//   //
//   //   try {
//   //     await ref.read(apiClientProvider).postJson('/api/v1/contact', {
//   //       'subject': _subject.text.trim(),
//   //       'message': _message.text.trim(),
//   //     });
//   //     if (!mounted) return;
//   //     context.pushReplacement(
//   //       AppRoutes.finalScreen,
//   //       extra: const FinalScreenArgs(
//   //         title: 'Thank You!',
//   //         message: 'We have received your message and will get back to you.',
//   //       ),
//   //     );
//   //   } catch (error) {
//   //     if (mounted) {
//   //       setState(() => _error = 'Could not send your message: $error');
//   //     }
//   //   } finally {
//   //     if (mounted) setState(() => _sending = false);
//   //   }
//   // }
//
//   Future<void> _send() async {
//     if (!_formKey.currentState!.validate()) return;
//
//     final auth = ref.read(authProvider);
//     final needName = !auth.isLoggedIn;
//     final needPhone = !auth.isLoggedIn || auth.mobile.trim().isEmpty;
//
//     setState(() {
//       _sending = true;
//       _error = null;
//     });
//
//     try {
//       final api = ref.read(apiClientProvider);
//       final body = <String, dynamic>{
//         'subject': _subject.text.trim(),
//         'message': _message.text.trim(),
//         if (needPhone) 'phone': _phone.text.trim(),
//       };
//       if (auth.isLoggedIn) {
//         await api.postJson('/api/v1/contact', body);
//       } else {
//         await api.postJson('/api/v1/public/contact', {
//           ...body,
//           'name': _name.text.trim(),
//         });
//       }
//       if (!mounted) return;
//       context.pushReplacement(
//         AppRoutes.finalScreen,
//         extra: const FinalScreenArgs(
//           title: 'Thank You!',
//           message: 'We have received your message and will get back to you.',
//         ),
//       );
//     } catch (error) {
//       if (mounted)
//         setState(() => _error = 'Could not send your message: $error');
//     } finally {
//       if (mounted) setState(() => _sending = false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final o = _office;
//
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       appBar: AppBar(
//         backgroundColor: AppColors.surface,
//         title: const Text('Contact Us',
//             style: TextStyle(fontWeight: FontWeight.w700)),
//         centerTitle: true,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_rounded),
//           onPressed: () => context.pop(),
//         ),
//       ),
//       body: SafeArea(
//         child: Center(
//           child: ConstrainedBox(
//             constraints: const BoxConstraints(maxWidth: 720),
//             child: ListView(
//               padding: const EdgeInsets.all(16),
//               children: [
//                 if (kDebugMode && !o.hasAny) _setupNotice(),
//                 if (o.hasAny) ...[
//                   _quickActions(o),
//                   const SizedBox(height: 14),
//                   _officeCard(o),
//                 ],
//                 if (o.hasMap) ...[
//                   const SizedBox(height: 14),
//                   _mapCard(o),
//                 ],
//                 const SizedBox(height: 14),
//                 _chatCard(o),
//                 const SizedBox(height: 14),
//                 _messageForm(),
//                 const SizedBox(height: 20),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _setupNotice() => const Card(
//         color: AppColors.copperLight,
//         child: Padding(
//           padding: EdgeInsets.all(14),
//           child: Text(
//             'Office details are not set yet. Fill in office_contact_info.dart '
//             '(name, address, phone, email, hours, map coordinates). '
//             'This note is only visible in debug builds.',
//           ),
//         ),
//       );
//
//   Widget _quickActions(OfficeContact o) {
//     final actions = <Widget>[
//       if (o.phone.isNotEmpty)
//         _QuickAction(icon: Icons.call_rounded, label: 'Call', onTap: _call),
//       if (o.whatsapp.isNotEmpty)
//         _QuickAction(
//             icon: Icons.chat_rounded, label: 'WhatsApp', onTap: _whatsapp),
//       if (o.email.isNotEmpty)
//         _QuickAction(icon: Icons.email_rounded, label: 'Email', onTap: _email),
//       if (o.hasMap)
//         _QuickAction(
//             icon: Icons.directions_rounded,
//             label: 'Directions',
//             onTap: _directions),
//     ];
//     if (actions.isEmpty) return const SizedBox.shrink();
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//       children: actions,
//     );
//   }
//
//   Widget _officeCard(OfficeContact o) {
//     final rows = <Widget>[
//       if (o.addressLines.isNotEmpty)
//         _InfoRow(
//           icon: Icons.location_on_rounded,
//           title: 'Address',
//           value: o.addressLines.join('\n'),
//           trailing: IconButton(
//             tooltip: 'Copy address',
//             icon: const Icon(Icons.copy_rounded, size: 19),
//             onPressed: _copyAddress,
//           ),
//           onTap: o.hasMap ? _openMap : null,
//         ),
//       if (o.phone.isNotEmpty)
//         _InfoRow(
//           icon: Icons.call_rounded,
//           title: 'Phone',
//           value: o.phone,
//           onTap: _call,
//         ),
//       if (o.email.isNotEmpty)
//         _InfoRow(
//           icon: Icons.email_rounded,
//           title: 'Email',
//           value: o.email,
//           onTap: _email,
//         ),
//       if (o.hours.isNotEmpty)
//         _InfoRow(
//           icon: Icons.schedule_rounded,
//           title: 'Working hours',
//           value: o.hours,
//         ),
//     ];
//
//     return Card(
//       elevation: 0,
//       color: AppColors.surface,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(18),
//         side: const BorderSide(color: AppColors.border),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(children: [
//               const Icon(Icons.apartment_rounded,
//                   color: AppColors.royalBlueDark),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: Text(
//                   o.name.isEmpty ? 'Our office' : o.name,
//                   style: const TextStyle(
//                       fontSize: 17, fontWeight: FontWeight.w900),
//                 ),
//               ),
//             ]),
//             const SizedBox(height: 6),
//             ...rows,
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _mapCard(OfficeContact o) {
//     final target = gm.LatLng(o.latitude!, o.longitude!);
//     final lite = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
//
//     return Card(
//       elevation: 0,
//       clipBehavior: Clip.antiAlias,
//       color: AppColors.surface,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(18),
//         side: const BorderSide(color: AppColors.border),
//       ),
//       child: Column(
//         children: [
//           SizedBox(
//             height: 230,
//             child: Semantics(
//               label: 'Map showing ${o.name.isEmpty ? 'our office' : o.name}',
//               child: gm.GoogleMap(
//                 initialCameraPosition:
//                     gm.CameraPosition(target: target, zoom: 16.5),
//                 liteModeEnabled: lite,
//                 markers: {
//                   gm.Marker(
//                     markerId: const gm.MarkerId('office'),
//                     position: target,
//                     infoWindow: gm.InfoWindow(
//                       title: o.name.isEmpty ? 'Our office' : o.name,
//                       snippet: o.fullAddress,
//                     ),
//                   ),
//                 },
//                 zoomControlsEnabled: false,
//                 mapToolbarEnabled: false,
//                 myLocationEnabled: false,
//                 myLocationButtonEnabled: false,
//                 scrollGesturesEnabled: false,
//                 rotateGesturesEnabled: false,
//                 tiltGesturesEnabled: false,
//                 onTap: (_) => _openMap(),
//               ),
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(10),
//             child: Row(children: [
//               Expanded(
//                 child: OutlinedButton.icon(
//                   onPressed: _openMap,
//                   icon: const Icon(Icons.map_outlined, size: 18),
//                   label: const Text('Open in Maps'),
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: FilledButton.icon(
//                   onPressed: _directions,
//                   icon: const Icon(Icons.directions_rounded, size: 18),
//                   label: const Text('Get directions'),
//                 ),
//               ),
//             ]),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _chatCard(OfficeContact o) {
//     return Card(
//       elevation: 0,
//       color: AppColors.greenLight,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(18),
//         side: const BorderSide(color: AppColors.border),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(14),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text('Chat with us',
//                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
//             const SizedBox(height: 4),
//             const Text(
//               'Get an instant answer, or reach our team directly.',
//               style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
//             ),
//             const SizedBox(height: 10),
//             SizedBox(
//               width: double.infinity,
//               child: FilledButton.icon(
//                 onPressed: () => context.push(AppRoutes.aiAssistant),
//                 icon: const Icon(Icons.smart_toy_outlined),
//                 label: const Text('Chat with Indo Campas assistant'),
//               ),
//             ),
//             if (o.whatsapp.isNotEmpty) ...[
//               const SizedBox(height: 8),
//               SizedBox(
//                 width: double.infinity,
//                 child: OutlinedButton.icon(
//                   onPressed: _whatsapp,
//                   icon: const Icon(Icons.chat_rounded),
//                   label: const Text('Chat on WhatsApp'),
//                 ),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _messageForm() {
//     return Card(
//       elevation: 0,
//       color: AppColors.surface,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(18),
//         side: const BorderSide(color: AppColors.border),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(14),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               const Text('Send us a message',
//                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
//               const SizedBox(height: 10),
//               Builder(builder: (context) {
//                 final auth = ref.watch(authProvider);
//                 final needName = !auth.isLoggedIn;
//                 final needPhone =
//                     !auth.isLoggedIn || auth.mobile.trim().isEmpty;
//                 return Column(
//                   crossAxisAlignment: CrossAxisAlignment.stretch,
//                   children: [
//                     if (!needName && !needPhone)
//                       Padding(
//                         padding: const EdgeInsets.only(bottom: 10),
//                         child: Text(
//                           'Sending as ${auth.name}  •  +91 ${auth.mobile}',
//                           style: const TextStyle(
//                               fontSize: 12.5, color: AppColors.textSecondary),
//                         ),
//                       ),
//                     if (needName)
//                       TextFormField(
//                         controller: _name,
//                         textCapitalization: TextCapitalization.words,
//                         decoration:
//                             const InputDecoration(hintText: 'Your name'),
//                         validator: (v) => (v == null || v.trim().length < 2)
//                             ? 'Enter your name'
//                             : null,
//                       ),
//                     if (needName) const SizedBox(height: 8),
//                     if (needPhone)
//                       TextFormField(
//                         controller: _phone,
//                         keyboardType: TextInputType.phone,
//                         maxLength: 10,
//                         inputFormatters: [
//                           FilteringTextInputFormatter.digitsOnly
//                         ],
//                         decoration: const InputDecoration(
//                             hintText: 'Phone number',
//                             prefixText: '+91 ',
//                             counterText: ''),
//                         validator: (v) =>
//                             RegExp(r'^[6-9]\d{9}$').hasMatch((v ?? '').trim())
//                                 ? null
//                                 : 'Enter a valid 10-digit mobile number',
//                       ),
//                     if (needPhone) const SizedBox(height: 8),
//                   ],
//                 );
//               }),
//               TextFormField(
//                 controller: _subject,
//                 maxLength: 150,
//                 decoration: const InputDecoration(hintText: 'Subject'),
//                 validator: (v) =>
//                     (v == null || v.trim().isEmpty) ? 'Enter a subject' : null,
//               ),
//               const SizedBox(height: 8),
//               TextFormField(
//                 controller: _message,
//                 maxLines: 6,
//                 maxLength: 3000,
//                 decoration: const InputDecoration(
//                   hintText: 'How can we help you?',
//                   alignLabelWithHint: true,
//                 ),
//                 validator: (v) => (v == null || v.trim().length < 10)
//                     ? 'Please write a little more (at least 10 characters)'
//                     : null,
//               ),
//               if (_error != null) ...[
//                 const SizedBox(height: 8),
//                 Text(_error!, style: const TextStyle(color: AppColors.error)),
//               ],
//               const SizedBox(height: 12),
//               PrimaryButton(
//                 label: _sending ? 'Sending...' : 'Send Message',
//                 onPressed: _sending ? null : _send,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _QuickAction extends StatelessWidget {
//   const _QuickAction(
//       {required this.icon, required this.label, required this.onTap});
//
//   final IconData icon;
//   final String label;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     return Semantics(
//       button: true,
//       label: label,
//       child: InkWell(
//         borderRadius: BorderRadius.circular(16),
//         onTap: onTap,
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               CircleAvatar(
//                 radius: 24,
//                 backgroundColor: AppColors.greenLight,
//                 child: Icon(icon, color: AppColors.royalBlueDark),
//               ),
//               const SizedBox(height: 5),
//               Text(label,
//                   style: const TextStyle(
//                       fontSize: 12, fontWeight: FontWeight.w700)),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _InfoRow extends StatelessWidget {
//   const _InfoRow({
//     required this.icon,
//     required this.title,
//     required this.value,
//     this.onTap,
//     this.trailing,
//   });
//
//   final IconData icon;
//   final String title;
//   final String value;
//   final VoidCallback? onTap;
//   final Widget? trailing;
//
//   @override
//   Widget build(BuildContext context) {
//     return InkWell(
//       borderRadius: BorderRadius.circular(12),
//       onTap: onTap,
//       child: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 9),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Icon(icon, size: 20, color: AppColors.royalBlue),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(title,
//                       style: const TextStyle(
//                           fontSize: 11.5, color: AppColors.textSecondary)),
//                   const SizedBox(height: 2),
//                   Text(value,
//                       style: const TextStyle(
//                           fontSize: 14, fontWeight: FontWeight.w700)),
//                 ],
//               ),
//             ),
//             if (trailing != null) trailing!,
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gm;
import 'package:indo_estate/features/settings/presentation/office_contact_info.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/login_guard.dart';
import '../../../core/widgets/primary_button.dart';
import '../../authentication/data/auth_repository.dart';
import '../../final/presentation/final_screen.dart';

class ContactUsScreen extends ConsumerStatefulWidget {
  const ContactUsScreen({super.key});

  @override
  ConsumerState<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends ConsumerState<ContactUsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subject = TextEditingController();
  final _message = TextEditingController();
  bool _sending = false;
  String? _error;

  OfficeContact get _office => officeContact;

  @override
  void dispose() {
    _subject.dispose();
    _message.dispose();
    super.dispose();
  }

  void _toast(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _open(Uri uri, {String failure = 'Could not open this.'}) async {
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) _toast(failure);
    } catch (_) {
      _toast(failure);
    }
  }

  Future<void> _call() => _open(
        Uri(scheme: 'tel', path: _office.phone.replaceAll(' ', '')),
        failure: 'Could not start the call.',
      );

  Future<void> _email() => _open(
        Uri(
          scheme: 'mailto',
          path: _office.email,
          query:
              'subject=${Uri.encodeComponent('Enquiry from Indo Campas app')}',
        ),
        failure: 'No email app found.',
      );

  Future<void> _whatsapp() {
    final digits = _office.whatsapp.replaceAll(RegExp(r'[^0-9]'), '');
    final text = Uri.encodeComponent('Hello, I need help with Indo Campas.');
    return _open(
      Uri.parse('https://wa.me/$digits?text=$text'),
      failure: 'WhatsApp is not installed.',
    );
  }

  Future<void> _directions() => _open(
        Uri.parse('https://www.google.com/maps/dir/?api=1'
            '&destination=${_office.latitude},${_office.longitude}'),
        failure: 'Could not open maps.',
      );

  Future<void> _openMap() => _open(
        Uri.parse('https://www.google.com/maps/search/?api=1'
            '&query=${_office.latitude},${_office.longitude}'),
        failure: 'Could not open maps.',
      );

  Future<void> _copyAddress() async {
    await Clipboard.setData(ClipboardData(text: _office.fullAddress));
    _toast('Address copied');
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    if (!ensureLoggedIn(context, ref, action: 'send a message to our team')) {
      return;
    }

    setState(() {
      _sending = true;
      _error = null;
    });

    try {
      await ref.read(apiClientProvider).postJson('/api/v1/contact', {
        'subject': _subject.text.trim(),
        'message': _message.text.trim(),
      });
      if (!mounted) return;
      context.pushReplacement(
        AppRoutes.finalScreen,
        extra: const FinalScreenArgs(
          title: 'Thank You!',
          message: 'We have received your message and will get back to you.',
        ),
      );
    } catch (error) {
      if (mounted) {
        setState(() => _error = 'Could not send your message: $error');
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = _office;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Contact Us',
            style: TextStyle(fontWeight: FontWeight.w700)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            tooltip: 'My messages',
            icon: const Icon(Icons.forum_outlined),
            onPressed: () {
              if (!ensureLoggedIn(context, ref, action: 'see your messages')) {
                return;
              }
              context.push(AppRoutes.messages);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (kDebugMode && !o.hasAny) _setupNotice(),
                if (o.hasAny) ...[
                  _quickActions(o),
                  const SizedBox(height: 14),
                  _officeCard(o),
                ],
                if (o.hasMap) ...[
                  const SizedBox(height: 14),
                  _mapCard(o),
                ],
                const SizedBox(height: 14),
                _chatCard(o),
                const SizedBox(height: 14),
                _messageForm(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _setupNotice() => const Card(
        color: AppColors.copperLight,
        child: Padding(
          padding: EdgeInsets.all(14),
          child: Text(
            'Office details are not set yet. Fill in office_contact_info.dart '
            '(name, address, phone, email, hours, map coordinates). '
            'This note is only visible in debug builds.',
          ),
        ),
      );

  Widget _quickActions(OfficeContact o) {
    final actions = <Widget>[
      if (o.phone.isNotEmpty)
        _QuickAction(icon: Icons.call_rounded, label: 'Call', onTap: _call),
      if (o.whatsapp.isNotEmpty)
        _QuickAction(
            icon: Icons.chat_rounded, label: 'WhatsApp', onTap: _whatsapp),
      if (o.email.isNotEmpty)
        _QuickAction(icon: Icons.email_rounded, label: 'Email', onTap: _email),
      if (o.hasMap)
        _QuickAction(
            icon: Icons.directions_rounded,
            label: 'Directions',
            onTap: _directions),
    ];
    if (actions.isEmpty) return const SizedBox.shrink();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: actions,
    );
  }

  Widget _officeCard(OfficeContact o) {
    final rows = <Widget>[
      if (o.addressLines.isNotEmpty)
        _InfoRow(
          icon: Icons.location_on_rounded,
          title: 'Address',
          value: o.addressLines.join('\n'),
          trailing: IconButton(
            tooltip: 'Copy address',
            icon: const Icon(Icons.copy_rounded, size: 19),
            onPressed: _copyAddress,
          ),
          onTap: o.hasMap ? _openMap : null,
        ),
      if (o.phone.isNotEmpty)
        _InfoRow(
          icon: Icons.call_rounded,
          title: 'Phone',
          value: o.phone,
          onTap: _call,
        ),
      if (o.email.isNotEmpty)
        _InfoRow(
          icon: Icons.email_rounded,
          title: 'Email',
          value: o.email,
          onTap: _email,
        ),
      if (o.hours.isNotEmpty)
        _InfoRow(
          icon: Icons.schedule_rounded,
          title: 'Working hours',
          value: o.hours,
        ),
    ];

    return Card(
      elevation: 0,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.apartment_rounded,
                  color: AppColors.royalBlueDark),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  o.name.isEmpty ? 'Our office' : o.name,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w900),
                ),
              ),
            ]),
            const SizedBox(height: 6),
            ...rows,
          ],
        ),
      ),
    );
  }

  Widget _mapCard(OfficeContact o) {
    final target = gm.LatLng(o.latitude!, o.longitude!);
    final lite = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 230,
            child: Semantics(
              label: 'Map showing ${o.name.isEmpty ? 'our office' : o.name}',
              child: gm.GoogleMap(
                initialCameraPosition:
                    gm.CameraPosition(target: target, zoom: 16.5),
                liteModeEnabled: lite,
                markers: {
                  gm.Marker(
                    markerId: const gm.MarkerId('office'),
                    position: target,
                    infoWindow: gm.InfoWindow(
                      title: o.name.isEmpty ? 'Our office' : o.name,
                      snippet: o.fullAddress,
                    ),
                  ),
                },
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                myLocationEnabled: false,
                myLocationButtonEnabled: false,
                scrollGesturesEnabled: false,
                rotateGesturesEnabled: false,
                tiltGesturesEnabled: false,
                onTap: (_) => _openMap(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _openMap,
                  icon: const Icon(Icons.map_outlined, size: 18),
                  label: const Text('Open in Maps'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _directions,
                  icon: const Icon(Icons.directions_rounded, size: 18),
                  label: const Text('Get directions'),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _chatCard(OfficeContact o) {
    return Card(
      elevation: 0,
      color: AppColors.greenLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Chat with us',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            const Text(
              'Get an instant answer, or reach our team directly.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => context.push(AppRoutes.aiAssistant),
                icon: const Icon(Icons.smart_toy_outlined),
                label: const Text('Chat with Indo Campas assistant'),
              ),
            ),
            if (o.whatsapp.isNotEmpty) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _whatsapp,
                  icon: const Icon(Icons.chat_rounded),
                  label: const Text('Chat on WhatsApp'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _messageForm() {
    return Card(
      elevation: 0,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Send us a message',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              TextFormField(
                controller: _subject,
                maxLength: 150,
                decoration: const InputDecoration(hintText: 'Subject'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter a subject' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _message,
                maxLines: 6,
                maxLength: 3000,
                decoration: const InputDecoration(
                  hintText: 'How can we help you?',
                  alignLabelWithHint: true,
                ),
                validator: (v) => (v == null || v.trim().length < 10)
                    ? 'Please write a little more (at least 10 characters)'
                    : null,
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: const TextStyle(color: AppColors.error)),
              ],
              const SizedBox(height: 12),
              PrimaryButton(
                label: _sending ? 'Sending...' : 'Send Message',
                onPressed: _sending ? null : _send,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction(
      {required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.greenLight,
                child: Icon(icon, color: AppColors.royalBlueDark),
              ),
              const SizedBox(height: 5),
              Text(label,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    required this.value,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: AppColors.royalBlue),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 11.5, color: AppColors.textSecondary)),
                  const SizedBox(height: 2),
                  Text(value,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}
