import 'package:material_ui/material_ui.dart';
import 'package:su_way_yar/game/chess/screens/player_setup_screen.dart';
import 'package:su_way_yar/utils/onboarding_template.dart';

class ChessOnboardingScreen extends StatelessWidget {
  const ChessOnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return OnboardingTemplateScreen(
      defaultBannerAsset: 'lib/assets/images/monsters-1366x768.jpeg',
      finishLabel: 'စစ်တုရင် စမည်',
      nextBuilder: (_) => const PlayerSetupScreen(),
      slides: const [
        OnboardingSlideTemplate(
          stepLabel: '01 / 03',
          badge: 'STRATEGY • 8×8 BOARD',
          title: 'စစ်တုရင် • Chess',
          subtitle:
              'ဖုန်းတစ်လုံးတည်းနဲ့ နှစ်ယောက်အတူ ဗျူဟာခင်းပြီး ဆော့နိုင်မယ့် Turn-based Chess Board Game ဖြစ်ပါသည်။',
          highlights: ['8×8 Board', 'Offline 2P', 'Pass & Play'],
          icon: Icons.architecture_rounded,
        ),
        OnboardingSlideTemplate(
          stepLabel: '02 / 03',
          badge: 'PIECES • LEGAL MOVES',
          title: 'အကွက်ရွှေ့နည်းနဲ့ အကာအကွယ်',
          subtitle:
              'ဘုရင်၊ မိဖီ၊ ရဲတိုက်၊ မြင်း၊ ဘုန်းကြီးနဲ့ စစ်သားတို့၏ ရွှေ့ကွက်များကို ကြည့်ရှုပြီး Check နဲ့ Checkmate ကို ဖန်တီးပါ။',
          highlights: ['Legal Moves', 'Check Alert', 'Piece Tactics'],
          icon: Icons.extension_rounded,
        ),
        OnboardingSlideTemplate(
          stepLabel: '03 / 03',
          badge: 'TURN-BASED • SMART PLAY',
          title: 'အလှည့်ကျ စဉ်းစားပြီး အနိုင်ယူပါ',
          subtitle:
              'ပြိုင်ဘက်၏ နောက်ထပ်တိုက်ကွက်ကို ကြိုတွက်ပြီး အရေးပါသော ကွက်များကို ထိန်းချုပ်ကာ အနိုင်ရယူလိုက်ပါ။',
          highlights: ['Turn Order', 'Board Control', 'Endgame'],
          icon: Icons.emoji_events_rounded,
        ),
      ],
    );
  }
}