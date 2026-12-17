part of 'main.dart';

/// The same illustration sits beside the title on phones and above it on wide
/// screens. Its 280 × 210 view box includes the paper plane's flight path.
class _StudyIllustration extends CustomPainter {
  const _StudyIllustration();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 280, size.height / 210);
    final brush = Paint();
    void fill(Path path, Color top, [Color? bottom]) {
      brush
        ..color = top
        ..shader = bottom == null
            ? null
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [top, bottom],
              ).createShader(path.getBounds());
      canvas.drawPath(path, brush);
    }

    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    void line(Path path, Color color, double width) {
      canvas.drawPath(
        path,
        pen
          ..color = color
          ..strokeWidth = width,
      );
    }

    void sparkle(double x, double y, double r, Color color) {
      canvas.save();
      canvas.translate(x, y);
      final star = Path()..moveTo(0, -r);
      for (final (a, b) in [(r, 0.0), (0.0, r), (-r, 0.0), (0.0, -r)]) {
        star.quadraticBezierTo(0, 0, a, b);
      }
      fill(star, color);
      canvas.restore();
    }

    const gold = Color(0xffffcf59);
    sparkle(62, 51, 15, gold);
    sparkle(42, 69, 6, Colors.white);
    sparkle(244, 92, 10, ice);
    sparkle(253, 162, 7, gold);
    sparkle(27, 142, 9, mint);

    // A loose loop links the centre fold to the paper plane.
    final trail = Path()
      ..moveTo(138, 123)
      ..cubicTo(141, 82, 69, 81, 100, 55)
      ..cubicTo(130, 31, 143, 91, 103, 84)
      ..cubicTo(78, 81, 115, 25, 177, 61);
    for (final part in trail.computeMetrics()) {
      for (double d = 0; d < part.length; d += 10) {
        line(part.extractPath(d, d + 4), const Color(0xffb5edff), 2.4);
      }
    }
    fill(
      Path()
        ..moveTo(145, 43)
        ..lineTo(232, 12)
        ..lineTo(178, 57)
        ..close(),
      const Color(0xffedffff),
      mint,
    );
    fill(
      Path()
        ..moveTo(178, 57)
        ..lineTo(232, 12)
        ..lineTo(181, 83)
        ..close(),
      const Color(0xff03adbd),
      const Color(0xff007599),
    );
    fill(
      Path()
        ..moveTo(181, 83)
        ..lineTo(189, 58)
        ..lineTo(202, 65)
        ..close(),
      const Color(0xff2fefd2),
    );
    fill(
      Path()
        ..moveTo(186, 58)
        ..lineTo(232, 12)
        ..lineTo(210, 79)
        ..close(),
      const Color(0xffafffea),
      const Color(0xff20dcbe),
    );

    // Reflect the covers and page blocks about the spine.
    canvas.translate(140, 0);
    for (final side in [-1.0, 1.0]) {
      canvas.save();
      canvas.scale(side, 1);
      fill(
        Path()
          ..moveTo(-1, 142)
          ..lineTo(84, 107)
          ..lineTo(107, 164)
          ..quadraticBezierTo(109, 171, 102, 172)
          ..quadraticBezierTo(40, 177, 9, 195)
          ..lineTo(-1, 195)
          ..close(),
        const Color(0xff4889fb),
        const Color(0xff092c9a),
      );
      fill(
        Path()
          ..moveTo(-1, 137)
          ..lineTo(85, 106)
          ..lineTo(106, 159)
          ..quadraticBezierTo(109, 166, 102, 167)
          ..quadraticBezierTo(44, 170, 6, 190)
          ..lineTo(-1, 190)
          ..close(),
        const Color(0xff89dbff),
        const Color(0xff447afe),
      );
      fill(
        Path()
          ..moveTo(0, 134)
          ..lineTo(78, 103)
          ..lineTo(97, 152)
          ..lineTo(97, 162)
          ..quadraticBezierTo(43, 163, 0, 185)
          ..close(),
        const Color(0xff7195ed),
        const Color(0xffd3e6ff),
      );
      line(
        Path()
          ..moveTo(4, 180)
          ..quadraticBezierTo(47, 160, 93, 158),
        const Color(0xff7096e4),
        1.2,
      );
      fill(
        Path()
          ..moveTo(0, 126)
          ..quadraticBezierTo(32, 96, 77, 95)
          ..lineTo(97, 154)
          ..quadraticBezierTo(45, 154, 0, 180)
          ..close(),
        const Color(0xffc9e3ff),
        Colors.white,
      );
      fill(
        Path()
          ..moveTo(0, 125)
          ..quadraticBezierTo(30, 94, 68, 89)
          ..lineTo(87, 146)
          ..quadraticBezierTo(40, 148, 0, 179)
          ..close(),
        Colors.white,
        const Color(0xffcde4ff),
      );
      for (int j = 0; j < 3; j++) {
        final dy = j * 10.0;
        line(
          Path()
            ..moveTo(14, 128 + dy)
            ..quadraticBezierTo(33, 112 + dy, 60 + dy * .28, 107 + dy),
          const Color(0xffa2c6f7),
          2.6,
        );
      }
      canvas.restore();
    }
    fill(
      Path()
        ..moveTo(48, 98)
        ..lineTo(59, 94)
        ..lineTo(73, 140)
        ..lineTo(66, 136)
        ..lineTo(62, 143)
        ..close(),
      gold,
      const Color(0xffff9433),
    );
  }

  @override
  bool shouldRepaint(_StudyIllustration oldDelegate) => false;
}
