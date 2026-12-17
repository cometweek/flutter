import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/painting.dart';

/// 타자. 지금은 머리와 방망이만 선으로 그렸고, 3일차에 그림으로 바꾼다.
class Batter extends PositionComponent {
  Batter() : super(size: Vector2(60, 80), anchor: Anchor.center);

  late final _Bat _bat;

  @override
  Future<void> onLoad() async {
    add(CircleComponent(
      radius: 12,
      position: Vector2(30, 10),
      anchor: Anchor.center,
      paint: Paint()..color = const Color(0xFFF2D2B6),
    ));
    _bat = _Bat()..position = Vector2(34, 30);
    add(_bat);
  }

  void swingAnimation() {
    _bat.children.whereType<Effect>().forEach((e) => e.removeFromParent());
    _bat.angle = -pi / 3;
    _bat.add(SequenceEffect([
      RotateEffect.to(pi * 0.55, EffectController(duration: 0.08)),
      RotateEffect.to(-pi / 3, EffectController(duration: 0.18)),
    ]));
  }
}

class _Bat extends RectangleComponent {
  _Bat()
      : super(
          size: Vector2(70, 8),
          anchor: Anchor.centerLeft,
          angle: -pi / 3,
          paint: Paint()..color = const Color(0xFFC08A4B),
        );
}
