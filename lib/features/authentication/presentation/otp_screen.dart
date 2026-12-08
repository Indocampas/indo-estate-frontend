// import 'dart:async';
//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
//
// import '../../../app/router/app_router.dart';
// import '../../../app/theme/app_colors.dart';
// import '../../../core/auth/auth_provider.dart';
// import '../../../core/utils/demo_session_store.dart';
// import '../../../core/widgets/primary_button.dart';
//
// class OtpScreen extends ConsumerStatefulWidget {
//   const OtpScreen({super.key, required this.mobile});
//
//   final String mobile;
//
//   @override
//   ConsumerState<OtpScreen> createState() => _OtpScreenState();
// }
//
// class _OtpScreenState extends ConsumerState<OtpScreen> {
//   static const _demoOtp = '123456';
//
//   final _code = TextEditingController();
//   Timer? _timer;
//   int _resendIn = 30;
//   String? _error;
//   bool _busy = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _startTimer();
//   }
//
//   void _resend() {
//     setState(_startTimer);
//   }
//
//   void _startTimer() {
//     _timer?.cancel();
//     _resendIn = 30;
//     _timer = Timer.periodic(const Duration(seconds: 1), (t) {
//       if (!mounted) {
//         t.cancel();
//         return;
//       }
//       setState(() => _resendIn--);
//       if (_resendIn <= 0) t.cancel();
//     });
//   }
//
//   @override
//   void dispose() {
//     _timer?.cancel();
//     _code.dispose();
//     super.dispose();
//   }
//
//   Future<void> _verify() async {
//     final entered = _code.text.trim();
//     if (entered.length != 6) {
//       setState(() => _error = 'Enter the 6-digit code.');
//       return;
//     }
//     if (entered != _demoOtp) {
//       setState(() => _error = 'Incorrect code. Please try again.');
//       return;
//     }
//     setState(() => _busy = true);
//     const name = 'Indo Estate User';
//     const email = '';
//
//     ref
//         .read(authProvider.notifier)
//         .signIn(mobile: widget.mobile, name: name, email: email);
//     await DemoSessionStore.saveUser(
//         mobile: widget.mobile, name: name, email: email);
//     if (!mounted) return;
//     context.go(AppRoutes.roleSelection);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final text = Theme.of(context).textTheme;
//     return Scaffold(
//       backgroundColor: AppColors.surface,
//       appBar: AppBar(
//         backgroundColor: AppColors.surface,
//         title: const Text('OTP Verification'),
//       ),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               const Icon(Icons.sms_outlined,
//                   size: 64, color: AppColors.royalBlue),
//               const SizedBox(height: 18),
//               Text('Verify your mobile number',
//                   style: text.headlineSmall, textAlign: TextAlign.center),
//               const SizedBox(height: 8),
//               Text('Enter the 6-digit code sent to +91 ${widget.mobile}',
//                   textAlign: TextAlign.center, style: text.bodySmall),
//               const SizedBox(height: 14),
//               Container(
//                 padding: const EdgeInsets.all(10),
//                 decoration: BoxDecoration(
//                   color: AppColors.copperLight,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: const Text(
//                   'Demo build: no SMS is sent. Use code 123456.',
//                   textAlign: TextAlign.center,
//                   style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
//                 ),
//               ),
//               const SizedBox(height: 24),
//               TextField(
//                 controller: _code,
//                 keyboardType: TextInputType.number,
//                 textAlign: TextAlign.center,
//                 maxLength: 6,
//                 style: const TextStyle(
//                     fontSize: 26,
//                     fontWeight: FontWeight.w800,
//                     letterSpacing: 10),
//                 inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//                 decoration:
//                     const InputDecoration(hintText: '••••••', counterText: ''),
//                 onChanged: (_) => setState(() => _error = null),
//                 onSubmitted: (_) => _verify(),
//               ),
//               if (_error != null)
//                 Padding(
//                   padding: const EdgeInsets.only(top: 8),
//                   child: Text(_error!,
//                       textAlign: TextAlign.center,
//                       style: const TextStyle(color: AppColors.error)),
//                 ),
//               const SizedBox(height: 20),
//               PrimaryButton(
//                   label: 'Verify & Continue',
//                   isLoading: _busy,
//                   onPressed: _verify),
//               const SizedBox(height: 10),
//               Center(
//                 child: _resendIn > 0
//                     ? Text('Resend code in ${_resendIn}s',
//                         style: text.bodySmall)
//                     : TextButton(
//                         onPressed: _resend,
//                         child: const Text('Resend code'),
//                       ),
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
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/app_session_store.dart';
import '../../../core/widgets/primary_button.dart';
import '../data/auth_repository.dart';

class SignUpOtpArgs {
  const SignUpOtpArgs({
    required this.fullName,
    required this.email,
    required this.mobile,
    required this.password,
    this.resendSeconds = 60,
  });

  final String fullName;
  final String email;
  final String mobile;
  final String password;
  final int resendSeconds;
}

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, required this.args});

  final SignUpOtpArgs args;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _code = TextEditingController();
  Timer? _timer;
  int _resendIn = 0;
  String? _error;
  bool _busy = false;
  bool _resending = false;

  @override
  void initState() {
    super.initState();
    _startTimer(widget.args.resendSeconds);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _startTimer(int seconds) {
    _timer?.cancel();
    setState(() => _resendIn = seconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _resendIn--);
      if (_resendIn <= 0) t.cancel();
    });
  }

  Future<void> _resend() async {
    setState(() {
      _resending = true;
      _error = null;
    });
    try {
      final wait = await ref
          .read(authRepositoryProvider)
          .sendRegisterOtp(widget.args.email);
      if (!mounted) return;
      _startTimer(wait);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('A new code was sent.')));
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not send the code. Try again.');
      }
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  Future<void> _verify() async {
    final entered = _code.text.trim();
    if (entered.length != 6) {
      setState(() => _error = 'Enter the 6-digit code.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    final AuthUser user;
    try {
      user = await ref.read(authRepositoryProvider).register(
            fullName: widget.args.fullName,
            email: widget.args.email,
            mobile: widget.args.mobile,
            password: widget.args.password,
            emailOtp: entered,
          );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.message;
      });
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'Could not verify. Check your connection and try again.';
      });
      return;
    }
    if (!mounted) return;

    final mobile = user.mobile.isNotEmpty ? user.mobile : widget.args.mobile;
    ref.read(authProvider.notifier).signIn(
          mobile: mobile,
          name: user.fullName,
          email: user.email,
          role: user.role,
        );
    await AppSessionStore.saveUser(
      mobile: mobile,
      name: user.fullName,
      email: user.email,
      role: user.role,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    context.go(AppRoutes.roleSelection);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Verify your email'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.mark_email_read_outlined,
                      size: 64, color: AppColors.royalBlue),
                  const SizedBox(height: 18),
                  Text('Check your inbox',
                      style: text.headlineSmall, textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text('We sent a 6-digit code to\n${widget.args.email}',
                      textAlign: TextAlign.center, style: text.bodyMedium),
                  const SizedBox(height: 4),
                  Text('Not there? Look in your spam folder.',
                      textAlign: TextAlign.center, style: text.bodySmall),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _code,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 6,
                    autofocus: true,
                    style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 10),
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                        hintText: '••••••', counterText: ''),
                    onChanged: (v) {
                      setState(() => _error = null);
                      if (v.length == 6 && !_busy) _verify();
                    },
                    onSubmitted: (_) => _verify(),
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(_error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.error)),
                    ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                      label: 'Verify & Create Account',
                      isLoading: _busy,
                      onPressed: _verify),
                  const SizedBox(height: 10),
                  Center(
                    child: _resendIn > 0
                        ? Text('Resend code in ${_resendIn}s',
                            style: text.bodySmall)
                        : TextButton(
                            onPressed: _resending ? null : _resend,
                            child:
                                Text(_resending ? 'Sending…' : 'Resend code'),
                          ),
                  ),
                  TextButton(
                    onPressed: _busy ? null : () => context.pop(),
                    child: const Text('Change email address'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
