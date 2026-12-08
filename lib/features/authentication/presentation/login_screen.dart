// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
//
// import '../../../app/constants/app_strings.dart';
// import '../../../app/router/app_router.dart';
// import '../../../app/theme/app_colors.dart';
// import '../../../core/auth/auth_provider.dart';
// import '../../../core/utils/app_session_store.dart';
// import '../../../core/utils/validators.dart';
// import '../../../core/widgets/app_logo.dart';
// import '../../../core/widgets/app_text_field.dart';
// import '../../../core/widgets/primary_button.dart';
// import '../../../core/network/api_client.dart';
// import '../data/auth_repository.dart';
//
// class LoginScreen extends ConsumerStatefulWidget {
//   const LoginScreen({super.key});
//
//   @override
//   ConsumerState<LoginScreen> createState() => _LoginScreenState();
// }
//
// class _LoginScreenState extends ConsumerState<LoginScreen> {
//   final _emailForm = GlobalKey<FormState>();
//   final _email = TextEditingController();
//   final _password = TextEditingController();
//
//   bool _hidePassword = true;
//   bool _loading = false;
//   String? _emailError;
//
//   @override
//   void dispose() {
//     _email.dispose();
//     _password.dispose();
//     super.dispose();
//   }
//
//   Future<void> _loginWithEmail() async {
//     FocusScope.of(context).unfocus();
//     setState(() => _emailError = null);
//
//     if (!_emailForm.currentState!.validate()) return;
//
//     setState(() => _loading = true);
//
//     final AuthUser user;
//
//     try {
//       user = await ref.read(authRepositoryProvider).login(
//         email: _email.text,
//         password: _password.text,
//       );
//     } on ApiException catch (e) {
//       if (!mounted) return;
//       setState(() {
//         _loading = false;
//         _emailError = e.message;
//       });
//       return;
//     } catch (_) {
//       if (!mounted) return;
//       setState(() {
//         _loading = false;
//         _emailError = 'Sign-in failed. Please try again.';
//       });
//       return;
//     }
//
//     if (!mounted) return;
//
//     ref.read(authProvider.notifier).signIn(
//       mobile: user.mobile,
//       name: user.fullName,
//       email: user.email,
//       role: user.role,
//     );
//
//     await AppSessionStore.saveUser(
//       mobile: user.mobile,
//       name: user.fullName,
//       email: user.email,
//       role: user.role,
//     );
//
//     if (!mounted) return;
//
//     setState(() => _loading = false);
//     context.go(AppRoutes.roleSelection);
//   }
//
//   Future<void> _continueAsGuest() async {
//     final action = await showDialog<String>(
//       context: context,
//       barrierDismissible: false,
//       builder: (dialogContext) => AlertDialog(
//         title: const Text('Continue as Guest?'),
//         content: const Text(
//           'You can browse properties and view their details '
//               'in Guest Mode.\n\n'
//               'To book properties, add favourites, or send enquiries, '
//               'you must sign in.',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(dialogContext, 'signin'),
//             child: const Text('Sign In'),
//           ),
//           FilledButton(
//             onPressed: () => Navigator.pop(dialogContext, 'guest'),
//             child: const Text('Continue'),
//           ),
//         ],
//       ),
//     );
//
//     if (!mounted) return;
//
//     if (action == 'signin') {
//       context.go(AppRoutes.login);
//     } else if (action == 'guest') {
//       ref.read(authProvider.notifier).continueAsGuest();
//       context.go(AppRoutes.buyerHome);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final textTheme = Theme.of(context).textTheme;
//
//     return Scaffold(
//       backgroundColor: AppColors.surface,
//       body: SafeArea(
//         child: Center(
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
//             child: ConstrainedBox(
//               constraints: const BoxConstraints(maxWidth: 420),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.stretch,
//                 children: [
//                   const Center(child: AppLogo(size: 64)),
//                   const SizedBox(height: 26),
//                   Text(
//                     AppStrings.welcomeBack,
//                     textAlign: TextAlign.center,
//                     style: textTheme.headlineSmall,
//                   ),
//                   const SizedBox(height: 4),
//                   const Text(
//                     'Sign in securely using your email address and password',
//                     textAlign: TextAlign.center,
//                     style: TextStyle(fontSize: 13),
//                   ),
//                   const SizedBox(height: 22),
//                   _buildEmail(),
//                   const SizedBox(height: 18),
//                   OutlinedButton.icon(
//                     onPressed: _loading ? null : _continueAsGuest,
//                     icon: const Icon(Icons.visibility_outlined),
//                     label: const Text('Continue as Guest'),
//                     style: OutlinedButton.styleFrom(
//                       foregroundColor: AppColors.royalBlue,
//                       minimumSize: const Size(double.infinity, 50),
//                       side: const BorderSide(
//                         color: AppColors.royalBlue,
//                       ),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 18),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Text(
//                         AppStrings.newUser,
//                         style: textTheme.bodyMedium,
//                       ),
//                       GestureDetector(
//                         onTap: () => context.push(AppRoutes.signUp),
//                         child: const Text(
//                           AppStrings.signUp,
//                           style: TextStyle(
//                             color: AppColors.royalBlue,
//                             fontWeight: FontWeight.w800,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildEmail() {
//     return Form(
//       key: _emailForm,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.stretch,
//         children: [
//           AppTextField(
//             controller: _email,
//             hint: AppStrings.email,
//             prefixIcon: Icons.mail_outline_rounded,
//             keyboardType: TextInputType.emailAddress,
//             textInputAction: TextInputAction.next,
//             validator: Validators.email,
//           ),
//           const SizedBox(height: 14),
//           AppTextField(
//             controller: _password,
//             hint: AppStrings.password,
//             prefixIcon: Icons.lock_outline_rounded,
//             obscureText: _hidePassword,
//             textInputAction: TextInputAction.done,
//             validator: Validators.password,
//             onSubmitted: (_) => _loginWithEmail(),
//             suffix: IconButton(
//               icon: Icon(
//                 _hidePassword
//                     ? Icons.visibility_off_outlined
//                     : Icons.visibility_outlined,
//                 color: AppColors.textSecondary,
//               ),
//               onPressed: () {
//                 setState(() {
//                   _hidePassword = !_hidePassword;
//                 });
//               },
//             ),
//           ),
//           Align(
//             alignment: Alignment.centerRight,
//             child: TextButton(
//               onPressed:
//               _loading ? null : () => context.push(AppRoutes.forgotPassword),
//               child: const Text(AppStrings.forgotPassword),
//             ),
//           ),
//           if (_emailError != null)
//             Padding(
//               padding: const EdgeInsets.only(bottom: 10),
//               child: Text(
//                 _emailError!,
//                 style: const TextStyle(
//                   color: AppColors.error,
//                   fontSize: 12.5,
//                 ),
//               ),
//             ),
//           const SizedBox(height: 10),
//           PrimaryButton(
//             label: AppStrings.login,
//             isLoading: _loading,
//             onPressed: _loginWithEmail,
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:indo_estate/core/widgets/back_navigation_guard.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/app_strings.dart';
import '../../../app/router/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/utils/app_session_store.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/network/api_client.dart';
import '../data/auth_repository.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailForm = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _hidePassword = true;
  bool _loading = false;
  String? _emailError;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _loginWithEmail() async {
    FocusScope.of(context).unfocus();
    setState(() => _emailError = null);

    if (!_emailForm.currentState!.validate()) return;

    setState(() => _loading = true);

    final AuthUser user;

    try {
      user = await ref.read(authRepositoryProvider).login(
            email: _email.text,
            password: _password.text,
          );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _emailError = e.message;
      });
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _emailError = 'Sign-in failed. Please try again.';
      });
      return;
    }

    if (!mounted) return;

    ref.read(authProvider.notifier).signIn(
          mobile: user.mobile,
          name: user.fullName,
          email: user.email,
          role: user.role,
        );

    await AppSessionStore.saveUser(
      mobile: user.mobile,
      name: user.fullName,
      email: user.email,
      role: user.role,
    );

    if (!mounted) return;

    setState(() => _loading = false);
    context.go(AppRoutes.roleSelection);
  }

  Future<void> _continueAsGuest() async {
    final action = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Continue as Guest?'),
        content: const Text(
          'You can browse properties and view their details '
          'in Guest Mode.\n\n'
          'To book properties, add favourites, or send enquiries, '
          'you must sign in.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, 'signin'),
            child: const Text('Sign In'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, 'guest'),
            child: const Text('Continue'),
          ),
        ],
      ),
    );

    if (!mounted) return;

    if (action == 'signin') {
      context.go(AppRoutes.login);
    } else if (action == 'guest') {
      ref.read(authProvider.notifier).continueAsGuest();
      context.go(AppRoutes.buyerHome);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return BackNavigationGuard(
        child: Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: AppLogo(size: 64)),
                  const SizedBox(height: 26),
                  Text(
                    AppStrings.welcomeBack,
                    textAlign: TextAlign.center,
                    style: textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Sign in securely using your email address and password',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 22),
                  _buildEmail(),
                  const SizedBox(height: 18),
                  OutlinedButton.icon(
                    onPressed: _loading ? null : _continueAsGuest,
                    icon: const Icon(Icons.visibility_outlined),
                    label: const Text('Continue as Guest'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.royalBlue,
                      minimumSize: const Size(double.infinity, 50),
                      side: const BorderSide(
                        color: AppColors.royalBlue,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        AppStrings.newUser,
                        style: textTheme.bodyMedium,
                      ),
                      GestureDetector(
                        onTap: () => context.push(AppRoutes.signUp),
                        child: const Text(
                          AppStrings.signUp,
                          style: TextStyle(
                            color: AppColors.royalBlue,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ));
  }

  Widget _buildEmail() {
    return Form(
      key: _emailForm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: _email,
            hint: AppStrings.email,
            prefixIcon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: Validators.email,
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _password,
            hint: AppStrings.password,
            prefixIcon: Icons.lock_outline_rounded,
            obscureText: _hidePassword,
            textInputAction: TextInputAction.done,
            validator: Validators.password,
            onSubmitted: (_) => _loginWithEmail(),
            suffix: IconButton(
              icon: Icon(
                _hidePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.textSecondary,
              ),
              onPressed: () {
                setState(() {
                  _hidePassword = !_hidePassword;
                });
              },
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _loading
                  ? null
                  : () => context.push(AppRoutes.forgotPassword),
              child: const Text(AppStrings.forgotPassword),
            ),
          ),
          if (_emailError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                _emailError!,
                style: const TextStyle(
                  color: AppColors.error,
                  fontSize: 12.5,
                ),
              ),
            ),
          const SizedBox(height: 10),
          PrimaryButton(
            label: AppStrings.login,
            isLoading: _loading,
            onPressed: _loginWithEmail,
          ),
        ],
      ),
    );
  }
}
