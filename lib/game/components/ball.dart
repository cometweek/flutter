import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

import '../config.dart';
import '../judge.dart';
import '../pitch.dart';

/// 투수 손에서 타자 쪽으로 오는 공.
/// 맞으면 위로 날아가고, 놓치면 아래로 빠진 뒤 [onPassed]를 부른다.
class Ball extends CircleComponent {
  Ball(this.pitch, {required this.onPassed})
      : super(
          radius: 7,
          anchor: Anchor.center,
          position: Vector2(0, releaseY),
          paint: Paint()..color = const Color(0xFFFFFFFF),
        );

  final Pitch pitch;
  final void Function(Ball ball) onPassed;

  double _elapsed = 0;
  bool isResolved = false; // 스윙 판정이 끝났는지
  Vector2? _flyVelocity; // 맞은 뒤 날아가는 속도

  /// 지금 치면 몇 초 빠르거나 늦은지(음수=빠름, 양수=늦음)
  double get timingError => _elapsed - pitch.flightTime;

  final _seamPaint = Paint()
    ..color = const Color(0xFFD64545)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.2;

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;

    final fly = _flyVelocity;
    if (fly != null) {
      position += fly * dt;
      fly.y += 600 * dt; // 중력
      if (position.y < -halfH - 40 || position.x.abs() > halfW + 40) {
        removeFromParent();
      }
      return;
    }

    final p = pitch.progressAt(_elapsed);
    position.y = releaseY + (hitY - releaseY) * p;
    // 커브는 끝에서 휘도록 p의 제곱만큼 옆으로 민다
    position.x = pitch.breakX * min(p, 1.2) * min(p, 1.2);
    // 가까이 올수록 크게 보여서 원근감을 준다
    scale = Vector2.all(0.6 + 0.6 * p.clamp(0, 1));

    if (position.y > hitY + 80) {
      removeFromParent();
      onPassed(this);
    }
  }

  void hit(SwingResult result) {
    isResolved = true;
    final rnd = Random();
    _flyVelocity = switch (result) {
      SwingResult.homeRun => Vector2(rnd.nextDouble() * 160 - 80, -900),
      SwingResult.hit => Vector2(rnd.nextDouble() * 400 - 200, -650),
      _ => Vector2(rnd.nextBool() ? 420 : -420, -300), // 파울은 옆으로
    };
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    canvas.drawArc(Rect.fromLTWH(-3, 1, 10, 12), -1.2, 2.4, false, _seamPaint);
  }
}
