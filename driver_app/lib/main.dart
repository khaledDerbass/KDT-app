import 'services/auth_service.dart';
import 'screens/login_screen.dart';
// ignore: unused_import
import 'package:flutter_localizations/flutter_localizations.dart' as loc;
import 'package:material_ui/material_ui.dart';
import 'screens/dashboard.dart';
import 'widgets/kdt_logo.dart';

void main() => runApp(const KdtDriverApp());

class KdtDriverApp extends StatefulWidget {
  const KdtDriverApp({super.key});
  @override
  State<KdtDriverApp> createState() => _KdtDriverAppState();
}

class _KdtDriverAppState extends State<KdtDriverApp> {
  final language = ValueNotifier<String>('en');
  @override
  void dispose() {
    language.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => KdtBrandLanguage(
      language: language,
      child: ValueListenableBuilder<String>(
          valueListenable: language,
          builder: (context, arabic, child) => MaterialApp(
                title: arabic == 'ar' ? 'كدت' : 'KDT Driver',
                debugShowCheckedModeBanner: false,
                locale: Locale(arabic),
                supportedLocales: const [
                  Locale('en'),
                  Locale('ar'),
                  Locale('de')
                ],
                localizationsDelegates: GlobalMaterialLocalizations.delegates,
                theme: ThemeData(
                    useMaterial3: true,
                    colorScheme: ColorScheme.fromSeed(
                        seedColor: const Color(0xFF800020),
                        primary: const Color(0xFF800020)),
                    appBarTheme: const AppBarTheme(
                        backgroundColor: Color(0xFF800020),
                        foregroundColor: Colors.white),
                    inputDecorationTheme: const InputDecorationTheme(
                        border: OutlineInputBorder())),
                home: const SessionGate(),
              )));
}

class SessionGate extends StatefulWidget {
  const SessionGate({super.key});
  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  Account? account;
  bool loading = true;
  bool failed = false;
  @override
  void initState() {
    super.initState();
    restore();
  }

  Future<void> restore() async {
    setState(() {
      loading = true;
      failed = false;
    });
    try {
      final result = await AuthService.restore();
      if (mounted) setState(() => account = result);
    } catch (_) {
      if (mounted) setState(() => failed = true);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> logout() async {
    try {
      await AuthService.logout();
      if (mounted) setState(() => account = null);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: LText('Connection or session storage failed')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (failed) {
      return Scaffold(
          body: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
        const LText('Connection or session storage failed'),
        FilledButton(onPressed: restore, child: const LText('Retry')),
        TextButton(
            onPressed: () async {
              await logout();
              if (mounted && AuthService.token == null) restore();
            },
            child: const LText('Sign out'))
      ])));
    }
    final current = account;
    if (current == null) {
      return LoginScreen(onLogin: (value) => setState(() => account = value));
    }
    return Dashboard(onLogout: logout, accountName: current.name);
  }
}
