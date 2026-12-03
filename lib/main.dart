import 'package:material_ui/material_ui.dart';
import 'package:su_way_yar/screen/onboarding_screen.dart';

void main() {
  runApp(const SuWayYarApp());
}

class SuWayYarApp extends StatelessWidget {
  const SuWayYarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'စုဝေးရာ (Su Way Yar)',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
      ),
      home: const OnboardingScreen(),
    );
  }
}