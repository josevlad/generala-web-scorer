import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../providers/game_provider.dart';
import 'scorer_screen.dart';

class GameSetupScreen extends StatefulWidget {
  const GameSetupScreen({super.key});

  @override
  State<GameSetupScreen> createState() => _GameSetupScreenState();
}

class _GameSetupScreenState extends State<GameSetupScreen> {
  final List<TextEditingController> _controllers = [
    TextEditingController(),
    TextEditingController(),
  ];
  bool _doubleGeneralaEnabled = false;

  void _addPlayer() {
    setState(() {
      _controllers.add(TextEditingController());
    });
  }

  void _removePlayer(int index) {
    if (_controllers.length <= 2) return;
    setState(() {
      _controllers[index].dispose();
      _controllers.removeAt(index);
    });
  }

  bool get _canStart {
    return _controllers.every((c) => c.text.trim().isNotEmpty);
  }

  void _startGame() {
    final names = _controllers.map((c) => c.text.trim()).toList();
    context.read<GameProvider>().createGame(
      playerNames: names,
      doubleGeneralaEnabled: _doubleGeneralaEnabled,
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const ScorerScreen()),
    );
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.darkGreen,
        title: Text(
          'Configurar Partida',
          style: GoogleFonts.poppins(color: AppTheme.boneWhite),
        ),
        iconTheme: const IconThemeData(color: AppTheme.boneWhite),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ..._buildPlayers(),
                  const SizedBox(height: 32),
                  ..._buildOptions(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildPlayers() => [
              Text(
                'Jugadores',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.gold,
                ),
              ),
              const SizedBox(height: 16),
              ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _controllers.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppTheme.gold,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                '${index + 1}',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.darkGreen,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _controllers[index],
                              style: TextStyle(color: AppTheme.boneWhite),
                              decoration: InputDecoration(
                                hintText: 'Nombre del jugador ${index + 1}',
                                hintStyle: TextStyle(
                                  color: AppTheme.boneWhite.withOpacity(0.4),
                                ),
                                filled: true,
                                fillColor: AppTheme.darkGreen,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide.none,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                    color: AppTheme.gold,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                          if (_controllers.length > 2)
                            IconButton(
                              icon: Icon(
                                Icons.remove_circle_outline,
                                color: AppTheme.crimsonRed,
                              ),
                              onPressed: () => _removePlayer(index),
                            ),
                        ],
                      ),
                    );
                  },
              ),
              OutlinedButton.icon(
                onPressed: _addPlayer,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(color: AppTheme.gold.withOpacity(0.4)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: Icon(Icons.add, color: AppTheme.gold),
                label: Text(
                  'Agregar jugador',
                  style: GoogleFonts.poppins(color: AppTheme.gold),
                ),
              ),
      ];

  List<Widget> _buildOptions() => [
              Text(
                'Opciones',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.gold,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.darkGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Generala Doble',
                          style: GoogleFonts.poppins(
                            color: AppTheme.boneWhite,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Activa la fila extra en el anotador',
                          style: GoogleFonts.poppins(
                            color: AppTheme.boneWhite.withOpacity(0.5),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    ),
                    Switch(
                      value: _doubleGeneralaEnabled,
                      onChanged: (val) =>
                          setState(() => _doubleGeneralaEnabled = val),
                      activeColor: AppTheme.gold,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _canStart ? _startGame : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.gold,
                  disabledBackgroundColor: AppTheme.gold.withOpacity(0.3),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Comenzar Partida',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkGreen,
                  ),
                ),
              ),
      ];
}
