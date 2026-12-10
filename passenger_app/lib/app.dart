import 'package:material_ui/material_ui.dart';
import 'core/theme.dart';
import 'screens/welcome_screen.dart';

class JordanRideApp extends StatelessWidget {
  const JordanRideApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'KDT',
        debugShowCheckedModeBanner: false,
        theme: buildKdtTheme(),
        home: const WelcomeScreen(),
      );
}
