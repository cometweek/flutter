import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/painting.dart';

import '../config.dart';

/// "홈런!", "헛스윙" 같은 판정 글자를 잠깐 띄웠다가 지운다.
class JudgeText extends TextComponent {
  JudgeText(String label)
      : super(
          text: label,
          anchor: Anchor.center,
          position: Vector2(0, hitY - 90),
          textRenderer: TextPaint(
            style: const TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.bold,
              color: Color(0xFFFFF4C2),
            ),
          ),
        );

  @override
  Future<void> onLoad() async {
    add(SequenceEffect([
      MoveByEffect(Vector2(0, -40), EffectController(duration: 0.6)),
      RemoveEffect(),
    ]));
  }
}
