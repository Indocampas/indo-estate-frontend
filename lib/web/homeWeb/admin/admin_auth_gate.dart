//
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../../../features/authentication/data/auth_repository.dart';
// import '../../../core/network/api_client.dart';
//
// import 'data/admin_api_repository.dart';
// import 'admin_shell.dart';
// import 'widgets/admin_widgets.dart';
//
// class AdminAuthGate extends ConsumerStatefulWidget {
//   const AdminAuthGate({super.key});
//
//   @override
//   ConsumerState<AdminAuthGate> createState() => _AdminAuthGateState();
// }
//
// class _AdminAuthGateState extends ConsumerState<AdminAuthGate> {
//   static const String _sessionKey = 'demo_admin_signed_in';
//
//   bool? _signedIn;
//
//   @override
//   void initState() {
//     super.initState();
//     _checkExistingSession();
//   }
//
//   Future<void> _checkExistingSession() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//
//       final wasSignedIn = prefs.getBool(_sessionKey) ?? false;
//
//       if (!wasSignedIn) {
//         if (mounted) {
//           setState(() => _signedIn = false);
//         }
//         return;
//       }
//
//       await ref.read(adminApiRepositoryProvider).summary();
//
//       if (mounted) {
//         setState(() => _signedIn = true);
//       }
//     } catch (e) {
//       await _clearAdminSession();
//
//       if (mounted) {
//         setState(() => _signedIn = false);
//       }
//     }
//   }
//
//   Future<void> _login(
//     String email,
//     String password,
//   ) async {
//     try {
//       final user = await ref.read(authRepositoryProvider).login(
//             email: email.trim(),
//             password: password,
//           );
//
//       if (user.role.trim().toUpperCase() != 'ADMIN') {
//         await _clearAdminSession();
//
//         throw ApiException(
//           'This account does not have administrator access.',
//         );
//       }
//
//       await ref.read(adminApiRepositoryProvider).summary();
//
//       final prefs = await SharedPreferences.getInstance();
//
//       await prefs.setBool(_sessionKey, true);
//
//       if (mounted) {
//         setState(() => _signedIn = true);
//       }
//     } catch (e) {
//       await _clearAdminSession();
//       rethrow;
//     }
//   }
//
//   Future<void> _logout() async {
//     await _clearAdminSession();
//
//     if (mounted) {
//       setState(() => _signedIn = false);
//     }
//   }
//
//   Future<void> _clearAdminSession() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//
//       await prefs.setBool(_sessionKey, false);
//
//       await AuthSessionStore.clear();
//     } catch (e) {
//       debugPrint('Admin session cleanup error: $e');
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (_signedIn == null) {
//       return const Scaffold(
//         body: Center(
//           child: CircularProgressIndicator(),
//         ),
//       );
//     }
//
//     if (_signedIn == true) {
//       return AdminShell(
//         onLogout: _logout,
//       );
//     }
//
//     return _AdminLoginScreen(
//       onLogin: _login,
//     );
//   }
// }
//
// class _AdminLoginScreen extends StatefulWidget {
//   const _AdminLoginScreen({
//     required this.onLogin,
//   });
//
//   final Future<void> Function(
//     String email,
//     String password,
//   ) onLogin;
//
//   @override
//   State<_AdminLoginScreen> createState() => _AdminLoginScreenState();
// }
//
// class _AdminLoginScreenState extends State<_AdminLoginScreen> {
//   final _email = TextEditingController();
//   final _password = TextEditingController();
//
//   bool _loading = false;
//   bool _obscure = true;
//
//   String? _error;
//
//   @override
//   void dispose() {
//     _email.dispose();
//     _password.dispose();
//     super.dispose();
//   }
//
//   Future<void> _submit() async {
//     final email = _email.text.trim();
//     final password = _password.text;
//
//     if (email.isEmpty || password.isEmpty) {
//       setState(() {
//         _error = 'Enter your administrator email and password.';
//       });
//       return;
//     }
//
//     setState(() {
//       _loading = true;
//       _error = null;
//     });
//
//     try {
//       await widget.onLogin(email, password);
//     } on ApiException catch (e) {
//       if (mounted) {
//         setState(() {
//           _error = e.message;
//         });
//       }
//     } catch (e) {
//       debugPrint('Admin login error: $e');
//
//       if (mounted) {
//         setState(() {
//           _error = 'Unable to sign in. Please check your backend connection.';
//         });
//       }
//     } finally {
//       if (mounted) {
//         setState(() {
//           _loading = false;
//         });
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: adminBg,
//       body: Center(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(22),
//           child: ConstrainedBox(
//             constraints: const BoxConstraints(
//               maxWidth: 440,
//             ),
//             child: Card(
//               child: Padding(
//                 padding: const EdgeInsets.all(30),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.stretch,
//                   children: [
//                     const CircleAvatar(
//                       radius: 30,
//                       backgroundColor: adminNavy,
//                       child: Icon(
//                         Icons.home_work_rounded,
//                         color: Colors.white,
//                         size: 30,
//                       ),
//                     ),
//                     const SizedBox(height: 18),
//                     const Text(
//                       'INDO CAMPAS',
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         fontWeight: FontWeight.w900,
//                         letterSpacing: 1.2,
//                         color: adminNavy,
//                         fontSize: 19,
//                       ),
//                     ),
//                     const SizedBox(height: 5),
//                     const Text(
//                       'ADMINISTRATOR SIGN IN',
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         color: adminStone,
//                         fontSize: 11,
//                         letterSpacing: 1,
//                       ),
//                     ),
//                     const SizedBox(height: 28),
//                     TextField(
//                       controller: _email,
//                       enabled: !_loading,
//                       keyboardType: TextInputType.emailAddress,
//                       textInputAction: TextInputAction.next,
//                       decoration: const InputDecoration(
//                         labelText: 'Admin email',
//                         prefixIcon: Icon(
//                           Icons.email_outlined,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 14),
//                     TextField(
//                       controller: _password,
//                       enabled: !_loading,
//                       obscureText: _obscure,
//                       textInputAction: TextInputAction.done,
//                       onSubmitted: (_) {
//                         if (!_loading) {
//                           _submit();
//                         }
//                       },
//                       decoration: InputDecoration(
//                         labelText: 'Password',
//                         prefixIcon: const Icon(
//                           Icons.lock_outline,
//                         ),
//                         suffixIcon: IconButton(
//                           onPressed: _loading
//                               ? null
//                               : () {
//                                   setState(() {
//                                     _obscure = !_obscure;
//                                   });
//                                 },
//                           icon: Icon(
//                             _obscure
//                                 ? Icons.visibility_outlined
//                                 : Icons.visibility_off_outlined,
//                           ),
//                         ),
//                       ),
//                     ),
//                     if (_error != null) ...[
//                       const SizedBox(height: 14),
//                       Text(
//                         _error!,
//                         textAlign: TextAlign.center,
//                         style: const TextStyle(
//                           color: Colors.red,
//                           fontSize: 12,
//                         ),
//                       ),
//                     ],
//                     const SizedBox(height: 22),
//                     SizedBox(
//                       height: 48,
//                       child: FilledButton(
//                         onPressed: _loading ? null : _submit,
//                         child: _loading
//                             ? const SizedBox(
//                                 width: 20,
//                                 height: 20,
//                                 child: CircularProgressIndicator(
//                                   strokeWidth: 2,
//                                   color: Colors.white,
//                                 ),
//                               )
//                             : const Text(
//                                 'Sign in to Admin Dashboard',
//                               ),
//                       ),
//                     ),
//                     const SizedBox(height: 18),
//                     const Text(
//                       'Sign in with the administrator account '
//                       'configured on the backend server.',
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         fontSize: 11,
//                         color: adminStone,
//                       ),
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
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../features/authentication/data/auth_repository.dart';
import '../../../core/network/api_client.dart';
import '../../../core/push/push_manager.dart';

import 'data/admin_api_repository.dart';
import 'admin_shell.dart';
import 'widgets/admin_widgets.dart';

class AdminAuthGate extends ConsumerStatefulWidget {
  const AdminAuthGate({super.key});

  @override
  ConsumerState<AdminAuthGate> createState() => _AdminAuthGateState();
}

class _AdminAuthGateState extends ConsumerState<AdminAuthGate> {
  static const String _sessionKey = 'demo_admin_signed_in';

  bool? _signedIn;

  @override
  void initState() {
    super.initState();
    _checkExistingSession();
  }

  Future<void> _checkExistingSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final wasSignedIn = prefs.getBool(_sessionKey) ?? false;

      if (!wasSignedIn) {
        if (mounted) {
          setState(() => _signedIn = false);
        }
        return;
      }

      await ref.read(adminApiRepositoryProvider).summary();
      ref.read(pushManagerProvider).start();

      if (mounted) {
        setState(() => _signedIn = true);
      }
    } catch (e) {
      await _clearAdminSession();

      if (mounted) {
        setState(() => _signedIn = false);
      }
    }
  }

  Future<void> _login(
    String email,
    String password,
  ) async {
    try {
      final user = await ref.read(authRepositoryProvider).login(
            email: email.trim(),
            password: password,
          );

      if (user.role.trim().toUpperCase() != 'ADMIN') {
        await _clearAdminSession();

        throw ApiException(
          'This account does not have administrator access.',
        );
      }

      await ref.read(adminApiRepositoryProvider).summary();

      final prefs = await SharedPreferences.getInstance();

      await prefs.setBool(_sessionKey, true);
      ref.read(pushManagerProvider).start();

      if (mounted) {
        setState(() => _signedIn = true);
      }
    } catch (e) {
      await _clearAdminSession();
      rethrow;
    }
  }

  Future<void> _logout() async {
    await ref.read(pushManagerProvider).stop();
    await _clearAdminSession();

    if (mounted) {
      setState(() => _signedIn = false);
    }
  }

  Future<void> _clearAdminSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setBool(_sessionKey, false);

      await AuthSessionStore.clear();
    } catch (e) {
      debugPrint('Admin session cleanup error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_signedIn == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_signedIn == true) {
      return AdminShell(
        onLogout: _logout,
      );
    }

    return _AdminLoginScreen(
      onLogin: _login,
    );
  }
}

class _AdminLoginScreen extends StatefulWidget {
  const _AdminLoginScreen({
    required this.onLogin,
  });

  final Future<void> Function(
    String email,
    String password,
  ) onLogin;

  @override
  State<_AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<_AdminLoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _loading = false;
  bool _obscure = true;

  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    final password = _password.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _error = 'Enter your administrator email and password.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await widget.onLogin(email, password);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
        });
      }
    } catch (e) {
      debugPrint('Admin login error: $e');

      if (mounted) {
        setState(() {
          _error = 'Unable to sign in. Please check your backend connection.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: adminBg,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 440,
            ),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const CircleAvatar(
                      radius: 30,
                      backgroundColor: adminNavy,
                      child: Icon(
                        Icons.home_work_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'INDO CAMPAS',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                        color: adminNavy,
                        fontSize: 19,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'ADMINISTRATOR SIGN IN',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: adminStone,
                        fontSize: 11,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 28),
                    TextField(
                      controller: _email,
                      enabled: !_loading,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Admin email',
                        prefixIcon: Icon(
                          Icons.email_outlined,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _password,
                      enabled: !_loading,
                      obscureText: _obscure,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) {
                        if (!_loading) {
                          _submit();
                        }
                      },
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(
                          Icons.lock_outline,
                        ),
                        suffixIcon: IconButton(
                          onPressed: _loading
                              ? null
                              : () {
                                  setState(() {
                                    _obscure = !_obscure;
                                  });
                                },
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    SizedBox(
                      height: 48,
                      child: FilledButton(
                        onPressed: _loading ? null : _submit,
                        child: _loading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Sign in to Admin Dashboard',
                              ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Sign in with the administrator account '
                      'configured on the backend server.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        color: adminStone,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
