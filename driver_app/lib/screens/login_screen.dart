import 'package:material_ui/material_ui.dart';
import '../widgets/kdt_logo.dart';
import '../services/auth_service.dart';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../widgets/google_button_stub.dart'
    if (dart.library.js_interop) '../widgets/google_button_web.dart';

class LoginScreen extends StatefulWidget {
  final ValueChanged<Account> onLogin;
  const LoginScreen({super.key, required this.onLogin});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController(),
      password = TextEditingController(),
      name = TextEditingController();
  final form = GlobalKey<FormState>();
  bool register = false, busy = false;
  String? error;
  bool googleReady = false;

  StreamSubscription<GoogleSignInAuthenticationEvent>? googleSubscription;

  @override
  void initState() {
    super.initState();

    if (kIsWeb) {
      setupGoogle();
    }
  }

  Future<void> setupGoogle() async {
    try {
      await AuthService.initializeGoogle();

      if (!mounted) return;

      googleSubscription = AuthService.google.authenticationEvents.listen(
        (event) {
          if (event is GoogleSignInAuthenticationEventSignIn) {
            handleGoogleLogin(event.user);
          }
        },
        onError: (Object e) {
          if (mounted) {
            setState(() {
              error = 'Google authentication failed';
            });
          }
        },
      );

      setState(() {
        googleReady = true;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          error = 'Google Sign-In initialization failed';
        });
      }
    }
  }

  @override
  void dispose() {
    googleSubscription?.cancel();

    email.dispose();
    password.dispose();
    name.dispose();

    super.dispose();
  }

  Future<void> handleGoogleLogin(GoogleSignInAccount user) async {
    if (!mounted || busy) return;

    setState(() {
      busy = true;
      error = null;
    });

    try {
      final idToken = user.authentication.idToken;

      if (idToken == null) {
        throw const AuthFailure(
          'Google ID token is missing',
        );
      }

      final account = await AuthService.signInWithGoogle(idToken);

      if (mounted) {
        widget.onLogin(account);
      }
    } on AuthFailure catch (e) {
      if (mounted) {
        setState(() => error = e.message);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          error = 'Google login connection failed';
        });
      }
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final account = await AuthService.signIn(email.text.trim(), password.text,
          name: register ? name.text.trim() : null);
      if (mounted) widget.onLogin(account);
    } on AuthFailure catch (e) {
      if (mounted) setState(() => error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => error = 'Connection or session storage failed');
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      drawer: const KdtDrawer(),
      appBar: AppBar(
          backgroundColor: const Color(0xFF800020),
          foregroundColor: Colors.white,
          title: const KdtLogo(color: Colors.white)),
      body: Center(
          child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Form(
                      key: form,
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            LText(
                                register
                                    ? 'Create your account'
                                    : 'Welcome back',
                                style:
                                    Theme.of(context).textTheme.headlineMedium),
                            const SizedBox(height: 24),
                            if (register) ...[
                              TextFormField(
                                  controller: name,
                                  enabled: !busy,
                                  maxLength: 100,
                                  decoration: InputDecoration(
                                      labelText: tr(context, 'Full name')),
                                  validator: (v) =>
                                      v == null || v.trim().isEmpty
                                          ? tr(context, 'Enter your name')
                                          : null),
                              const SizedBox(height: 12)
                            ],
                            TextFormField(
                                controller: email,
                                enabled: !busy,
                                keyboardType: TextInputType.emailAddress,
                                maxLength: 254,
                                decoration: InputDecoration(
                                    labelText: tr(context, 'Email address')),
                                validator: (v) => v == null ||
                                        !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                            .hasMatch(v.trim())
                                    ? tr(context, 'Enter a valid email')
                                    : null),
                            TextFormField(
                                controller: password,
                                enabled: !busy,
                                obscureText: true,
                                maxLength: 128,
                                decoration: InputDecoration(
                                    labelText: tr(context, 'Password')),
                                validator: (v) => v == null ||
                                        v.isEmpty ||
                                        (register && v.length < 12)
                                    ? tr(context,
                                        'Enter a valid password (12 characters for registration)')
                                    : null),
                            if (error != null)
                              LText(error!,
                                  style: TextStyle(
                                      color:
                                          Theme.of(context).colorScheme.error)),
                            const SizedBox(height: 16),
                            FilledButton(
                                onPressed: busy ? null : submit,
                                child: busy
                                    ? const CircularProgressIndicator()
                                    : LText(register ? 'Register' : 'Sign in')),
                            if (kIsWeb && googleReady) ...[
                              const SizedBox(height: 20),
                              const Row(
                                children: [
                                  Expanded(child: Divider()),
                                  Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 12),
                                    child: LText('OR'),
                                  ),
                                  Expanded(child: Divider()),
                                ],
                              ),
                              const SizedBox(height: 20),
                              if (!busy)
                                Center(
                                  child: renderGoogleButton(),
                                ),
                              const SizedBox(height: 12),
                            ],
                            TextButton(
                              onPressed: busy
                                  ? null
                                  : () => setState(() {
                                        register = !register;
                                        error = null;
                                      }),
                              child: LText(
                                register
                                    ? 'Already registered? Sign in'
                                    : 'Create an account',
                              ),
                            ),
                          ]))))));
}
