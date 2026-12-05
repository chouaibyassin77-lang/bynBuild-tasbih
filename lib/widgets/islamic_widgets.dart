import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState notifier,
    required super.child,
  }) : super(notifier: notifier);

  static AppState of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppStateScope>()!.notifier!;
  }
}

class IslamicPatternPainter extends CustomPainter {
  final Color color;
  IslamicPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    const step = 64.0;
    for (double x = 0; x < size.width + step; x += step) {
      for (double y = 0; y < size.height + step; y += step) {
        _drawOctagram(canvas, Offset(x, y), 20, paint);
      }
    }
  }

  void _drawOctagram(Canvas canvas, Offset center, double radius, Paint paint) {
    final path1 = Path();
    final path2 = Path();
    for (int i = 0; i < 4; i++) {
      final a1 = (i * math.pi / 2);
      final a2 = a1 + (math.pi / 4);
      final p1 = Offset(
        center.dx + radius * math.cos(a1),
        center.dy + radius * math.sin(a1),
      );
      final p2 = Offset(
        center.dx + radius * math.cos(a2),
        center.dy + radius * math.sin(a2),
      );
      if (i == 0) {
        path1.moveTo(p1.dx, p1.dy);
        path2.moveTo(p2.dx, p2.dy);
      } else {
        path1.lineTo(p1.dx, p1.dy);
        path2.lineTo(p2.dx, p2.dy);
      }
    }
    path1.close();
    path2.close();
    canvas.drawPath(path1, paint);
    canvas.drawPath(path2, paint);
  }

  @override
  bool shouldRepaint(covariant IslamicPatternPainter oldDelegate) =>
      oldDelegate.color != color;
}

class IslamicBackground extends StatelessWidget {
  final Widget child;
  const IslamicBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: IslamicPatternPainter(
              color: AppColors.goldPrimary.withOpacity(isDark ? 0.05 : 0.08),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class DeveloperFooter extends StatelessWidget {
  const DeveloperFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.auto_awesome,
                  size: 14, color: AppColors.goldPrimary.withOpacity(0.8)),
              const SizedBox(width: 6),
              const Text(
                'CHOUAIB TASBIH',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  fontSize: 13,
                  color: AppColors.goldPrimary,
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.auto_awesome,
                  size: 14, color: AppColors.goldPrimary.withOpacity(0.8)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'المطور: شعيب | Developed by Chouaib',
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.65),
            ),
          ),
        ],
      ),
    );
  }
}
