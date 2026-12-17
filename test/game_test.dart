import 'dart:math';

import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_hand_batting/game/batting_game.dart';
import 'package:one_hand_batting/game/batting_world.dart';
import 'package:one_hand_batting/game/config.dart';
import 'package:one_hand_batting/game/judge.dart';
import 'package:one_hand_batting/game/pitch.dart';

BattingGame _newGame() =>
    BattingGame(world: BattingWorld(pitchMaker: PitchMaker(Random(1))));

/// 1/120초씩 [seconds]만큼 게임을 진행한다.
Future<void> _run(BattingGame game, double seconds) async {
  const step = 1 / 120;
  for (var t = 0.0; t < seconds; t += step) {
    game.updateTree(step);
    await game.ready();
  }
}

void main() {
  group('타이밍 판정', () {
    test('차이가 작을수록 좋은 결과', () {
      expect(judgeSwing(0), SwingResult.homeRun);
      expect(judgeSwing(-0.06), SwingResult.hit);
      expect(judgeSwing(0.1), SwingResult.foul);
      expect(judgeSwing(-0.3), SwingResult.miss);
    });
  });

  group('투구', () {
    test('처음 15초는 직구만, 시간이 갈수록 빨라진다', () {
      final maker = PitchMaker(Random(1));
      for (var i = 0; i < 20; i++) {
        expect(maker.next(5).type, PitchType.fastball);
      }
      expect(maker.next(0).flightTime, slowestFlight);
      expect(
        maker.next(59).flightTime,
        lessThan(maker.next(0).flightTime),
      );
    });

    test('체인지업도 도착 시각에는 타격 지점에 온다', () {
      const pitch = Pitch(PitchType.changeup, 1.0);
      expect(pitch.progressAt(1.0), closeTo(1, 1e-9));
      expect(pitch.progressAt(0.5), greaterThan(0.5)); // 처음엔 빠르다
    });
  });

  testWithGame<BattingGame>('딱 맞춰 치면 홈런 3점', _newGame, (game) async {
    await game.ready();
    final world = game.world;
    await _run(game, pitchGap + 0.01);
    final ball = world.currentBall!;
    await _run(game, ball.pitch.flightTime - 0.01);
    expect(judgeSwing(ball.timingError), SwingResult.homeRun);
    world.swing();
    expect(world.score, homeRunScore);
    expect(world.currentBall, isNull);
  });

  testWithGame<BattingGame>('공을 그냥 보내면 스트라이크, 3번이면 아웃',
      _newGame, (game) async {
    await game.ready();
    final world = game.world;
    await _run(game, 1.5);
    expect(world.strikes, 0);
    await _run(game, 1.5); // 첫 공이 지나감
    expect(world.strikes, 1);
    await _run(game, 6); // 두 공 더
    expect(world.outs, 1);
    expect(world.strikes, 0);
  });

  testWithGame<BattingGame>('60초가 지나면 경기 종료, 탭하면 다시 시작',
      _newGame, (game) async {
    await game.ready();
    final world = game.world;
    // 공을 계속 쳐서 아웃 없이 시간만 보낸다
    for (var guard = 0; guard < 2000 && !world.isGameOver; guard++) {
      await _run(game, 0.05);
      final ball = world.currentBall;
      if (ball != null && !ball.isResolved && ball.timingError > -0.02) {
        world.swing();
      }
    }
    expect(world.isGameOver, isTrue);
    expect(world.outs, 0);
    expect(world.score, greaterThan(0));
    world.restart();
    expect(world.isGameOver, isFalse);
    expect(world.score, 0);
  });
}
