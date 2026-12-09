import 'package:material_ui/material_ui.dart';
import 'screens/dashboard.dart';

void main() => runApp(const KdtDriverApp());

class KdtDriverApp extends StatelessWidget {
  const KdtDriverApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'KDT Driver',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF800020),
                primary: const Color(0xFF800020)),
            appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFF800020),
                foregroundColor: Colors.white),
            inputDecorationTheme:
                const InputDecorationTheme(border: OutlineInputBorder())),
        home: const Dashboard(),
      );
}
