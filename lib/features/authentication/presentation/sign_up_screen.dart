// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
//
// import '../../../app/router/app_router.dart';
// import '../../../app/theme/app_colors.dart';
// import '../../../core/utils/validators.dart';
// import '../../../core/widgets/app_logo.dart';
// import '../../../core/widgets/app_text_field.dart';
// import '../../../core/widgets/primary_button.dart';
// import '../../../core/network/api_client.dart';
// import '../data/auth_repository.dart';
// import 'otp_screen.dart';
//
// class SignUpScreen extends ConsumerStatefulWidget {
//   const SignUpScreen({super.key});
//
//   @override
//   ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
// }
//
// class _SignUpScreenState extends ConsumerState<SignUpScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _name = TextEditingController();
//   final _mobile = TextEditingController();
//   final _email = TextEditingController();
//   final _password = TextEditingController();
//   final _confirm = TextEditingController();
//   bool _hidePassword = true;
//   bool _accepted = false;
//   bool _showTermsError = false;
//   bool _submitting = false;
//
//   @override
//   void dispose() {
//     _name.dispose();
//     _mobile.dispose();
//     _email.dispose();
//     _password.dispose();
//     _confirm.dispose();
//     super.dispose();
//   }
//
//   Future<void> _createAccount() async {
//     FocusScope.of(context).unfocus();
//     final valid = _formKey.currentState!.validate();
//     if (!_accepted) setState(() => _showTermsError = true);
//     if (!valid || !_accepted) return;
//
//     setState(() => _submitting = true);
//     int resendSeconds;
//     try {
//       resendSeconds =
//           await ref.read(authRepositoryProvider).sendRegisterOtp(_email.text);
//     } on ApiException catch (e) {
//       if (!mounted) return;
//       setState(() => _submitting = false);
//       ScaffoldMessenger.of(context)
//         ..hideCurrentSnackBar()
//         ..showSnackBar(SnackBar(content: Text(e.message)));
//       return;
//     } catch (_) {
//       if (!mounted) return;
//       setState(() => _submitting = false);
//       ScaffoldMessenger.of(context)
//         ..hideCurrentSnackBar()
//         ..showSnackBar(const SnackBar(
//           content: Text(
//               'Could not send the code. Check your connection and try again.'),
//         ));
//       return;
//     }
//     if (!mounted) return;
//     setState(() => _submitting = false);
//     context.push(
//       AppRoutes.verifyEmail,
//       extra: SignUpOtpArgs(
//         fullName: _name.text.trim(),
//         email: _email.text.trim().toLowerCase(),
//         mobile: _mobile.text.trim(),
//         password: _password.text,
//         resendSeconds: resendSeconds,
//       ),
//     );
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
//         child: Center(
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
//             child: ConstrainedBox(
//               constraints: const BoxConstraints(maxWidth: 420),
//               child: Form(
//                 key: _formKey,
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.stretch,
//                   children: [
//                     const Center(child: AppLogo(size: 52, showName: false)),
//                     const SizedBox(height: 16),
//                     Text('Create Account',
//                         textAlign: TextAlign.center,
//                         style: textTheme.headlineSmall),
//                     const SizedBox(height: 4),
//                     Text('One account for buying and selling',
//                         textAlign: TextAlign.center,
//                         style: textTheme.bodySmall),
//                     const SizedBox(height: 24),
//                     AppTextField(
//                       controller: _name,
//                       hint: 'Full name',
//                       prefixIcon: Icons.person_outline_rounded,
//                       textInputAction: TextInputAction.next,
//                       validator: Validators.name,
//                     ),
//                     const SizedBox(height: 14),
//                     AppTextField(
//                       controller: _mobile,
//                       hint: 'Mobile number',
//                       prefixIcon: Icons.phone_iphone_rounded,
//                       keyboardType: TextInputType.phone,
//                       textInputAction: TextInputAction.next,
//                       maxLength: 10,
//                       inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//                       validator: Validators.mobile,
//                     ),
//                     const SizedBox(height: 14),
//                     AppTextField(
//                       controller: _email,
//                       hint: 'Email address',
//                       prefixIcon: Icons.mail_outline_rounded,
//                       keyboardType: TextInputType.emailAddress,
//                       textInputAction: TextInputAction.next,
//                       validator: Validators.email,
//                     ),
//                     const SizedBox(height: 14),
//                     AppTextField(
//                       controller: _password,
//                       hint: 'Password',
//                       prefixIcon: Icons.lock_outline_rounded,
//                       obscureText: _hidePassword,
//                       textInputAction: TextInputAction.next,
//                       validator: Validators.password,
//                       suffix: IconButton(
//                         icon: Icon(
//                           _hidePassword
//                               ? Icons.visibility_off_outlined
//                               : Icons.visibility_outlined,
//                           color: AppColors.textSecondary,
//                         ),
//                         onPressed: () =>
//                             setState(() => _hidePassword = !_hidePassword),
//                       ),
//                     ),
//                     const SizedBox(height: 14),
//                     AppTextField(
//                       controller: _confirm,
//                       hint: 'Confirm password',
//                       prefixIcon: Icons.lock_outline_rounded,
//                       obscureText: _hidePassword,
//                       textInputAction: TextInputAction.done,
//                       validator: (v) =>
//                           v != _password.text ? 'Passwords do not match' : null,
//                     ),
//                     const SizedBox(height: 8),
//                     CheckboxListTile(
//                       contentPadding: EdgeInsets.zero,
//                       controlAffinity: ListTileControlAffinity.leading,
//                       value: _accepted,
//                       onChanged: (v) => setState(() {
//                         _accepted = v ?? false;
//                         _showTermsError = false;
//                       }),
//                       title: const Text(
//                         'I agree to the Terms of Use and Privacy Policy',
//                         style: TextStyle(fontSize: 13),
//                       ),
//                     ),
//                     if (_showTermsError)
//                       const Padding(
//                         padding: EdgeInsets.only(left: 4, bottom: 8),
//                         child: Text('Please accept the terms to continue',
//                             style: TextStyle(
//                                 color: AppColors.error, fontSize: 12)),
//                       ),
//                     const SizedBox(height: 8),
//                     PrimaryButton(
//                         label: 'Sign Up',
//                         isLoading: _submitting,
//                         onPressed: _createAccount),
//                     const SizedBox(height: 14),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Text('Already have an account? ',
//                             style: textTheme.bodySmall),
//                         GestureDetector(
//                           onTap: () => context.pop(),
//                           child: const Text('Login',
//                               style: TextStyle(
//                                   color: AppColors.royalBlue,
//                                   fontWeight: FontWeight.w700)),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:indo_estate/core/widgets/back_navigation_guard.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/network/api_client.dart';
import '../data/auth_repository.dart';
import 'otp_screen.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _mobile = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _hidePassword = true;
  bool _accepted = false;
  bool _showTermsError = false;
  bool _submitting = false;

  @override
  void dispose() {
    _name.dispose();
    _mobile.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _createAccount() async {
    FocusScope.of(context).unfocus();
    final valid = _formKey.currentState!.validate();
    if (!_accepted) setState(() => _showTermsError = true);
    if (!valid || !_accepted) return;

    setState(() => _submitting = true);
    int resendSeconds;
    try {
      resendSeconds =
          await ref.read(authRepositoryProvider).sendRegisterOtp(_email.text);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(
          content: Text(
              'Could not send the code. Check your connection and try again.'),
        ));
      return;
    }
    if (!mounted) return;
    setState(() => _submitting = false);
    context.push(
      AppRoutes.verifyEmail,
      extra: SignUpOtpArgs(
        fullName: _name.text.trim(),
        email: _email.text.trim().toLowerCase(),
        mobile: _mobile.text.trim(),
        password: _password.text,
        resendSeconds: resendSeconds,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return BackNavigationGuard(
      fallbackRoute: AppRoutes.login,
      child: Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go(AppRoutes.login),
          ),
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: AppLogo(size: 52, showName: false)),
                      const SizedBox(height: 16),
                      Text('Create Account',
                          textAlign: TextAlign.center,
                          style: textTheme.headlineSmall),
                      const SizedBox(height: 4),
                      Text('One account for buying and selling',
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall),
                      const SizedBox(height: 24),
                      AppTextField(
                        controller: _name,
                        hint: 'Full name',
                        prefixIcon: Icons.person_outline_rounded,
                        textInputAction: TextInputAction.next,
                        validator: Validators.name,
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _mobile,
                        hint: 'Mobile number',
                        prefixIcon: Icons.phone_iphone_rounded,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        maxLength: 10,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        validator: Validators.mobile,
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _email,
                        hint: 'Email address',
                        prefixIcon: Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: Validators.email,
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _password,
                        hint: 'Password',
                        prefixIcon: Icons.lock_outline_rounded,
                        obscureText: _hidePassword,
                        textInputAction: TextInputAction.next,
                        validator: Validators.password,
                        suffix: IconButton(
                          icon: Icon(
                            _hidePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: AppColors.textSecondary,
                          ),
                          onPressed: () =>
                              setState(() => _hidePassword = !_hidePassword),
                        ),
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _confirm,
                        hint: 'Confirm password',
                        prefixIcon: Icons.lock_outline_rounded,
                        obscureText: _hidePassword,
                        textInputAction: TextInputAction.done,
                        validator: (v) => v != _password.text
                            ? 'Passwords do not match'
                            : null,
                      ),
                      const SizedBox(height: 8),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        value: _accepted,
                        onChanged: (v) => setState(() {
                          _accepted = v ?? false;
                          _showTermsError = false;
                        }),
                        title: const Text(
                          'I agree to the Terms of Use and Privacy Policy',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                      if (_showTermsError)
                        const Padding(
                          padding: EdgeInsets.only(left: 4, bottom: 8),
                          child: Text('Please accept the terms to continue',
                              style: TextStyle(
                                  color: AppColors.error, fontSize: 12)),
                        ),
                      const SizedBox(height: 8),
                      PrimaryButton(
                          label: 'Sign Up',
                          isLoading: _submitting,
                          onPressed: _createAccount),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Already have an account? ',
                              style: textTheme.bodySmall),
                          GestureDetector(
                            onTap: () => context.canPop()
                                ? context.pop()
                                : context.go(AppRoutes.login),
                            child: const Text('Login',
                                style: TextStyle(
                                    color: AppColors.royalBlue,
                                    fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
