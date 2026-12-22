import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/layout/responsive.dart';
import '../../core/theme/app_theme.dart';
import '../../data/game_storage.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import 'game_setup_screen.dart';
import 'scorer_screen.dart';
import 'rules_screen.dart';

class ModeSelectionScreen extends StatelessWidget {
  const ModeSelectionScreen({super.key});

  void _resume(BuildContext context) {
    final provider = context.read<GameProvider>();
    final saved = GameStorage.load();

    Widget next = const ModeSelectionScreen();
    if (saved != null && saved.isGroup) {
      provider.restoreGame(saved.game);
      next = const ScorerScreen();
    } else if (saved != null) {
      provider.resetGame();
      next = ScorerScreen(savedSingleGame: saved.game);
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => next),
      (_) => false,
    );
  }

  static String _describe(SavedGame saved) {
    final game = saved.game;
    if (!saved.isGroup) return 'Individual · ${game.players.first.totalScore} pts';
    final names = game.players.map((p) => p.name).join(', ');
    return '$names · Vuelta ${game.currentRound} de ${game.totalRounds}';
  }

  @override
  Widget build(BuildContext context) {
    final wide = context.isWide;
    final saved = GameStorage.load();
    final individual = _ModeCard(
                icon: '👤',
                title: 'Individual',
                subtitle: 'Jugá y registra tu puntaje',
                onTap: () {
                  context.read<GameProvider>().resetGame();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ScorerScreen(),
                    ),
                  );
                },
              );
    final group = _ModeCard(
                icon: '👥',
                title: 'Grupal',
                subtitle: 'LLeva el puntaje de tus amigos',
                onTap: () {
                  context.read<GameProvider>().resetGame();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const GameSetupScreen(),
                    ),
                  );
                },
              );

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '🎲',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: wide ? 88 : 64),
              ),
              const SizedBox(height: 16),
              Text(
                'Generala',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: wide ? 52 : 36,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.gold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '¿Cómo querés jugar?',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: AppTheme.boneWhite.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 48),
              if (saved != null) ...[
                _ModeCard(
                  icon: '⏯️',
                  title: 'Continuar partida',
                  subtitle: _describe(saved),
                  onTap: () => _resume(context),
                ),
                SizedBox(height: wide ? 24 : 16),
              ],
              if (wide)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: individual),
                      const SizedBox(width: 24),
                      Expanded(child: group),
                    ],
                  ),
                )
              else ...[
                individual,
                const SizedBox(height: 16),
                group,
              ],
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const RulesScreen()),
                ),
                icon: Icon(Icons.menu_book, color: AppTheme.boneWhite.withOpacity(0.6)),
                label: Text(
                  'Ver reglas del juego',
                  style: GoogleFonts.poppins(
                    color: AppTheme.boneWhite.withOpacity(0.6),
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          ),
          ),
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tappable(
      borderRadius: 16,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppTheme.darkGreen,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppTheme.gold.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 40)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.boneWhite,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppTheme.boneWhite.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: AppTheme.gold,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}