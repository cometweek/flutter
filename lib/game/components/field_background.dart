import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

import '../config.dart';

/// 마운드, 투수-포수 사이 흙길, 홈플레이트, 타격 지점 표시
class FieldBackground extends PositionComponent {
  FieldBackground() : super(priority: -10);

  final _dirt = Paint()..color = const Color(0xFFC79A6B);
  final _white = Paint()..color = const Color(0xFFFFFFFF);
  final _zone = Paint()
    ..color = const Color(0x66FFFFFF)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;

  @override
  void render(Canvas canvas) {
    // 흙길(멀수록 좁게)
    final path = Path()
      ..moveTo(-30, releaseY - 40)
      ..lineTo(30, releaseY - 40)
      ..lineTo(110, hitY + 60)
      ..lineTo(-110, hitY + 60)
      ..close();
    canvas.drawPath(path, _dirt);
    // 마운드
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, releaseY - 25), width: 90, height: 36),
      _dirt,
    );
    // 홈플레이트
    final plate = Path()
      ..moveTo(-18, hitY + 20)
      ..lineTo(18, hitY + 20)
      ..lineTo(18, hitY + 32)
      ..lineTo(0, hitY + 42)
      ..lineTo(-18, hitY + 32)
      ..close();
    canvas.drawPath(plate, _white);
    // 타격 지점: 공이 이 원에 들어올 때 탭
    canvas.drawCircle(const Offset(0, hitY), 22, _zone);
  }
}
