import 'package:flame/components.dart';
import 'package:flame/events.dart';

import 'batting_game.dart';
import 'components/ball.dart';
import 'components/batter.dart';
import 'components/field_background.dart';
import 'components/hud.dart';
import 'components/judge_text.dart';
import 'components/pitcher.dart';
import 'config.dart';
import 'judge.dart';
import 'pitch.dart';

/// 한 판의 규칙: 60초 동안 화면 아무 데나 탭해서 친다.
/// 헛스윙이나 그냥 보낸 공은 스트라이크, 3스트라이크면 1아웃, 3아웃이면 끝.
class BattingWorld extends World
    with TapCallbacks, HasGameReference<BattingGame> {
  BattingWorld({PitchMaker? pitchMaker})
      : pitchMaker = pitchMaker ?? PitchMaker();

  final PitchMaker pitchMaker;

  late final Pitcher pitcher;
  late final Batter batter;
  late final Hud hud;

  Ball? currentBall;
  double elapsed = 0;
  double _nextPitchIn = pitchGap;
  int score = 0;
  int strikes = 0;
  int outs = 0;
  bool isGameOver = false;

  double get timeLeft => (roundSeconds - elapsed).clamp(0, roundSeconds);

  @override
  Future<void> onLoad() async {
    add(FieldBackground());
    pitcher = Pitcher()..position = Vector2(0, releaseY - 30);
    batter = Batter()..position = Vector2(-40, hitY);
    addAll([pitcher, batter]);

    hud = Hud();
    game.camera.viewport.add(hud);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isGameOver) return;

    elapsed += dt;
    hud.updateTime(timeLeft);
    if (timeLeft <= 0) {
      gameOver();
      return;
    }

    if (currentBall == null) {
      _nextPitchIn -= dt;
      if (_nextPitchIn <= 0) throwPitch();
    }
  }

  void throwPitch() {
    final ball = Ball(pitchMaker.next(elapsed), onPassed: _onBallPassed);
    currentBall = ball;
    pitcher.throwAnimation();
    add(ball);
  }

  /// 화면 어디를 탭해도 스윙한다(한 손 조작).
  @override
  void onTapDown(TapDownEvent event) {
    if (isGameOver) {
      restart();
      return;
    }
    swing();
  }

  void swing() {
    batter.swingAnimation();
    final ball = currentBall;
    if (ball == null || ball.isResolved) return;

    final result = judgeSwing(ball.timingError);
    if (result == SwingResult.miss) {
      ball.isResolved = true; // 공은 계속 날아가서 포수 쪽으로 빠진다
      _addStrike(result.label);
      return;
    }

    ball.hit(result);
    _finishPitch();
    if (result == SwingResult.foul) {
      if (strikes < maxStrikes - 1) strikes++;
    } else {
      score += result.score;
      strikes = 0;
    }
    hud.updateCount(score: score, strikes: strikes, outs: outs);
    add(JudgeText(result.label));
  }

  void _onBallPassed(Ball ball) {
    if (!ball.isResolved) {
      ball.isResolved = true;
      _addStrike('스트라이크');
    }
    _finishPitch();
  }

  void _addStrike(String label) {
    strikes++;
    if (strikes >= maxStrikes) {
      strikes = 0;
      outs++;
      label = '삼진 아웃';
    }
    hud.updateCount(score: score, strikes: strikes, outs: outs);
    add(JudgeText(label));
    if (outs >= maxOuts) gameOver();
  }

  void _finishPitch() {
    currentBall = null;
    _nextPitchIn = pitchGap;
  }

  void gameOver() {
    if (isGameOver) return;
    isGameOver = true;
    currentBall?.removeFromParent();
    currentBall = null;
    hud.showGameOver(score);
  }

  void restart() {
    children.whereType<Ball>().forEach((b) => b.removeFromParent());
    currentBall = null;
    elapsed = 0;
    _nextPitchIn = pitchGap;
    score = 0;
    strikes = 0;
    outs = 0;
    isGameOver = false;
    hud.reset();
  }
}
