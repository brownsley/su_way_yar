import 'package:material_ui/material_ui.dart';
import 'package:su_way_yar/game/chess/screens/onboarding_screen.dart';
import 'package:su_way_yar/game/monopoly/screen/onboarding_screen.dart';
import 'package:su_way_yar/game/word_imposter/screens/onboarding_screen.dart';
import 'package:su_way_yar/widgets/game_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color _bg = Color(0xFFFAFAFA);
  static const Color _ink = Color(0xFF121212);
  static const Color _secondary = Color(0xFF595959);

  static const double _previewHeight = 100;
  static const double _cardExtent = 236;

  late final List<GameItem> _games = [
    GameItem(
      id: 'su_way_yar',
      title: 'မြို့ပတ်မယ် • Around The City',
      previewAsset: 'lib/assets/images/monsters-1366x768.jpeg',
      iconAsset: 'lib/assets/images/monsters-1366x768.jpeg',
      subtitle: 'Mandalay board game with landmarks, food & event cards.',
      meta: 'BOARD • 2–4P',
      isComingSoon: false,
      icon: Icons.grid_4x4_rounded,
      onOpen: (_) => const MonoOnboardingScreen(),
    ),
    GameItem(
      id: 'world_imposter',
      title: 'အယောင်ဆောင် • Imposter',
      previewAsset: 'lib/assets/images/monsters-1366x768.jpeg',
      iconAsset: 'lib/assets/images/monsters-1366x768.jpeg',
      subtitle: 'Spot the hidden imposter across city clues, bluffing & fast votes.',
      meta: 'SOCIAL • 3–8P',
      icon: Icons.visibility_rounded,
      isComingSoon: false,
      onOpen: (_) => const ImpOnboardingScreen(),
    ),
    GameItem(
      id: 'chess',
      title: 'စစ်တုရင် • Chess',
      previewAsset: 'lib/assets/images/monsters-1366x768.jpeg',
      iconAsset: 'lib/assets/images/monsters-1366x768.jpeg',
      subtitle: 'Turn-based strategy board with legal moves, check & pass-and-play.',
      meta: 'STRATEGY • 2P',
      icon: Icons.architecture_rounded,
      isComingSoon: false,
      onOpen: (_) => const ChessOnboardingScreen(),
    ),
    GameItem(
      id: 'tic_tac_toe',
      title: 'Tic-Tac-Toe',
      previewAsset: 'lib/assets/images/monsters-1366x768.jpeg',
      iconAsset: 'lib/assets/images/monsters-1366x768.jpeg',
      subtitle: 'Fast 3×3 rounds with local pass-and-play or solo practice.',
      meta: 'QUICK • 2P',
      icon: Icons.close_rounded,
      isComingSoon: true,
      onOpen: (_) => const MonoOnboardingScreen(),
    ),
  ];

  int _columnsForWidth(double width) {
    if (width >= 1280) return 4;
    if (width >= 960) return 3;
    if (width >= 640) return 2;
    return 1;
  }

  void _openGame(GameItem game) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: game.onOpen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final cols = _columnsForWidth(screenWidth);

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PLAY',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2.0,
                        color: _secondary,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Games',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.7,
                        color: _ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: _cardExtent,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final game = _games[index];
                    return GameCard(
                      game: game,
                      previewHeight: _previewHeight,
                      minHeight: _cardExtent,
                      onTap: () => _openGame(game),
                    );
                  },
                  childCount: _games.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}