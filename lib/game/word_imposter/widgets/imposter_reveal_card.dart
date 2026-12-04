import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '../cubit/imposter_cubit.dart';
import '../models/player_profile.dart';
import 'imposter_palette.dart';

class ImposterRevealCard extends StatelessWidget {
  static final PlayerAppearanceGenerator _fallbackGen =
      PlayerAppearanceGenerator();

  final bool imposterRevealed;
  final String imposterNames;
  final String word;
  final String hint;
  final List<PlayerProfile>? imposterProfiles;

  const ImposterRevealCard({
    super.key,
    required this.imposterRevealed,
    required this.imposterNames,
    required this.word,
    required this.hint,
    this.imposterProfiles,
  });

  List<MapEntry<int, PlayerProfile>> _resolveImposters(ImposterState cubitState) {
    if (imposterProfiles != null && imposterProfiles!.isNotEmpty) {
      return [
        for (int i = 0; i < imposterProfiles!.length; i++)
          MapEntry(i, imposterProfiles![i]),
      ];
    }

    if (cubitState is ImposterRoundState &&
        cubitState.profiles.isNotEmpty &&
        cubitState.imposterIndices.isNotEmpty) {
      return [
        for (final idx in cubitState.imposterIndices)
          if (idx >= 0 && idx < cubitState.profiles.length)
            MapEntry(idx, cubitState.profiles[idx]),
      ];
    }

    final names = imposterNames
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (names.isEmpty) return const [];

    return [
      for (int i = 0; i < names.length; i++)
        MapEntry(
          i,
          _fallbackGen.fallbackProfile(
            index: i,
            rawName: names[i],
          ),
        ),
    ];
  }

  Widget _buildImposterProfileCard(int index, PlayerProfile profile) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: profile.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: ImposterPalette.ink,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: ImposterPalette.ink.withValues(alpha: 0.14),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 68,
            height: 68,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: ImposterPalette.surface.withValues(alpha: 0.30),
                width: 1.1,
              ),
            ),
            child: Image.asset(
              profile.imagePath,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.person_rounded,
                size: 34,
                color: ImposterPalette.surface,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: ImposterPalette.surface,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: const Text(
                        'WHO IS IMPOSTER',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.9,
                          color: ImposterPalette.imposterColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '#${index + 1}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  profile.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    height: 1.15,
                    color: ImposterPalette.surface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool exposed = imposterRevealed;

    return BlocBuilder<ImposterCubit, ImposterState>(
      builder: (context, cubitState) {
        final imposters = _resolveImposters(cubitState);

        return Center(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: exposed
                  ? ImposterPalette.imposterFill
                  : ImposterPalette.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: exposed
                    ? ImposterPalette.imposterColor
                    : ImposterPalette.ink,
                width: exposed ? 1.8 : 1.4,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: ImposterPalette.surface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: exposed
                              ? ImposterPalette.imposterBorder
                              : ImposterPalette.border,
                        ),
                      ),
                      child: Text(
                        exposed ? 'IMPOSTER REVEALED' : 'CLUE PHASE',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.1,
                          color: exposed
                              ? ImposterPalette.imposterColor
                              : ImposterPalette.ink,
                        ),
                      ),
                    ),
                    Icon(
                      exposed
                          ? Icons.gpp_bad_rounded
                          : Icons.forum_outlined,
                      size: 20,
                      color: exposed
                          ? ImposterPalette.imposterColor
                          : ImposterPalette.ink,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  exposed
                      ? 'Round result revealed below.'
                      : 'Everyone has drawn a card. Speak clues out loud, then tap Who is Imposter.',
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.4,
                    color: ImposterPalette.secondary,
                  ),
                ),
                if (exposed) ...[
                  const SizedBox(height: 16),
                  if (imposters.isNotEmpty)
                    Column(
                      children: imposters
                          .map(
                            (entry) =>
                                _buildImposterProfileCard(entry.key, entry.value),
                          )
                          .toList(),
                    ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: ImposterPalette.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: ImposterPalette.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SECRET WORD: $word',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: ImposterPalette.crewColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'IMPOSTER HINT: $hint',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: ImposterPalette.imposterColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}