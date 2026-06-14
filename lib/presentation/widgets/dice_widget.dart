import 'package:flutter/material.dart';

class DiceWidget extends StatefulWidget {
  final int? value;
  final bool enabled;
  final VoidCallback? onTap;

  const DiceWidget({super.key, this.value, this.enabled = false, this.onTap});

  @override
  State<DiceWidget> createState() => _DiceWidgetState();
}

class _DiceWidgetState extends State<DiceWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _scale = Tween(begin: 1.0, end: 1.3)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
  }

  @override
  void didUpdateWidget(DiceWidget old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value && widget.value != null) {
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
    return ScaleTransition(
      scale: _scale,
      child: GestureDetector(
        onTap: widget.enabled ? widget.onTap : null,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: widget.enabled
                ? [const BoxShadow(color: Colors.green, blurRadius: 6)]
                : null,
          ),
          child: Center(
            child: widget.value != null
                ? CustomPaint(
                    size: const Size(34, 34),
                    painter: DotPainter(widget.value!))
                : const Icon(Icons.casino, size: 30, color: Colors.grey),
          ),
        ),
      ),
    );
  }
}

class DotPainter extends CustomPainter {
  final int value;
  DotPainter(this.value);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = value == 6 ? Colors.red : Colors.black87
      ..style = PaintingStyle.fill;

    final r = size.width * 0.1;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final off = size.width * 0.28;

    final dots = _dotsForValue(value, cx, cy, off);
    for (final d in dots) {
      canvas.drawCircle(d, r, paint);
    }
  }

  List<Offset> _dotsForValue(int v, double cx, double cy, double off) {
    switch (v) {
      case 1: return [Offset(cx, cy)];
      case 2: return [Offset(cx, cy - off), Offset(cx, cy + off)];
      case 3: return [Offset(cx, cy - off), Offset(cx, cy), Offset(cx, cy + off)];
      case 4: return [
          Offset(cx - off, cy - off), Offset(cx + off, cy - off),
          Offset(cx - off, cy + off), Offset(cx + off, cy + off),
        ];
      case 5: return [
          Offset(cx - off, cy - off), Offset(cx + off, cy - off),
          Offset(cx, cy),
          Offset(cx - off, cy + off), Offset(cx + off, cy + off),
        ];
      case 6: return [
          Offset(cx - off, cy - off), Offset(cx + off, cy - off),
          Offset(cx - off, cy),       Offset(cx + off, cy),
          Offset(cx - off, cy + off), Offset(cx + off, cy + off),
        ];
      default: return [];
    }
  }

  @override
  bool shouldRepaint(DotPainter old) => old.value != value;
}
