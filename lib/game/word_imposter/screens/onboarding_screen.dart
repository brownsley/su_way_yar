import 'package:material_ui/material_ui.dart';
import 'package:su_way_yar/game/word_imposter/screens/player_setup_screen.dart';
import 'package:su_way_yar/utils/onboarding_template.dart';

class ImpOnboardingScreen extends StatelessWidget {
  const ImpOnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return OnboardingTemplateScreen(
      defaultBannerAsset: 'lib/assets/images/monsters-1366x768.jpeg',
      finishLabel: 'ကစားသူများ ထည့်မည်',
      nextBuilder: (_) => const PlayerSetupScreen(),
      slides: const [
        OnboardingSlideTemplate(
          stepLabel: '01 / 03',
          badge: 'SOCIAL • 3–8P',
          title: 'အယောင်ဆောင် • Imposter',
          subtitle:
              'ဖုန်းတစ်လုံးတည်းနဲ့ သူငယ်ချင်းတွေအကြား ဝှက်ထားတဲ့ Imposter ကို ရှာဖွေရမယ့် Social Deduction Game ဖြစ်ပါသည်။',
          highlights: ['3–8 Players', 'Pass & Play', 'Fast Rounds'],
          icon: Icons.visibility_rounded,
        ),
        OnboardingSlideTemplate(
          stepLabel: '02 / 03',
          badge: 'CLUES • BLUFFING',
          title: 'သဲလွန်စပေးပြီး ဟန်ဆောင်ပါ',
          subtitle:
              'လျှို့ဝှက်စကားလုံးနဲ့ ကိုက်ညီအောင် သဲလွန်စတွေ ပြောပါ၊ Imposter က မသိမသာ လိုက်ပြီး ရောနှောဟန်ဆောင်ပါ။',
          highlights: ['Secret Word', 'Word Clues', 'Bluff & Read'],
          icon: Icons.record_voice_over_rounded,
        ),
        OnboardingSlideTemplate(
          stepLabel: '03 / 03',
          badge: 'DEBATE • FAST VOTE',
          title: 'မဲပေးပြီး Imposter ကို ဖော်ထုတ်ပါ',
          subtitle:
              'သံသယအရှိဆုံးသူကို ဝိုင်းဆွေးနွေးပြီး မဲခွဲဆုံးဖြတ်ပါ၊ အယောင်ဆောင်သူ မိမလား လွတ်သွားမလား စောင့်ကြည့်ပါ။',
          highlights: ['Group Debate', 'Quick Vote', 'Reveal'],
          icon: Icons.how_to_vote_rounded,
        ),
      ],
    );
  }
}