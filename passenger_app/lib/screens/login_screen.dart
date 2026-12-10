import 'package:material_ui/material_ui.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final phone = TextEditingController();
  final name = TextEditingController();
  final form = GlobalKey<FormState>();
  bool register = false;
  @override
  void dispose() {
    phone.dispose();
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('KDT')),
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
                            Text(
                                register
                                    ? 'Create your account'
                                    : 'Welcome back',
                                style:
                                    Theme.of(context).textTheme.headlineMedium),
                            const SizedBox(height: 12),
                            const Text(
                                'Demo access — no SMS or account is created.'),
                            const SizedBox(height: 24),
                            if (register) ...[
                              TextFormField(
                                  controller: name,
                                  decoration: const InputDecoration(
                                      labelText: 'Full name'),
                                  validator: (v) =>
                                      v == null || v.trim().isEmpty
                                          ? 'Enter your name'
                                          : null),
                              const SizedBox(height: 16)
                            ],
                            TextFormField(
                                controller: phone,
                                keyboardType: TextInputType.phone,
                                decoration: const InputDecoration(
                                    labelText: 'Phone number',
                                    prefixText: '+962 '),
                                validator: (v) => RegExp(r'^7[0-9]{8}$')
                                        .hasMatch(v?.trim() ?? '')
                                    ? null
                                    : 'Enter 9 digits starting with 7'),
                            const SizedBox(height: 24),
                            FilledButton(
                                onPressed: () {
                                  if (form.currentState!.validate()) {
                                    Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) => HomeScreen(
                                                name: register
                                                    ? name.text.trim()
                                                    : 'Passenger',
                                                phone:
                                                    '+962${phone.text.trim()}')));
                                  }
                                },
                                child: const Text('Continue in demo')),
                            TextButton(
                                onPressed: () =>
                                    setState(() => register = !register),
                                child: Text(register
                                    ? 'Already registered? Sign in'
                                    : 'Create an account')),
                          ]))))));
}
