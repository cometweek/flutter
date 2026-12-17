import 'dart:math';

import 'config.dart';

enum PitchType { fastball, curve, changeup }

/// 공 하나의 성질. 구종과 도착 시간만 정하면 궤적은 Ball이 계산한다.
class Pitch {
  const Pitch(this.type, this.flightTime, {this.breakX = 0});

  final PitchType type;
  final double flightTime; // 타격 지점까지 걸리는 시간(초)
  final double breakX; // 커브가 옆으로 휘는 폭(픽셀)

  /// 시작부터 [elapsed]초 뒤의 진행도(0=투수 손, 1=타격 지점).
  /// 체인지업은 처음엔 빠르다가 느려져서 타이밍을 뺏는다.
  double progressAt(double elapsed) {
    final p = elapsed / flightTime;
    if (type != PitchType.changeup || p >= 1) return p;
    return 1 - pow(1 - p, 1.6).toDouble();
  }
}

/// 경과 시간에 따라 점점 어려운 공을 던진다.
class PitchMaker {
  PitchMaker([Random? random]) : _random = random ?? Random();

  final Random _random;

  Pitch next(double gameElapsed) {
    final level = (gameElapsed / roundSeconds).clamp(0.0, 1.0);
    final flight = slowestFlight - (slowestFlight - fastestFlight) * level;

    if (gameElapsed < breakingBallsFrom) {
      return Pitch(PitchType.fastball, flight);
    }
    final roll = _random.nextDouble();
    if (roll < 0.3) {
      final side = _random.nextBool() ? 1 : -1;
      return Pitch(PitchType.curve, flight * 1.1, breakX: side * 70.0);
    }
    if (roll < 0.5) {
      return Pitch(PitchType.changeup, flight * 1.25);
    }
    return Pitch(PitchType.fastball, flight);
  }
}
