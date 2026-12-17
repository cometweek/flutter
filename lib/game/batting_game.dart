import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';

import 'batting_world.dart';
import 'config.dart';

class BattingGame extends FlameGame<BattingWorld> {
  BattingGame({BattingWorld? world})
      : super(
          world: world ?? BattingWorld(),
          camera: CameraComponent.withFixedResolution(
            width: gameWidth,
            height: gameHeight,
          ),
        );

  /// 잔디색
  @override
  Color backgroundColor() => const Color(0xFF2E7D4F);
}
