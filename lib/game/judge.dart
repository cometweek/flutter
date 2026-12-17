import 'config.dart';

enum SwingResult { homeRun, hit, foul, miss }

extension SwingResultLabel on SwingResult {
  String get label => switch (this) {
        SwingResult.homeRun => '홈런!',
        SwingResult.hit => '안타',
        SwingResult.foul => '파울',
        SwingResult.miss => '헛스윙',
      };

  int get score => switch (this) {
        SwingResult.homeRun => homeRunScore,
        SwingResult.hit => hitScore,
        _ => 0,
      };
}

/// [timingError] = 탭한 시각 - 공이 타격 지점에 도착한 시각(초).
/// 음수면 빨리 친 것, 양수면 늦게 친 것.
SwingResult judgeSwing(double timingError) {
  final e = timingError.abs();
  if (e <= homeRunWindow) return SwingResult.homeRun;
  if (e <= hitWindow) return SwingResult.hit;
  if (e <= foulWindow) return SwingResult.foul;
  return SwingResult.miss;
}
