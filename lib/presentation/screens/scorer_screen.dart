import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/layout/responsive.dart';
import '../../core/theme/app_theme.dart';
import '../../data/game_storage.dart';
import '../../domain/entities/game.dart';
import '../../domain/entities/player.dart';
import '../providers/game_provider.dart';
import 'results_screen.dart';
import 'rules_screen.dart';
import 'mode_selection_screen.dart';

class ScorerScreen extends StatelessWidget {
  /// Partida individual guardada que se va a continuar.
  final Game? savedSingleGame;

  const ScorerScreen({super.key, this.savedSingleGame});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, provider, _) {
        final game = provider.game;

        if (game == null) {
          return _SinglePlayerScorer(savedGame: savedSingleGame);
        }

        if (game.status.name == 'finished') {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const ResultsScreen()),
            );
          });
        }

        return _MultiPlayerScorer(provider: provider);
      },
    );
  }
}

// ─── Salida de la partida ──────────────────────────────────────────────────────

/// Muestra siempre cómo salir y pide confirmación si hay puntajes anotados.
/// También cubre el botón "atrás" del navegador o del teléfono.
class _ExitGuard extends StatelessWidget {
  final bool hasScores;
  final Widget child;

  const _ExitGuard({required this.hasScores, required this.child});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !hasScores && Navigator.of(context).canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _exitGame(context, hasScores: hasScores);
      },
      child: child,
    );
  }
}

Future<void> _exitGame(BuildContext context, {required bool hasScores}) async {
  if (hasScores) {
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.darkGreen,
        title: Text(
          '¿Salir de la partida?',
          style: GoogleFonts.poppins(
            color: AppTheme.boneWhite,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Se perderán los puntajes anotados.',
          style: GoogleFonts.poppins(
            color: AppTheme.boneWhite.withOpacity(0.8),
            fontSize: 14,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              'Salir',
              style: GoogleFonts.poppins(
                color: AppTheme.boneWhite.withOpacity(0.8),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              'Seguir jugando',
              style: GoogleFonts.poppins(
                color: AppTheme.darkGreen,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
    if (leave != true || !context.mounted) return;
    GameStorage.clear();
  }

  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const ModeSelectionScreen()),
    (_) => false,
  );
}

// ─── Modo Individual ───────────────────────────────────────────────────────────

class _SinglePlayerScorer extends StatefulWidget {
  final Game? savedGame;

  const _SinglePlayerScorer({this.savedGame});

  @override
  State<_SinglePlayerScorer> createState() => _SinglePlayerScorerState();
}

class _SinglePlayerScorerState extends State<_SinglePlayerScorer> {
  late final Player _player =
      widget.savedGame?.players.first ?? Player(name: 'Jugador');
  late bool _doubleGeneralaEnabled =
      widget.savedGame?.doubleGeneralaEnabled ?? false;
  bool _finished = false;

  bool get _isGameComplete {
    final requiredCategories = [
      'ones', 'twos', 'threes', 'fours', 'fives', 'sixes',
      'straight', 'full', 'poker', 'generala',
      if (_doubleGeneralaEnabled) 'double_generala',
    ];
    return requiredCategories.every((c) => _player.scores[c] != null);
  }

  void _recordScore(String category, int score, {bool isCorrection = false}) {
    setState(() {
      _player.scores[category] = score;
    });

    _save();
    _finishIfComplete();
  }

  void _toggleDoubleGenerala(bool enabled) {
    setState(() => _doubleGeneralaEnabled = enabled);
    _save();
    // Al apagarla puede que ya no falte ninguna casilla.
    _finishIfComplete();
  }

  void _finishIfComplete() {
    if (!_isGameComplete) return;
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted && _isGameComplete) _goToResults();
    });
  }

  void _save() {
    if (!_player.hasScores) return;
    GameStorage.save(
      Game(
        players: [_player],
        doubleGeneralaEnabled: _doubleGeneralaEnabled,
      ),
      isGroup: false,
    );
  }

  void _goToResults() {
    if (_finished) return;
    _finished = true;
    GameStorage.clear();
    // Si la Doble quedó apagada, sus puntos no cuentan.
    if (!_doubleGeneralaEnabled) _player.scores['double_generala'] = null;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => _SinglePlayerResultsScreen(player: _player),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _ExitGuard(
      hasScores: _player.hasScores,
      child: Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.darkGreen,
        leading: BackButton(
          onPressed: () => _exitGame(context, hasScores: _player.hasScores),
        ),
        centerTitle: context.isWide,
        title: Text(
          'Mi Puntaje',
          style: GoogleFonts.poppins(color: AppTheme.boneWhite),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book, color: AppTheme.boneWhite),
            tooltip: 'Reglas',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const RulesScreen()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              '🎲x2',
              style: GoogleFonts.poppins(
                color: _doubleGeneralaEnabled
                    ? AppTheme.gold
                    : AppTheme.boneWhite.withOpacity(0.4),
                fontSize: 11,
              ),
            ),
          ),
          Transform.scale(
            scale: 0.7,
            child: Switch(
              value: _doubleGeneralaEnabled,
              onChanged: _toggleDoubleGenerala,
              activeColor: AppTheme.gold,
            ),
          ),
        ],
        iconTheme: const IconThemeData(color: AppTheme.boneWhite),
      ),
      body: _ScoreTable(
        player: _player,
        onScoreRecorded: _recordScore,
        doubleGeneralaEnabled: _doubleGeneralaEnabled,
        isReadOnly: false,
        onServedGenerala: () {
          setState(() {
            _player.scoreServedGenerala(
              doubleGeneralaEnabled: _doubleGeneralaEnabled,
            );
          });
          _goToResults();
        },
      ),
      ),
    );
  }
}

// ─── Modo Grupal con Carrusel ──────────────────────────────────────────────────

class _MultiPlayerScorer extends StatefulWidget {
  final GameProvider provider;

  const _MultiPlayerScorer({required this.provider});

  @override
  State<_MultiPlayerScorer> createState() => _MultiPlayerScorerState();
}

class _MultiPlayerScorerState extends State<_MultiPlayerScorer> {
  late final PageController _pageController;

  // Conserva la página visible al cambiar entre diseño con y sin panel lateral.
  final GlobalKey _pagesKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: widget.provider.game!.currentPlayerIndex,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToCurrentPlayer() {
    final index = widget.provider.game!.currentPlayerIndex;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.provider.game!;
    final players = game.players;
    final isDesktop = context.isDesktop;

    final indicators = _PlayerIndicators(
      // Un estado propio por diseño.
      key: ValueKey(isDesktop),
      players: players,
      pageController: _pageController,
      currentPlayerIndex: game.currentPlayerIndex,
      vertical: isDesktop,
    );

    final pages = PageView.builder(
              key: _pagesKey,
              controller: _pageController,
              itemCount: players.length,
              itemBuilder: (context, index) {
                final player = players[index];
                final isCurrentPlayer = game.isCurrentPlayer(player);

                return _ScoreTable(
                  player: player,
                  isReadOnly: !isCurrentPlayer,
                  onScoreRecorded: isCurrentPlayer
                      ? (category, score, {bool isCorrection = false}) {
                    widget.provider.recordScore(
                      category: category,
                      score: score,
                      isCorrection: isCorrection,
                    );
                    if (!isCorrection) _goToCurrentPlayer();
                  }
                      : (_, __, {bool isCorrection = false}) {},
                  doubleGeneralaEnabled: game.doubleGeneralaEnabled,
                  onServedGenerala: isCurrentPlayer
                      ? () {
                    widget.provider.recordServedGenerala();
                    _goToCurrentPlayer();
                  }
                      : null,
                );
              },
            );

    return _ExitGuard(
      hasScores: game.hasScores,
      child: Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.darkGreen,
        leading: BackButton(
          onPressed: () => _exitGame(context, hasScores: game.hasScores),
        ),
        centerTitle: context.isWide,
        title: Column(
          crossAxisAlignment: context.isWide
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          children: [
            Text(
              'Turno de ${game.currentPlayer.name}',
              style: GoogleFonts.poppins(
                color: AppTheme.gold,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            Text(
              'Vuelta ${game.currentRound.clamp(1, game.totalRounds)} de ${game.totalRounds}',
              style: GoogleFonts.poppins(
                color: AppTheme.boneWhite.withOpacity(0.7),
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book, color: AppTheme.boneWhite),
            tooltip: 'Reglas',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const RulesScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.my_location, color: AppTheme.gold),
            tooltip: 'Ir al jugador en turno',
            onPressed: _goToCurrentPlayer,
          ),
        ],
        iconTheme: const IconThemeData(color: AppTheme.boneWhite),
      ),
      body: isDesktop
          ? Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(width: 280, child: indicators),
                    Expanded(child: pages),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                indicators,
                Expanded(child: pages),
              ],
            ),
      ),
    );
  }
}

// ─── Indicadores de jugadores ──────────────────────────────────────────────────

class _PlayerIndicators extends StatefulWidget {
  final List<Player> players;
  final PageController pageController;
  final int currentPlayerIndex;

  /// true: lista vertical con puntajes (panel lateral de escritorio).
  final bool vertical;

  const _PlayerIndicators({
    super.key,
    required this.players,
    required this.pageController,
    required this.currentPlayerIndex,
    this.vertical = false,
  });

  @override
  State<_PlayerIndicators> createState() => _PlayerIndicatorsState();
}

class _PlayerIndicatorsState extends State<_PlayerIndicators> {
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.pageController.initialPage;
    _currentPage = _readPage();
    widget.pageController.addListener(_onPageChanged);
  }

  @override
  void dispose() {
    widget.pageController.removeListener(_onPageChanged);
    super.dispose();
  }

  int _readPage() {
    final controller = widget.pageController;
    if (!controller.hasClients || !controller.position.haveDimensions) {
      return _currentPage;
    }
    return controller.page?.round() ?? _currentPage;
  }

  void _onPageChanged() {
    final page = _readPage();
    if (page != _currentPage) {
      setState(() => _currentPage = page);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.vertical) {
      return ListView(
        // A la derecha solo 8: la tabla suma sus 16 y la separación queda en 24.
        padding: const EdgeInsets.fromLTRB(16, 24, 8, 24),
        children: [
          const _SectionTitle('Jugadores'),
          for (var i = 0; i < widget.players.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _buildItem(i),
            ),
        ],
      );
    }

    return Container(
      color: AppTheme.darkGreen,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Row(
        children: [
          for (var i = 0; i < widget.players.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _buildItem(i),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildItem(int index) {
    final isActivePage = index == _currentPage;
    final isCurrentTurn = index == widget.currentPlayerIndex;
    final player = widget.players[index];
    final vertical = widget.vertical;
    final textColor = isCurrentTurn
        ? AppTheme.gold
        : isActivePage
            ? AppTheme.boneWhite
            : AppTheme.boneWhite.withOpacity(vertical ? 0.7 : 0.4);

    final name = Text(
      player.name,
      textAlign: vertical ? TextAlign.start : TextAlign.center,
      overflow: TextOverflow.ellipsis,
      style: GoogleFonts.poppins(
        color: textColor,
        fontWeight: isCurrentTurn ? FontWeight.bold : FontWeight.normal,
        fontSize: vertical ? 15 : 12,
      ),
    );

    return Tappable(
      onTap: () => widget.pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: vertical
            ? const EdgeInsets.symmetric(vertical: 14, horizontal: 14)
            : const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: isCurrentTurn
              ? AppTheme.gold.withOpacity(0.2)
              : isActivePage
                  ? AppTheme.royalBlue.withOpacity(0.15)
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isCurrentTurn
                ? AppTheme.gold
                : isActivePage
                    ? AppTheme.royalBlue
                    : AppTheme.boneWhite.withOpacity(0.2),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isCurrentTurn) ...[
              Text('🎲', style: TextStyle(fontSize: vertical ? 14 : 10)),
              SizedBox(width: vertical ? 8 : 4),
            ],
            if (vertical) ...[
              Expanded(child: name),
              const SizedBox(width: 8),
              Text(
                '${player.totalScore} pts',
                style: GoogleFonts.poppins(
                  color: textColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ] else
              Flexible(child: name),
          ],
        ),
      ),
    );
  }
}

// ─── Tabla de Puntajes ─────────────────────────────────────────────────────────

class _ScoreTable extends StatelessWidget {
  final Player player;
  final void Function(String category, int score, {bool isCorrection})
  onScoreRecorded;
  final bool doubleGeneralaEnabled;
  final bool isReadOnly;
  final VoidCallback? onServedGenerala;

  const _ScoreTable({
    required this.player,
    required this.onScoreRecorded,
    required this.doubleGeneralaEnabled,
    this.isReadOnly = false,
    this.onServedGenerala,
  });

  @override
  Widget build(BuildContext context) {
    final banner = Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.royalBlue.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.royalBlue.withOpacity(0.4)),
            ),
            child: Row(
              children: [
                Icon(Icons.visibility, color: AppTheme.royalBlue, size: 16),
                const SizedBox(width: 8),
                Text(
                  'Solo lectura — no es tu turno',
                  style: GoogleFonts.poppins(
                    color: AppTheme.boneWhite.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          );

    final majorPlays = <Widget>[
      const _SectionTitle('Juegos Mayores'),
        _MajorPlayRow(
          label: 'Escalera',
          description: '1-2-3-4-5 ó 2-3-4-5-6',
          category: 'straight',
          servedScore: 25,
          armedScore: 20,
          player: player,
          isReadOnly: isReadOnly,
          onScoreRecorded: onScoreRecorded,
        ),
        _MajorPlayRow(
          label: 'Full',
          description: 'Tres iguales + un par',
          category: 'full',
          servedScore: 35,
          armedScore: 30,
          player: player,
          isReadOnly: isReadOnly,
          onScoreRecorded: onScoreRecorded,
        ),
        _MajorPlayRow(
          label: 'Póker',
          description: 'Cuatro dados iguales',
          category: 'poker',
          servedScore: 45,
          armedScore: 40,
          player: player,
          isReadOnly: isReadOnly,
          onScoreRecorded: onScoreRecorded,
        ),
        _GeneralaRow(
          player: player,
          isReadOnly: isReadOnly,
          onScoreRecorded: onScoreRecorded,
          onServedGenerala: onServedGenerala,
        ),
        if (doubleGeneralaEnabled)
          _MajorPlayRow(
            label: 'Generala Doble',
            description: 'Segunda generala (requiere tener generala)',
            category: 'double_generala',
            servedScore: 100,
            armedScore: 100,
            player: player,
            // Se habilita al anotar la Generala. Si fue 0, solo se puede tachar.
            isReadOnly: isReadOnly || player.scores['generala'] == null,
            onlyZero: !player.hasGenerala,
            onScoreRecorded: onScoreRecorded,
          ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) =>
          constraints.maxWidth >= Breakpoints.twoColumns
              ? _buildWide(banner, majorPlays)
              : _buildNarrow(banner, majorPlays),
    );
  }

  Widget _numberCell(int number) => _NumberCell(
        number: number,
        player: player,
        isReadOnly: isReadOnly,
        onScoreRecorded: onScoreRecorded,
      );

  /// Celular: todo en una columna.
  Widget _buildNarrow(Widget banner, List<Widget> majorPlays) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (isReadOnly) ...[banner, const SizedBox(height: 12)],
        const _SectionTitle('Números'),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 1.6,
          children: [for (var n = 1; n <= 6; n++) _numberCell(n)],
        ),
        const SizedBox(height: 16),
        ...majorPlays,
        const SizedBox(height: 24),
      ],
    );
  }

  /// Tablet y escritorio: dos bloques que empiezan y terminan a la misma altura.
  Widget _buildWide(Widget banner, List<Widget> majorPlays) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const _SectionTitle('Números'),
                          for (var n = 1; n <= 5; n += 2)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(child: _numberCell(n)),
                                    const SizedBox(width: 8),
                                    Expanded(child: _numberCell(n + 1)),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: majorPlays,
                      ),
                    ),
                  ],
                ),
              ),
              // Va abajo para que la tabla no se mueva al cambiar de jugador.
              if (isReadOnly) ...[const SizedBox(height: 8), banner],
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Widgets de filas ──────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          color: AppTheme.gold,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }
}

// ─── Celda de número ──────────────────────────────────────────────────────────

class _NumberCell extends StatelessWidget {
  final int number;
  final Player player;
  final bool isReadOnly;
  final void Function(String category, int score, {bool isCorrection})
  onScoreRecorded;

  const _NumberCell({
    required this.number,
    required this.player,
    required this.isReadOnly,
    required this.onScoreRecorded,
  });

  String get _category =>
      ['', 'ones', 'twos', 'threes', 'fours', 'fives', 'sixes'][number];

  bool get _isScored => player.scores[_category] != null;

  @override
  Widget build(BuildContext context) {
    final score = player.scores[_category];
    return Tappable(
      onTap: isReadOnly ? null : () => _showNumberPicker(context),
      child: Container(
        decoration: BoxDecoration(
          color: _isScored
              ? AppTheme.darkGreen.withOpacity(0.5)
              : AppTheme.darkGreen,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: _isScored
                ? AppTheme.gold.withOpacity(0.2)
                : AppTheme.gold.withOpacity(0.4),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$number',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _isScored
                    ? AppTheme.boneWhite.withOpacity(0.4)
                    : AppTheme.boneWhite,
              ),
            ),
            if (_isScored)
              Text(
                '$score pts',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppTheme.gold,
                  fontWeight: FontWeight.bold,
                ),
              )
            else if (context.isWide)
              Text(
                '—',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppTheme.boneWhite.withOpacity(0.3),
                ),
              )
            else
              Icon(
                Icons.touch_app,
                color: AppTheme.gold.withOpacity(0.4),
                size: 14,
              ),
          ],
        ),
      ),
    );
  }

  void _showNumberPicker(BuildContext context) {
    final wasScored = _isScored;
    showAdaptivePicker(
      context: context,
      builder: (_) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Número $number',
              style: GoogleFonts.poppins(
                color: AppTheme.boneWhite,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 2.5,
              children: List.generate(6, (i) {
                final count = i;
                final score = count * number;
                return Tappable(
                  onTap: () {
                    onScoreRecorded(
                      _category,
                      score,
                      isCorrection: wasScored,
                    );
                    Navigator.pop(context);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: count == 0
                          ? AppTheme.crimsonRed.withOpacity(0.8)
                          : AppTheme.royalBlue,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$score pts',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.boneWhite,
                          ),
                        ),
                        Text(
                          count == 0
                              ? 'ninguno'
                              : '$count dado${count > 1 ? 's' : ''}',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: AppTheme.boneWhite.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ─── Fila de juego mayor ───────────────────────────────────────────────────────

class _MajorPlayRow extends StatelessWidget {
  final String label;
  final String description;
  final String category;
  final int servedScore;
  final int armedScore;
  final Player player;
  final bool isReadOnly;
  final bool onlyZero;
  final void Function(String category, int score, {bool isCorrection})
  onScoreRecorded;

  const _MajorPlayRow({
    required this.label,
    required this.description,
    required this.category,
    required this.servedScore,
    required this.armedScore,
    required this.player,
    required this.isReadOnly,
    required this.onScoreRecorded,
    this.onlyZero = false,
  });

  @override
  Widget build(BuildContext context) {
    return _ScoreRow(
      label: label,
      description: description,
      score: player.scores[category],
      onTap: isReadOnly ? null : () => _showPicker(context),
    );
  }

  void _showPicker(BuildContext context) {
    final wasScored = player.scores[category] != null;
    showAdaptivePicker(
      context: context,
      builder: (_) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                color: AppTheme.boneWhite,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                if (!onlyZero) ...[
                Expanded(
                  child: _OptionButton(
                    label: '⚡ Servida',
                    score: servedScore,
                    color: AppTheme.lightGreen,
                    onTap: () {
                      onScoreRecorded(
                        category,
                        servedScore,
                        isCorrection: wasScored,
                      );
                      Navigator.pop(context);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _OptionButton(
                    label: '😄 Armada',
                    score: armedScore,
                    color: AppTheme.royalBlue,
                    onTap: () {
                      onScoreRecorded(
                        category,
                        armedScore,
                        isCorrection: wasScored,
                      );
                      Navigator.pop(context);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                ],
                Expanded(
                  child: _OptionButton(
                    label: '😤 No hice',
                    score: 0,
                    color: AppTheme.crimsonRed.withOpacity(0.6),
                    onTap: () {
                      onScoreRecorded(
                        category,
                        0,
                        isCorrection: wasScored,
                      );
                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ─── Fila de Generala ──────────────────────────────────────────────────────────

class _GeneralaRow extends StatelessWidget {
  final Player player;
  final bool isReadOnly;
  final void Function(String category, int score, {bool isCorrection})
  onScoreRecorded;
  final VoidCallback? onServedGenerala;

  const _GeneralaRow({
    required this.player,
    required this.isReadOnly,
    required this.onScoreRecorded,
    this.onServedGenerala,
  });

  @override
  Widget build(BuildContext context) {
    return _ScoreRow(
      label: '🎲 Generala',
      description: 'Cinco dados iguales',
      score: player.scores['generala'],
      onTap: isReadOnly ? null : () => _showPicker(context),
    );
  }

  void _showPicker(BuildContext context) {
    final wasScored = player.scores['generala'] != null;
    showAdaptivePicker(
      context: context,
      builder: (_) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Generala',
              style: GoogleFonts.poppins(
                color: AppTheme.gold,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _OptionButton(
                    label: '⚡ Servida',
                    score: 60,
                    color: AppTheme.lightGreen,
                    onTap: () {
                      Navigator.pop(context);
                      onServedGenerala?.call();
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _OptionButton(
                    label: '😄 Armada',
                    score: 60,
                    color: AppTheme.royalBlue,
                    onTap: () {
                      onScoreRecorded(
                        'generala',
                        60,
                        isCorrection: wasScored,
                      );
                      Navigator.pop(context);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _OptionButton(
                    label: '😤 No hice',
                    score: 0,
                    color: AppTheme.crimsonRed.withOpacity(0.6),
                    onTap: () {
                      onScoreRecorded(
                        'generala',
                        0,
                        isCorrection: wasScored,
                      );
                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ─── Score Row ─────────────────────────────────────────────────────────────────

class _ScoreRow extends StatelessWidget {
  final String label;
  final String? description;
  final int? score;
  final VoidCallback? onTap;

  const _ScoreRow({
    required this.label,
    required this.score,
    this.description,
    this.onTap,
  });

  bool get _isScored => score != null;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Tappable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: _isScored
              ? AppTheme.darkGreen.withOpacity(0.5)
              : AppTheme.darkGreen,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: _isScored
                ? AppTheme.gold.withOpacity(0.2)
                : AppTheme.gold.withOpacity(0.4),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.poppins(
                      color: _isScored
                          ? AppTheme.boneWhite.withOpacity(0.5)
                          : AppTheme.boneWhite,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (description != null)
                    Text(
                      description!,
                      style: GoogleFonts.poppins(
                        color: AppTheme.boneWhite.withOpacity(0.4),
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
            ),
            _isScored
                ? Text(
              '$score pts',
              style: GoogleFonts.poppins(
                color: AppTheme.gold,
                fontWeight: FontWeight.bold,
              ),
            )
                : context.isWide
                    ? Text(
                '—',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: AppTheme.boneWhite.withOpacity(0.3),
                ),
              )
                    : Icon(
              Icons.touch_app,
              color: AppTheme.gold.withOpacity(0.5),
              size: 18,
            ),
          ],
        ),
      ),
      ),
    );
  }
}

// ─── Option Button ─────────────────────────────────────────────────────────────

class _OptionButton extends StatelessWidget {
  final String label;
  final int score;
  final Color color;
  final VoidCallback onTap;

  const _OptionButton({
    required this.label,
    required this.score,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              '$score pts',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: AppTheme.boneWhite,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.poppins(
                color: AppTheme.boneWhite.withOpacity(0.8),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Resultados Modo Individual ────────────────────────────────────────────────

class _SinglePlayerResultsScreen extends StatelessWidget {
  final Player player;

  const _SinglePlayerResultsScreen({required this.player});

  @override
  Widget build(BuildContext context) {
    final total = <Widget>[
                // Puntaje total
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.gold.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.gold),
                  ),
                  child: Column(
                    children: [
                      const Text('🎲', style: TextStyle(fontSize: 28)),
                      const SizedBox(height: 8),
                      Text(
                        'Puntaje Final',
                        style: GoogleFonts.poppins(
                          color: AppTheme.boneWhite,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        '${player.totalScore} pts',
                        style: GoogleFonts.poppins(
                          color: AppTheme.gold,
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
    ];

    final detail = <Widget>[
                Text(
                  'Detalle',
                  style: GoogleFonts.poppins(
                    color: AppTheme.gold,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 1.8,
                  children: [
                    _DetailCell(label: '1', score: player.scores['ones']),
                    _DetailCell(label: '2', score: player.scores['twos']),
                    _DetailCell(label: '3', score: player.scores['threes']),
                    _DetailCell(label: '4', score: player.scores['fours']),
                    _DetailCell(label: '5', score: player.scores['fives']),
                    _DetailCell(label: '6', score: player.scores['sixes']),
                  ],
                ),
                const SizedBox(height: 8),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 2.5,
                  children: [
                    _DetailCell(label: 'Escalera', score: player.scores['straight']),
                    _DetailCell(label: 'Full', score: player.scores['full']),
                    _DetailCell(label: 'Póker', score: player.scores['poker']),
                    _DetailCell(label: 'Generala', score: player.scores['generala']),
                  ],
                ),
                if (player.scores['double_generala'] != null) ...[
                  const SizedBox(height: 8),
                  _DetailCell(
                    label: 'Generala Doble',
                    score: player.scores['double_generala'],
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ],
    ];

    final actions = <Widget>[
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (_) => const ModeSelectionScreen(),
                    ),
                        (_) => false,
                  ),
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
          'Resultado Final',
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
          maxWidth: 1000,
          left: [...total, const SizedBox(height: 24), ...actions],
          right: detail,
          narrow: [
            ...total,
            const SizedBox(height: 24),
            ...detail,
            const SizedBox(height: 24),
            ...actions,
          ],
        ),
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
      padding: padding ?? const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppTheme.darkGreen,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: hasScore
              ? AppTheme.gold.withOpacity(0.4)
              : AppTheme.boneWhite.withOpacity(0.1),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              color: AppTheme.boneWhite.withOpacity(0.7),
              fontSize: 11,
            ),
          ),
          Text(
            score != null ? '$score pts' : '—',
            style: GoogleFonts.poppins(
              color: hasScore
                  ? AppTheme.gold
                  : AppTheme.boneWhite.withOpacity(0.3),
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final int? score;

  const _DetailRow({required this.label, required this.score});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.darkGreen,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppTheme.gold.withOpacity(0.2),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              color: AppTheme.boneWhite,
              fontSize: 14,
            ),
          ),
          Text(
            score != null ? '$score pts' : '—',
            style: GoogleFonts.poppins(
              color: score != null && score! > 0
                  ? AppTheme.gold
                  : AppTheme.boneWhite.withOpacity(0.4),
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}