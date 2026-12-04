import 'package:material_ui/material_ui.dart';
import 'package:su_way_yar/utils/onboarding_template.dart';
import 'player_setup_screen.dart';

class MonoOnboardingScreen extends StatelessWidget {
  const MonoOnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return OnboardingTemplateScreen(
      defaultBannerAsset: 'lib/assets/images/monsters-1366x768.jpeg',
      finishLabel: 'ကစားသူများ ထည့်မည်',
      nextBuilder: (_) => const PlayerSetupScreen(),
      slides: const [
        OnboardingSlideTemplate(
          stepLabel: '01 / 03',
          badge: 'AROUND THE CITY • 24 TILES',
          title: 'မြို့ပတ်မယ် • Around The City',
          subtitle:
              'ဖုန်းတစ်လုံးတည်းနဲ့ သူငယ်ချင်းတွေ အတူတူ ဆော့နိုင်မယ့် ၂၄-ကွက် Offline Board Game ဖြစ်ပါသည်။',
          highlights: ['၂၄ ကွက် Board', 'Offline 2–4P', 'Pass & Play'],
          icon: Icons.grid_4x4_rounded,
        ),
        OnboardingSlideTemplate(
          stepLabel: '02 / 03',
          badge: 'LANDMARKS • FOOD • NIGHTLIFE',
          title: 'ကျုံး၊ ဘုရားပွဲ၊ ဂိမ်းဆိုင်၊ ကလပ်',
          subtitle:
              'လက်ဖက်ရည်ဆိုင်နဲ့ စားသောက်ဆိုင်တွေအပြင် ဂိမ်းဆိုင်၊ ကလပ်၊ ဘုရားပွဲနဲ့ ကျုံးဇုန်တွေကိုပါ ပိုင်ဆိုင်ပြီး အဆင့်မြှင့်နိုင်ပါသည်။',
          highlights: ['ကျုံးဇုန်', 'စားသောက်ဆိုင်', 'အဆင့်မြှင့်စနစ်'],
          icon: Icons.location_city_rounded,
        ),
        OnboardingSlideTemplate(
          stepLabel: '03 / 03',
          badge: 'TURN-BASED • LUCK & RENT',
          title: 'အလှည့်ကျ စီစဉ်ပြီး ယှဉ်ပြိုင်ပါ',
          subtitle:
              'ကစားသူ နာမည်နဲ့ အလှည့်အစီအစဉ်ကို ကြိုက်သလို စီစဉ်ပြီး ကံစမ်းမဲကတ်တွေ၊ Rent တွေနဲ့ အနိုင်ယူလိုက်ပါ။',
          highlights: ['Luck Cards', 'Rent Duel', 'Custom Order'],
          icon: Icons.groups_rounded,
        ),
      ],
    );
  }
}