import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

import '../config.dart';

/// 점수·남은 시간·볼카운트·게임 오버. 카메라 뷰포트에 붙어 있어서
/// 화면 좌표(0~360, 0~640)를 쓴다.
class Hud extends PositionComponent {
  Hud() : super(size: Vector2(gameWidth, gameHeight));

  static final _style = TextPaint(
    style: const TextStyle(fontSize: 20, color: Color(0xFFFFFFFF)),
  );
  static final _bigStyle = TextPaint(
    style: const TextStyle(fontSize: 30, color: Color(0xFFFFFFFF)),
  );

  late final TextComponent _score;
  late final TextComponent _time;
  late final TextComponent _count;
  TextComponent? _gameOver;

  @override
  Future<void> onLoad() async {
    _score = TextComponent(
      text: '점수 0',
      position: Vector2(16, 16),
      textRenderer: _style,
    );
    _time = TextComponent(
      text: '${roundSeconds.toInt()}초',
      position: Vector2(gameWidth - 16, 16),
      anchor: Anchor.topRight,
      textRenderer: _style,
    );
    _count = TextComponent(
      text: _countText(0, 0),
      position: Vector2(16, 46),
      textRenderer: _style,
    );
    addAll([_score, _time, _count]);
  }

  String _countText(int strikes, int outs) =>
      'S ${'●' * strikes}${'○' * (maxStrikes - 1 - strikes).clamp(0, maxStrikes)}'
      '   O ${'●' * outs}${'○' * (maxOuts - outs).clamp(0, maxOuts)}';

  void updateTime(double left) => _time.text = '${left.ceil()}초';

  void updateCount({
    required int score,
    required int strikes,
    required int outs,
  }) {
    _score.text = '점수 $score';
    _count.text = _countText(strikes, outs);
  }

  void showGameOver(int score) {
    _gameOver = TextComponent(
      text: '경기 종료\n점수 $score\n탭해서 다시 하기',
      position: size / 2,
      anchor: Anchor.center,
      textRenderer: _bigStyle,
    );
    add(_gameOver!);
  }

  void reset() {
    _gameOver?.removeFromParent();
    _gameOver = null;
    updateTime(roundSeconds);
    updateCount(score: 0, strikes: 0, outs: 0);
  }
}
