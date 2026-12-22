import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Anchos (en px lógicos) a partir de los cuales cambia el diseño.
class Breakpoints {
  /// Tablet o celular horizontal: contenido en dos columnas.
  static const double twoColumns = 640;

  /// Notebook o escritorio: panel lateral con los jugadores.
  static const double sidebar = 1024;
}

extension ResponsiveContext on BuildContext {
  bool get isWide =>
      MediaQuery.sizeOf(this).width >= Breakpoints.twoColumns;

  bool get isDesktop => MediaQuery.sizeOf(this).width >= Breakpoints.sidebar;
}

/// Página con scroll: dos columnas si hay espacio, una sola si no.
class ResponsiveColumns extends StatelessWidget {
  final List<Widget> top;
  final List<Widget> left;
  final List<Widget> right;

  /// Orden en una sola columna. Por defecto: [left] y luego [right].
  final List<Widget>? narrow;
  final int leftFlex;
  final int rightFlex;
  final double gap;
  final double maxWidth;
  final double padding;

  const ResponsiveColumns({
    super.key,
    required this.left,
    required this.right,
    this.top = const [],
    this.narrow,
    this.leftFlex = 1,
    this.rightFlex = 1,
    this.gap = 24,
    this.maxWidth = 1100,
    this.padding = 24,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= Breakpoints.twoColumns;

        return SingleChildScrollView(
          padding: EdgeInsets.all(padding),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...top,
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: leftFlex, child: _column(left)),
                        const SizedBox(width: 24),
                        Expanded(flex: rightFlex, child: _column(right)),
                      ],
                    )
                  else
                    _column(
                      narrow ?? [...left, SizedBox(height: gap), ...right],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _column(List<Widget> children) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
}

/// Selector de puntaje: diálogo centrado en pantallas anchas, hoja inferior
/// en celulares.
Future<void> showAdaptivePicker({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  if (context.isWide) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: AppTheme.darkGreen,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: builder(dialogContext),
        ),
      ),
    );
  }

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppTheme.darkGreen,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: builder,
  );
}

/// Zona tocable con cursor de mano, resaltado al pasar el mouse y uso con
/// teclado (Tab y Enter).
class Tappable extends StatefulWidget {
  final VoidCallback? onTap;
  final double borderRadius;
  final Widget child;

  const Tappable({
    super.key,
    required this.onTap,
    required this.child,
    this.borderRadius = 10,
  });

  @override
  State<Tappable> createState() => _TappableState();
}

class _TappableState extends State<Tappable> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;

    return FocusableActionDetector(
      enabled: enabled,
      mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onShowHoverHighlight: (value) => setState(() => _hovered = value),
      onShowFocusHighlight: (value) => setState(() => _focused = value),
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onTap?.call();
            return null;
          },
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            color: enabled && _hovered
                ? Colors.white.withOpacity(0.07)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: enabled && _focused
                ? Border.all(color: AppTheme.gold, width: 2)
                : null,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
