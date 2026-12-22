import '../../session/model/session_model.dart';

/// 셰프 등록 화면 상태. 웍앤샷(wok-and-shot)의 register-screen.tsx를 옮겨 왔다.
class RegisterModel {
  final Hat hat;
  final String? error;
  final bool busy;

  const RegisterModel({
    this.hat = Hat.cap, // 시안에서 선택된 모자
    this.error,
    this.busy = false,
  });

  RegisterModel copyWith({
    Hat? hat,
    String? error,
    bool clearError = false,
    bool? busy,
  }) {
    return RegisterModel(
      hat: hat ?? this.hat,
      error: clearError ? null : (error ?? this.error),
      busy: busy ?? this.busy,
    );
  }
}

/// 모자 카드 그림과 시안 위 가로 위치.
class HatCard {
  final Hat hat;
  final double left;

  const HatCard(this.hat, this.left);

  String get onAsset => 'assets/login/card-${hat.name}-on.png';
  String get offAsset => 'assets/login/card-${hat.name}-off.png';

  static const all = [
    HatCard(Hat.tall, 732),
    HatCard(Hat.bandana, 898),
    HatCard(Hat.cap, 1065),
  ];
}
