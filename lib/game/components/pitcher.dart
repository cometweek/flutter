import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/painting.dart';

/// 투수. 던질 때 살짝 앞으로 숙인다.
class Pitcher extends PositionComponent {
  Pitcher() : super(size: Vector2(40, 50), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    add(CircleComponent(
      radius: 9,
      position: Vector2(20, 8),
      anchor: Anchor.center,
      paint: Paint()..color = const Color(0xFFF2D2B6),
    ));
    add(RectangleComponent(
      size: Vector2(22, 28),
      position: Vector2(20, 32),
      anchor: Anchor.center,
      paint: Paint()..color = const Color(0xFF1F4E9B),
    ));
  }

  void throwAnimation() {
    add(SequenceEffect([
      ScaleEffect.to(Vector2(1.15, 0.9), EffectController(duration: 0.08)),
      ScaleEffect.to(Vector2.all(1), EffectController(duration: 0.12)),
    ]));
  }
}
