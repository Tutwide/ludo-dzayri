import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ludo_game/presentation/bloc/game_bloc.dart';
import 'package:ludo_game/presentation/painters/board_painter.dart';
import 'package:ludo_game/presentation/widgets/dice_widget.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  static const _colors = [
    Color(0xFFE53935),
    Color(0xFF43A047),
    Color(0xFFFDD835),
    Color(0xFF1E88E5),
  ];
  static const _emojis = ['😎', '🤖', '👑', '🎯'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0d0d1a),
      body: SafeArea(
        child: BlocConsumer<GameBloc, GameState>(
          listener: (context, state) {
            if (state.isGameOver) _showWinDialog(context, state);
          },
          builder: (context, state) {
            if (state.players.isEmpty) {
              return const Center(
                  child: CircularProgressIndicator(color: Colors.amber));
            }
            return _build(context, state);
          },
        ),
      ),
    );
  }

  Widget _build(BuildContext context, GameState state) {
    final sw = MediaQuery.of(context).size.width;
    final sh = MediaQuery.of(context).size.height;
    final n = state.players.length;
    const cornerH = 70.0;
    const topH = 44.0;
    final rows = n > 2 ? 2 : 1;
    final boardSize = (sw - 8).clamp(100.0, sh - topH - cornerH * rows - 20);
    final cp = state.currentPlayerIndex;

    return Column(
      children: [
        SizedBox(
          height: topH,
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios,
                    color: Colors.white70, size: 18),
                onPressed: () => Navigator.pop(context),
                visualDensity: VisualDensity.compact,
              ),
              Expanded(
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    child: Text(
                      '${_emojis[cp]}  Player ${cp + 1}\'s Turn',
                      key: ValueKey(cp),
                      style: TextStyle(
                        color: _colors[cp],
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(
                              color: _colors[cp].withOpacity(0.7),
                              blurRadius: 8)
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (state.consecutiveSixes == 3)
                const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: Text('⚠️3x6!',
                      style: TextStyle(color: Colors.orange, fontSize: 12)),
                )
              else
                const SizedBox(width: 48),
            ],
          ),
        ),
        _buildCornerRow(context, state, 0, 1, boardSize, n),
        Center(
          child: GestureDetector(
            onTapUp: (_) => _handleBoardTap(context, state),
            child: CustomPaint(
              size: Size(boardSize, boardSize),
              painter: BoardPainter(
                players: state.players,
                validTokens: state.validTokens,
                currentPlayerIndex: cp,
              ),
            ),
          ),
        ),
        if (n > 2)
          _buildCornerRow(context, state, 2, 3, boardSize, n)
        else
          const SizedBox(height: 8),
        if (state.validTokens.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text('Tap board to move your token',
                style: TextStyle(color: _colors[cp], fontSize: 13)),
          ),
        const Spacer(),
      ],
    );
  }

  Widget _buildCornerRow(
      BuildContext context, GameState state, int li, int ri, double bw, int n) {
    return SizedBox(
      width: bw,
      height: 70,
      child: Row(
        children: [
          _PlayerCorner(
            index: li,
            state: state,
            color: _colors[li],
            emoji: _emojis[li],
            show: li < n,
            onRoll: () => context.read<GameBloc>().add(RollDice()),
          ),
          const Spacer(),
          _PlayerCorner(
            index: ri,
            state: state,
            color: _colors[ri],
            emoji: _emojis[ri],
            show: ri < n,
            onRoll: () => context.read<GameBloc>().add(RollDice()),
          ),
        ],
      ),
    );
  }

  void _handleBoardTap(BuildContext context, GameState state) {
    if (state.validTokens.isEmpty) return;
    if (state.validTokens.length == 1) {
      context.read<GameBloc>().add(SelectToken(state.validTokens.first));
      return;
    }
    _showTokenPicker(context, state);
  }

  void _showTokenPicker(BuildContext context, GameState state) {
    final cp = state.currentPlayerIndex;
    final color = _colors[cp];
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1a1a2e),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${_emojis[cp]} Choose a token',
                style: TextStyle(
                    color: color,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: List.generate(state.validTokens.length, (i) {
                return ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12)),
                  icon: const Icon(Icons.circle, size: 14),
                  label: Text('Token ${i + 1}'),
                  onPressed: () {
                    Navigator.pop(context);
                    context
                        .read<GameBloc>()
                        .add(SelectToken(state.validTokens[i]));
                  },
                );
              }),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showWinDialog(BuildContext context, GameState state) {
    final cp = state.currentPlayerIndex;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1a1a2e),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('🏆 Game Over!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.amber, fontSize: 24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_emojis[cp], style: const TextStyle(fontSize: 60)),
            const SizedBox(height: 8),
            Text(
              'Player ${cp + 1} Wins!\n🎉 Congratulations!',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: _colors[cp],
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: _colors[cp], foregroundColor: Colors.white),
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('Back to Menu'),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerCorner extends StatelessWidget {
  final int index;
  final GameState state;
  final Color color;
  final String emoji;
  final bool show;
  final VoidCallback onRoll;

  const _PlayerCorner({
    required this.index,
    required this.state,
    required this.color,
    required this.emoji,
    required this.show,
    required this.onRoll,
  });

  @override
  Widget build(BuildContext context) {
    if (!show) return const SizedBox(width: 90);
    final isActive = state.currentPlayerIndex == index;
    final tokens = state.players[index].tokens;
    final finished = tokens.where((t) => t.isFinished).length;
    final inPlay = tokens.where((t) => !t.isHome && !t.isFinished).length;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 90,
      height: 66,
      decoration: BoxDecoration(
        color: color.withOpacity(isActive ? 0.18 : 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isActive ? color : color.withOpacity(0.3),
            width: isActive ? 2.5 : 1),
        boxShadow: isActive
            ? [BoxShadow(color: color.withOpacity(0.45), blurRadius: 12, spreadRadius: 2)]
            : null,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(height: 2),
              Row(
                children: List.generate(4, (i) {
                  final done = i < finished;
                  final onBoard = !done && i < finished + inPlay;
                  return Container(
                    width: 8, height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? color : (onBoard ? color.withOpacity(0.7) : color.withOpacity(0.12)),
                      border: Border.all(color: color.withOpacity(0.45), width: 0.8),
                    ),
                  );
                }),
              ),
            ],
          ),
          _CornerDice(
            isActive: isActive,
            canRoll: isActive && state.canRollDice,
            diceValue: isActive ? state.diceValue : null,
            color: color,
            onTap: (isActive && state.canRollDice) ? onRoll : null,
          ),
        ],
      ),
    );
  }
}

class _CornerDice extends StatefulWidget {
  final bool isActive;
  final bool canRoll;
  final int? diceValue;
  final Color color;
  final VoidCallback? onTap;

  const _CornerDice({
    required this.isActive,
    required this.canRoll,
    required this.diceValue,
    required this.color,
    this.onTap,
  });

  @override
  State<_CornerDice> createState() => _CornerDiceState();
}

class _CornerDiceState extends State<_CornerDice>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 450));
    _scale = Tween(begin: 1.0, end: 1.4)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
  }

  @override
  void didUpdateWidget(_CornerDice old) {
    super.didUpdateWidget(old);
    if (old.diceValue != widget.diceValue &&
        widget.diceValue != null &&
        widget.isActive) {
      _ctrl.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _scale,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: widget.isActive ? Colors.white : Colors.white10,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: widget.canRoll
                  ? widget.color
                  : widget.color.withOpacity(0.25),
              width: widget.canRoll ? 2.5 : 1,
            ),
            boxShadow: widget.canRoll
                ? [BoxShadow(
                    color: widget.color.withOpacity(0.65),
                    blurRadius: 10,
                    spreadRadius: 1)]
                : null,
          ),
          child: Center(
            child: widget.isActive && widget.diceValue != null
                ? CustomPaint(
                    size: const Size(32, 32),
                    painter: DotPainter(widget.diceValue!))
                : Icon(
                    Icons.casino_rounded,
                    size: 26,
                    color: widget.isActive && widget.canRoll
                        ? widget.color
                        : (widget.isActive
                            ? widget.color.withOpacity(0.45)
                            : Colors.white24),
                  ),
          ),
        ),
      ),
    );
  }
}
