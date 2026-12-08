// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:go_router/go_router.dart';
// import '../../../app/theme/app_colors.dart';
// import '../../../core/utils/validators.dart';
// import '../../../core/widgets/app_text_field.dart';
// import '../../../core/widgets/primary_button.dart';
//
// class ForgotPasswordScreen extends StatefulWidget {
//   const ForgotPasswordScreen({super.key});
//
//   @override
//   State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
// }
//
// class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _mobile = TextEditingController();
//   bool _sent = false;
//
//   @override
//   void dispose() {
//     _mobile.dispose();
//     super.dispose();
//   }
//
//   void _send() {
//     if (!_formKey.currentState!.validate()) return;
//     setState(() => _sent = true);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final textTheme = Theme.of(context).textTheme;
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
//       ),
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.all(24),
//           child: Form(
//             key: _formKey,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
//                 const Icon(Icons.lock_reset_rounded,
//                     size: 72, color: AppColors.royalBlue),
//                 const SizedBox(height: 16),
//                 Text('Forgot Password?',
//                     textAlign: TextAlign.center,
//                     style: textTheme.headlineSmall),
//                 const SizedBox(height: 6),
//                 Text(
//                   'Enter your registered mobile number and we will help you reset your password.',
//                   textAlign: TextAlign.center,
//                   style: textTheme.bodySmall,
//                 ),
//                 const SizedBox(height: 24),
//                 AppTextField(
//                   controller: _mobile,
//                   hint: 'Mobile number',
//                   prefixIcon: Icons.phone_iphone_rounded,
//                   keyboardType: TextInputType.phone,
//                   maxLength: 10,
//                   inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//                   validator: Validators.mobile,
//                   onSubmitted: (_) => _send(),
//                 ),
//                 const SizedBox(height: 16),
//                 if (_sent)
//                   Container(
//                     padding: const EdgeInsets.all(12),
//                     margin: const EdgeInsets.only(bottom: 16),
//                     decoration: BoxDecoration(
//                       color: AppColors.greenLight,
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: const Text(
//                       'If this number is registered, you will receive reset instructions shortly.',
//                       style: TextStyle(fontSize: 13),
//                     ),
//                   ),
//                 PrimaryButton(label: 'Send Reset Link', onPressed: _send),
//               ],
//             ),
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
import '../../../core/network/api_client.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../data/auth_repository.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailForm = GlobalKey<FormState>();
  final _resetForm = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  Timer? _timer;
  int _resendIn = 0;
  bool _codeSent = false;
  bool _busy = false;
  bool _hide = true;
  String? _error;

  @override
  void dispose() {
    _timer?.cancel();
    _email.dispose();
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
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

  Future<void> _sendCode() async {
    if (!_emailForm.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final wait =
          await ref.read(authRepositoryProvider).forgotPassword(_email.text);
      if (!mounted) return;
      setState(() => _codeSent = true);
      _startTimer(wait);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(
            () => _error = 'Could not send the code. Check your connection.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reset() async {
    if (!_resetForm.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).resetPassword(
            email: _email.text,
            code: _code.text,
            newPassword: _password.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content:
              Text('Password updated. Please log in with your new password.')));
      context.go(AppRoutes.login);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not reset the password. Try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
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
                  const Icon(Icons.lock_reset_rounded,
                      size: 72, color: AppColors.royalBlue),
                  const SizedBox(height: 16),
                  Text('Forgot Password?',
                      textAlign: TextAlign.center,
                      style: textTheme.headlineSmall),
                  const SizedBox(height: 6),
                  Text(
                    _codeSent
                        ? 'Enter the 6-digit code we emailed to ${_email.text.trim()} and choose a new password.'
                        : 'Enter your registered email address and we will email you a reset code.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: 24),
                  Form(
                    key: _emailForm,
                    child: AppTextField(
                      controller: _email,
                      hint: 'Email address',
                      prefixIcon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      validator: Validators.email,
                      onSubmitted: (_) => _codeSent ? null : _sendCode(),
                    ),
                  ),
                  if (_codeSent) ...[
                    const SizedBox(height: 14),
                    Form(
                      key: _resetForm,
                      child: Column(children: [
                        AppTextField(
                          controller: _code,
                          hint: '6-digit code',
                          prefixIcon: Icons.pin_outlined,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          validator: (v) => (v ?? '').trim().length == 6
                              ? null
                              : 'Enter the 6-digit code',
                        ),
                        const SizedBox(height: 14),
                        AppTextField(
                          controller: _password,
                          hint: 'New password',
                          prefixIcon: Icons.lock_outline_rounded,
                          obscureText: _hide,
                          validator: Validators.password,
                          suffix: IconButton(
                            icon: Icon(
                              _hide
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: AppColors.textSecondary,
                            ),
                            onPressed: () => setState(() => _hide = !_hide),
                          ),
                        ),
                        const SizedBox(height: 14),
                        AppTextField(
                          controller: _confirm,
                          hint: 'Confirm new password',
                          prefixIcon: Icons.lock_outline_rounded,
                          obscureText: _hide,
                          validator: (v) => v != _password.text
                              ? 'Passwords do not match'
                              : null,
                          onSubmitted: (_) => _reset(),
                        ),
                      ]),
                    ),
                  ],
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(_error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.error)),
                    ),
                  const SizedBox(height: 18),
                  PrimaryButton(
                    label: _codeSent ? 'Reset Password' : 'Send Code',
                    isLoading: _busy,
                    onPressed: _codeSent ? _reset : _sendCode,
                  ),
                  if (_codeSent)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Center(
                        child: _resendIn > 0
                            ? Text('Resend code in ${_resendIn}s',
                                style: textTheme.bodySmall)
                            : TextButton(
                                onPressed: _busy ? null : _sendCode,
                                child: const Text('Resend code'),
                              ),
                      ),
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
