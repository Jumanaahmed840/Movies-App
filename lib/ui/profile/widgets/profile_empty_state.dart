import 'package:flutter/material.dart';

class ProfileEmptyState extends StatelessWidget {
  final String semanticLabel;

  const ProfileEmptyState({super.key, required this.semanticLabel});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textDirection = Directionality.of(context);

    return Center(
      child: Semantics(
        label: semanticLabel,
        child: CustomPaint(
          size: Size(124, 124),
          painter: _PopcornEmptyPainter(
            primaryColor: colorScheme.primary,
            lightColor: colorScheme.onSurface,
            darkColor: colorScheme.onPrimary,
            isRtl: textDirection == TextDirection.rtl,
          ),
        ),
      ),
    );
  }
}

class _PopcornEmptyPainter extends CustomPainter {
  final Color primaryColor;
  final Color lightColor;
  final Color darkColor;
  final bool isRtl;

  const _PopcornEmptyPainter({
    required this.primaryColor,
    required this.lightColor,
    required this.darkColor,
    required this.isRtl,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (isRtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    _drawPopcornKernels(canvas, size);
    _drawPopcornBucket(canvas, size);
    _drawDrinkCup(canvas, size);
    canvas.restore();
  }

  void _drawPopcornKernels(Canvas canvas, Size size) {
    final primaryPaint = Paint()..color = primaryColor;
    final lightPaint = Paint()..color = lightColor;
    final w = size.width;
    final h = size.height;

    final kernels = <(Offset, double, Paint)>[
      (Offset(w * 0.24, h * 0.34), w * 0.085, primaryPaint),
      (Offset(w * 0.36, h * 0.24), w * 0.095, lightPaint),
      (Offset(w * 0.50, h * 0.28), w * 0.09, primaryPaint),
      (Offset(w * 0.62, h * 0.35), w * 0.085, lightPaint),
      (Offset(w * 0.43, h * 0.36), w * 0.09, primaryPaint),
      (Offset(w * 0.14, h * 0.20), w * 0.045, primaryPaint),
      (Offset(w * 0.29, h * 0.13), w * 0.045, lightPaint),
      (Offset(w * 0.48, h * 0.12), w * 0.05, primaryPaint),
      (Offset(w * 0.66, h * 0.19), w * 0.045, lightPaint),
    ];

    for (final (center, radius, paint) in kernels) {
      canvas.drawCircle(center, radius, paint);
    }
  }

  void _drawPopcornBucket(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final bucketPath = Path()
      ..moveTo(w * 0.16, h * 0.40)
      ..lineTo(w * 0.66, h * 0.40)
      ..lineTo(w * 0.59, h * 0.90)
      ..lineTo(w * 0.23, h * 0.90)
      ..close();

    canvas.save();
    canvas.clipPath(bucketPath);
    canvas.drawPath(bucketPath, Paint()..color = primaryColor);

    final stripePaint = Paint()..color = lightColor;
    final stripeWidths = [(w * 0.27, w * 0.36), (w * 0.46, w * 0.55)];
    for (final (left, right) in stripeWidths) {
      canvas.drawRect(
        Rect.fromLTRB(left, h * 0.40, right, h * 0.90),
        stripePaint,
      );
    }
    canvas.restore();

    final rimRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.13, h * 0.37, w * 0.56, h * 0.065),
      const Radius.circular(6),
    );
    canvas.drawRRect(rimRect, Paint()..color = lightColor);
  }

  void _drawDrinkCup(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final strawPaint = Paint()
      ..color = primaryColor
      ..strokeWidth = w * 0.04
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final strawPath = Path()
      ..moveTo(w * 0.77, h * 0.47)
      ..lineTo(w * 0.81, h * 0.30)
      ..lineTo(w * 0.90, h * 0.26);
    canvas.drawPath(strawPath, strawPaint);

    final cupPath = Path()
      ..moveTo(w * 0.65, h * 0.50)
      ..lineTo(w * 0.89, h * 0.50)
      ..lineTo(w * 0.85, h * 0.90)
      ..lineTo(w * 0.69, h * 0.90)
      ..close();
    canvas.drawPath(cupPath, Paint()..color = primaryColor);

    final bandRect = Rect.fromLTWH(w * 0.66, h * 0.63, w * 0.22, h * 0.13);
    canvas.drawRect(bandRect, Paint()..color = lightColor);

    final lidRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.62, h * 0.46, w * 0.30, h * 0.055),
      Radius.circular(6),
    );
    canvas.drawRRect(lidRect, Paint()..color = lightColor);

    canvas.drawLine(
      Offset(w * 0.65, h * 0.50),
      Offset(w * 0.69, h * 0.90),
      Paint()
        ..color = darkColor
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _PopcornEmptyPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.lightColor != lightColor ||
        oldDelegate.darkColor != darkColor ||
        oldDelegate.isRtl != isRtl;
  }
}
