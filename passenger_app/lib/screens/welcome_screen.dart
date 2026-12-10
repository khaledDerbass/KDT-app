import 'package:material_ui/material_ui.dart';
import 'login_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: const Color(0xFF500014),
      body: SafeArea(
          child: Center(
              child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.local_taxi,
                            color: Colors.white, size: 80),
                        const Text('KDT',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 64,
                                fontWeight: FontWeight.bold)),
                        const Text('Your ride. Your Jordan.',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 20)),
                        const SizedBox(height: 40),
                        FilledButton(
                            onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const LoginScreen())),
                            child: const Text('Get started')),
                      ])))));
}
