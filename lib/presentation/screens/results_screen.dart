import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/layout/responsive.dart';
import '../../core/theme/app_theme.dart';
import '../providers/game_provider.dart';
import 'mode_selection_screen.dart';
import 'scorer_screen.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key});

  /// "Ana y Beto", "Ana, Beto y Carla".
  static String _joinNames(List<String> names) =>
      '${names.sublist(0, names.length - 1).join(', ')} y ${names.last}';

  static String _medalFor(int position) {
    const medals = ['🥇', '🥈', '🥉'];
    return position <= medals.length ? medals[position - 1] : '$position.';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<GameProvider>();
    final game = provider.game;

    if (game == null) {
      return const Scaffold(body: Center(child: Text('Sin partida')));
    }

    final ranking = game.ranking;
    final winners = game.winners;
    final isTie = winners.length > 1;

    final winnerCard = <Widget>[
              // Ganador
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.gold.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.gold),
                ),
                child: Column(
                  children: [
                    const Text('🏆', style: TextStyle(fontSize: 48)),
                    const SizedBox(height: 8),
                    Text(
                      isTie ? '¡Empate!' : '¡${winners.first.name} ganó!',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: AppTheme.gold,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (isTie)
                      Text(
                        _joinNames(winners.map((p) => p.name).toList()),
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          color: AppTheme.gold,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    Text(
                      '${winners.first.totalScore} puntos',
                      style: GoogleFonts.poppins(
                        color: AppTheme.boneWhite,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
    ];

    final standings = <Widget>[
              Text(
                'Clasificación',
                style: GoogleFonts.poppins(
                  color: AppTheme.gold,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < ranking.length; i++)
                _PlayerResultCard(
                  player: ranking[i],
                  medal: _medalFor(game.positionOf(ranking[i])),
                  isWinner: winners.contains(ranking[i]),
                  doubleGeneralaEnabled: game.doubleGeneralaEnabled,
                ),
    ];

    final actions = <Widget>[
              // Jugar de nuevo
              ElevatedButton(
                onPressed: () {
                  provider.restartGame();
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const ScorerScreen()),
                        (_) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.lightGreen,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  '🎲 Jugar de nuevo',
                  style: GoogleFonts.poppins(
                    color: AppTheme.boneWhite,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Nueva partida
              ElevatedButton(
                onPressed: () {
                  provider.resetGame();
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (_) => const ModeSelectionScreen(),
                    ),
                        (_) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.gold,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Nueva Partida',
                  style: GoogleFonts.poppins(
                    color: AppTheme.darkGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.darkGreen,
        automaticallyImplyLeading: false,
        title: Text(
          'Resultados',
          style: GoogleFonts.poppins(
            color: AppTheme.boneWhite,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: ResponsiveColumns(
          leftFlex: 2,
          rightFlex: 3,
          left: [...winnerCard, const SizedBox(height: 24), ...actions],
          right: standings,
          narrow: [
            ...winnerCard,
            const SizedBox(height: 24),
            ...standings,
            const SizedBox(height: 16),
            ...actions,
          ],
        ),
      ),
    );
  }
}

class _PlayerResultCard extends StatefulWidget {
  final player;
  final String medal;
  final bool isWinner;
  final bool doubleGeneralaEnabled;

  const _PlayerResultCard({
    required this.player,
    required this.medal,
    required this.isWinner,
    required this.doubleGeneralaEnabled,
  });

  @override
  State<_PlayerResultCard> createState() => _PlayerResultCardState();
}

class _PlayerResultCardState extends State<_PlayerResultCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: widget.isWinner
            ? AppTheme.gold.withOpacity(0.1)
            : AppTheme.darkGreen,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: widget.isWinner
              ? AppTheme.gold.withOpacity(0.5)
              : AppTheme.boneWhite.withOpacity(0.1),
        ),
      ),
      child: Column(
        children: [
          // Header
          Tappable(
            borderRadius: 12,
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              child: Row(
                children: [
                  Text(widget.medal, style: const TextStyle(fontSize: 24)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.player.name,
                      style: GoogleFonts.poppins(
                        color: widget.isWinner
                            ? AppTheme.gold
                            : AppTheme.boneWhite,
                        fontWeight: widget.isWinner
                            ? FontWeight.bold
                            : FontWeight.normal,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Text(
                    '${widget.player.totalScore} pts',
                    style: GoogleFonts.poppins(
                      color: widget.isWinner
                          ? AppTheme.gold
                          : AppTheme.boneWhite,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: widget.isWinner
                        ? AppTheme.gold
                        : AppTheme.boneWhite.withOpacity(0.5),
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          // Detalle expandible
          if (_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                children: [
                  const Divider(color: Colors.white12),
                  const SizedBox(height: 8),
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 6,
                    mainAxisSpacing: 6,
                    childAspectRatio: 1.8,
                    children: [
                      _DetailCell(label: '1', score: widget.player.scores['ones']),
                      _DetailCell(label: '2', score: widget.player.scores['twos']),
                      _DetailCell(label: '3', score: widget.player.scores['threes']),
                      _DetailCell(label: '4', score: widget.player.scores['fours']),
                      _DetailCell(label: '5', score: widget.player.scores['fives']),
                      _DetailCell(label: '6', score: widget.player.scores['sixes']),
                    ],
                  ),
                  const SizedBox(height: 6),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 6,
                    mainAxisSpacing: 6,
                    childAspectRatio: 2.5,
                    children: [
                      _DetailCell(label: 'Escalera', score: widget.player.scores['straight']),
                      _DetailCell(label: 'Full', score: widget.player.scores['full']),
                      _DetailCell(label: 'Póker', score: widget.player.scores['poker']),
                      _DetailCell(label: 'Generala', score: widget.player.scores['generala']),
                    ],
                  ),
                  if (widget.doubleGeneralaEnabled) ...[
                    const SizedBox(height: 6),
                    SizedBox(
                      width: double.infinity,
                      child: _DetailCell(
                        label: 'Generala Doble',
                        score: widget.player.scores['double_generala'],
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _DetailCell extends StatelessWidget {
  final String label;
  final int? score;
  final EdgeInsets? padding;

  const _DetailCell({
    required this.label,
    required this.score,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final hasScore = score != null && score! > 0;
    return Container(
      padding: padding ?? const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppTheme.feltGreen,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: hasScore
              ? AppTheme.gold.withOpacity(0.4)
              : AppTheme.boneWhite.withOpacity(0.1),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: AppTheme.boneWhite.withOpacity(0.7),
              fontSize: 10,
            ),
          ),
          Text(
            score != null ? '$score pts' : '—',
            style: GoogleFonts.poppins(
              color: hasScore
                  ? AppTheme.gold
                  : AppTheme.boneWhite.withOpacity(0.3),
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}