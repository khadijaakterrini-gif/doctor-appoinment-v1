import 'package:flutter/material.dart';

class LifeLineLogo extends StatelessWidget {
  final double size;
  final bool horizontal;
  final Color textColor;
  final bool showText;

  const LifeLineLogo({
    super.key,
    this.size = 72,
    this.horizontal = false,
    this.textColor = Colors.black87,
    this.showText = true,
  });

  Widget _badge(BuildContext context) {
    final radius = size * 0.28;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0077B6), Color(0xFF00A896)],
        ),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0077B6).withValues(alpha: 0.3),
            blurRadius: size * 0.2,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: Center(
        child: CustomPaint(
          size: Size(size * 0.65, size * 0.65),
          painter: _PulseCrossPainter(),
        ),
      ),
    );
  }

  Widget _wordmark() {
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: size * 0.36,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          color: textColor,
        ),
        children: const [
          TextSpan(
            text: 'Life',
            style: TextStyle(color: Color(0xFF0077B6)),
          ),
          TextSpan(
            text: 'Line',
            style: TextStyle(color: Color(0xFF00A896)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!showText) return _badge(context);
    if (horizontal) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _badge(context),
          SizedBox(width: size * 0.2),
          _wordmark(),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _badge(context),
        SizedBox(height: size * 0.18),
        _wordmark(),
      ],
    );
  }
}

class _PulseCrossPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paintLine = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.1
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    final w = size.width;
    final h = size.height;

    // Pulse/ECG line path across center
    path.moveTo(0, h * 0.52);
    path.lineTo(w * 0.25, h * 0.52);
    path.lineTo(w * 0.35, h * 0.25);
    path.lineTo(w * 0.50, h * 0.78);
    path.lineTo(w * 0.62, h * 0.35);
    path.lineTo(w * 0.72, h * 0.52);
    path.lineTo(w, h * 0.52);

    canvas.drawPath(path, paintLine);

    // Draw small heart / medical cross dot accent top-right
    final paintAccent = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.82, h * 0.24), w * 0.08, paintAccent);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
