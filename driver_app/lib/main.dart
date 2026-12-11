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
                home: const Dashboard(),
              )));
}
