/// 게임 화면 크기(논리 좌표). 어떤 폰에서도 이 비율로 맞춰 그린다.
const double gameWidth = 360;
const double gameHeight = 640;

/// 월드 좌표는 화면 가운데가 (0, 0)이다.
const double halfW = gameWidth / 2;
const double halfH = gameHeight / 2;

/// 투수가 공을 놓는 높이와 타자가 치는 높이
const double releaseY = -200;
const double hitY = 220;

/// 한 판 길이(초)와 아웃 수
const double roundSeconds = 60;
const int maxStrikes = 3;
const int maxOuts = 3;

/// 공이 손을 떠나 타격 지점까지 가는 시간(초). 시간이 갈수록 짧아진다.
const double slowestFlight = 1.10;
const double fastestFlight = 0.55;

/// 다음 공까지 쉬는 시간(초)
const double pitchGap = 1.0;

/// 변화구가 섞이기 시작하는 시간(초)
const double breakingBallsFrom = 15;

/// 타이밍 판정 폭(초). 공이 타격 지점에 도착한 순간과 탭한 순간의 차이.
const double homeRunWindow = 0.035;
const double hitWindow = 0.080;
const double foulWindow = 0.130;

/// 점수
const int homeRunScore = 3;
const int hitScore = 1;
