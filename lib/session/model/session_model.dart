/// 앱 전체의 로그인·셰프 정보. 웍앤샷(wok-and-shot)의 store/app-store.ts를 옮겨 왔다.
///
/// loading: 처음 세션 확인 중
/// unconfigured: Supabase 키가 없음(로그인 화면에 안내)
/// signedOut / signedIn: 로그인 여부
enum AuthStatus { loading, unconfigured, signedOut, signedIn }

/// 지금 보여 줄 화면. 로그인 전 → login, 로그인했지만 셰프 등록 전 → register, 둘 다 끝 → title
enum AppStep { loading, login, register, title }

/// 클래식 셰프(tall), 불타는 반다나(bandana), 스피드 캡(cap). DB에는 이름(name) 그대로 저장한다.
enum Hat {
  tall('클래식 셰프'),
  bandana('불타는 반다나'),
  cap('스피드 캡');

  final String label;
  const Hat(this.label);

  static Hat parse(String? raw) =>
      Hat.values.firstWhere((h) => h.name == raw, orElse: () => Hat.tall);
}

/// 로그인한 사용자.
class SessionUser {
  final String id;
  final String? email;

  const SessionUser({required this.id, this.email});
}

/// profiles 테이블 한 줄. 닉네임이 비어 있으면 아직 셰프 등록 전이다.
class ChefProfile {
  final String nickname;
  final Hat hat;
  final int coins;

  const ChefProfile({this.nickname = '', this.hat = Hat.tall, this.coins = 0});

  ChefProfile copyWith({String? nickname, Hat? hat, int? coins}) {
    return ChefProfile(
      nickname: nickname ?? this.nickname,
      hat: hat ?? this.hat,
      coins: coins ?? this.coins,
    );
  }
}

class SessionModel {
  final AuthStatus status;
  final SessionUser? user;
  final ChefProfile profile;

  /// 저장소 읽기·쓰기 실패 문구(화면에 띄운다).
  final String? storageError;

  const SessionModel({
    this.status = AuthStatus.loading,
    this.user,
    this.profile = const ChefProfile(),
    this.storageError,
  });

  String? get email => user?.email;

  /// 셰프 등록(닉네임)까지 마쳤는지.
  bool get hasProfile => profile.nickname.isNotEmpty;

  AppStep get step {
    switch (status) {
      case AuthStatus.loading:
        return AppStep.loading;
      case AuthStatus.unconfigured:
      case AuthStatus.signedOut:
        return AppStep.login;
      case AuthStatus.signedIn:
        return hasProfile ? AppStep.title : AppStep.register;
    }
  }
}
