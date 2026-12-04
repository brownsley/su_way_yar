import 'package:material_ui/material_ui.dart';
import 'package:su_way_yar/screen/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SuWayYarApp());
}

class SuWayYarApp extends StatelessWidget {
  const SuWayYarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'စုဝေးရာ (Su Way Yar)',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.teal,
        scaffoldBackgroundColor: const Color(0xFF0B1120),
      ),
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: mediaQuery.textScaler.clamp(
              minScaleFactor: 0.85,
              maxScaleFactor: 1.2,
            ),
          ),
          child: ColoredBox(
            color: const Color(0xFF0B1120),
            child: SizedBox.expand(
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        );
      },
      home: const HomeScreen(),
    );
  }
}