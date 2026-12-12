import '../services/auth_service.dart';
import '../widgets/kdt_logo.dart';
import 'package:material_ui/material_ui.dart';
import 'login_screen.dart';

class WelcomeScreen extends StatelessWidget {
  final ValueChanged<Account> onLogin;
  const WelcomeScreen({super.key, required this.onLogin});
  @override
  Widget build(BuildContext context) => Scaffold(
      drawer: const KdtDrawer(),
      backgroundColor: const Color(0xFF500014),
      appBar: AppBar(title: const KdtLogo(color: Colors.white)),
      body: SafeArea(
          child: Center(
              child: SingleChildScrollView(
                  child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset('assets/branding/app_icon.png',
                                width: 112,
                                height: 112,
                                errorBuilder: (context, error, stack) =>
                                    const LText('KDT / كدت',
                                        style: TextStyle(color: Colors.white))),
                            const SizedBox(height: 16),
                            const KdtLogo(size: 64, color: Colors.white),
                            const KdtLanguageButton(color: Colors.white),
                            const LText('Your ride. Your Jordan.',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 20)),
                            const SizedBox(height: 40),
                            FilledButton(
                                onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) =>
                                            LoginScreen(onLogin: (account) {
                                              Navigator.of(context).pop();
                                              onLogin(account);
                                            }))),
                                child: const LText('Get started')),
                          ]))))));
}
