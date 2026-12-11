import 'package:flutter_localizations/flutter_localizations.dart' as loc;
import 'package:material_ui/material_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'core/theme.dart';
import 'screens/welcome_screen.dart';
import 'widgets/kdt_logo.dart';

class JordanRideApp extends StatefulWidget {
  const JordanRideApp({super.key});
  @override
  State<JordanRideApp> createState() => _JordanRideAppState();
}

class _JordanRideAppState extends State<JordanRideApp> {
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
                title: arabic == 'ar' ? 'كدت' : 'KDT',
                debugShowCheckedModeBanner: false,
                locale: Locale(arabic),
                supportedLocales: const [
                  Locale('en'),
                  Locale('ar'),
                  Locale('de')
                ],
                localizationsDelegates:
                    loc.GlobalMaterialLocalizations.delegates,
                theme: buildKdtTheme(),
                home: const WelcomeScreen(),
              )));
}
