import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/layout/responsive.dart';
import '../../core/theme/app_theme.dart';

class RulesScreen extends StatelessWidget {
  const RulesScreen({super.key});

  static const List<Widget> _sections = [
          _RuleSection(
            title: '🎯 Objetivo',
            content: 'Lograr el máximo puntaje posible anotando en las 10 categorías disponibles.',
          ),
          _RuleSection(
            title: '🎲 Turnos',
            content: 'Cada jugador puede hacer hasta 3 tiros por turno. Debe anotar una categoría por vuelta. El juego tiene 10 vueltas en total.',
          ),
          _RuleSection(
            title: '🔢 Números (1 al 6)',
            content: 'Se multiplica la cantidad de dados que muestran ese número por el valor del número.\n\nEjemplo: tres dados mostrando 6 = 18 puntos.',
          ),
          _RuleSection(
            title: '📈 Escalera',
            content: 'Secuencia 1-2-3-4-5 ó 2-3-4-5-6.\n\n⚡ Servida (primer tiro): 25 pts\n😄 Armada (2do o 3er tiro): 20 pts\n\nNota: el As (1) puede usarse como 2 o 6 para completar la escalera.',
          ),
          _RuleSection(
            title: '💪 Full',
            content: 'Tres dados iguales + un par.\n\n⚡ Servida (primer tiro): 35 pts\n😄 Armada (2do o 3er tiro): 30 pts',
          ),
          _RuleSection(
            title: '🃏 Póker',
            content: 'Cuatro dados con el mismo número.\n\n⚡ Servida (primer tiro): 45 pts\n😄 Armada (2do o 3er tiro): 40 pts',
          ),
          _RuleSection(
            title: '🎲 Generala',
            content: 'Los cinco dados muestran el mismo número.\n\n⚡ Servida (primer tiro): 60 pts → ¡Gana el juego automáticamente!\n😄 Armada (2do o 3er tiro): 60 pts',
          ),
          _RuleSection(
            title: '🎲🎲 Generala Doble',
            content: 'Una segunda generala. Solo se puede anotar si ya tenés la Generala anotada.\n\n100 pts\n\nSi se hace Generala Servida teniendo ya la Generala anotada → 100 pts y gana el juego.',
          ),
          _RuleSection(
            title: '⚡ Servida vs 😄 Armada',
            content: 'Servida: el juego mayor se logra en el primer tiro del turno.\n\nArmada: el juego mayor se logra en el segundo o tercer tiro.',
          ),
          _RuleSection(
            title: '📋 Estrategia',
            content: 'No es obligatorio elegir una categoría hasta el último tiro. Si no lográs un juego mayor en 3 tiros, debés anotar en alguna categoría de números (aunque sea 0).',
          ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.darkGreen,
        title: Text(
          'Reglas del Juego',
          style: GoogleFonts.poppins(color: AppTheme.boneWhite),
        ),
        iconTheme: const IconThemeData(color: AppTheme.boneWhite),
      ),
      body: ResponsiveColumns(
        gap: 0,
        left: _sections.sublist(0, 5),
        right: _sections.sublist(5),
      ),
    );
  }
}

class _RuleSection extends StatelessWidget {
  final String title;
  final String content;

  const _RuleSection({
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.darkGreen,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.gold.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              color: AppTheme.gold,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: GoogleFonts.poppins(
              color: AppTheme.boneWhite.withOpacity(0.85),
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}