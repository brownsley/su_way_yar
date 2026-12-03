import 'package:material_ui/material_ui.dart';
import 'player_setup_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<_OnboardingSlide> _slides = const [
    _OnboardingSlide(
      title: 'စုဝေးရာ (Su Way Yar)',
      subtitle: 'ဖုန်းတစ်လုံးတည်းနဲ့ သူငယ်ချင်းတွေ အတူတူ ဆော့နိုင်မယ့် ၂၄-ကွက် Offline Board Game ဖြစ်ပါသည်။',
      icon: Icons.casino_rounded,
    ),
    _OnboardingSlide(
      title: 'ကျုံး၊ ဘုရားပွဲ၊ ဂိမ်းဆိုင်၊ ကလပ်',
      subtitle: 'လက်ဖက်ရည်ဆိုင်နဲ့ စားသောက်ဆိုင်တွေအပြင် ဂိမ်းဆိုင်၊ ကလပ်၊ ဘုရားပွဲနဲ့ ကျုံးဇုန်တွေကိုပါ ပိုင်ဆိုင်ပြီး အဆင့်မြှင့်နိုင်ပါသည်။',
      icon: Icons.location_city_rounded,
    ),
    _OnboardingSlide(
      title: 'အလှည့်ကျ စီစဉ်ပြီး ယှဉ်ပြိုင်ပါ',
      subtitle: 'ကစားသူ နာမည်နဲ့ အလှည့်အစီအစဉ်ကို ကြိုက်သလို စီစဉ်ပြီး ကံစမ်းမဲကတ်တွေ၊ Rent တွေနဲ့ အနိုင်ယူလိုက်ပါ။',
      icon: Icons.groups_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _goToSetup,
                  child: const Text('ကျော်မည်'),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(slide.icon, size: 88),
                        const SizedBox(height: 28),
                        Text(
                          slide.title,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          slide.subtitle,
                          style: Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _slides.length,
                  (i) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentPage == i ? 20 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: _currentPage == i ? Colors.black : Colors.grey.shade400,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: () {
                    if (_currentPage < _slides.length - 1) {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                      );
                    } else {
                      _goToSetup();
                    }
                  },
                  child: Text(
                    _currentPage < _slides.length - 1 ? 'ဆက်သွားမည်' : 'ကစားသူများ ထည့်မည်',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

void _goToSetup() {
  Navigator.of(context).pushReplacement(
    MaterialPageRoute(
      builder: (_) => Localizations(
        locale: const Locale('en', 'US'),
        delegates: const <LocalizationsDelegate<dynamic>>[
          DefaultMaterialLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        child: const PlayerSetupScreen(),
      ),
    ),
  );
}
}

class _OnboardingSlide {
  final String title;
  final String subtitle;
  final IconData icon;

  const _OnboardingSlide({
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}