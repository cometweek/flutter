/// 로그인 화면 상태. 웍앤샷(wok-and-shot)의 login-screen.tsx를 옮겨 왔다.
enum LoginMode { signin, signup }

enum MessageKind { error, info }

class LoginMessage {
  final MessageKind kind;
  final String text;

  const LoginMessage(this.kind, this.text);

  bool get isError => kind == MessageKind.error;
}

/// 모드별 문구.
class LoginCopy {
  final String sign;
  final String title;
  final String boardHint;
  final String boardAction;
  final String google;

  const LoginCopy({
    required this.sign,
    required this.title,
    required this.boardHint,
    required this.boardAction,
    required this.google,
  });

  static const Map<LoginMode, LoginCopy> byMode = {
    LoginMode.signin: LoginCopy(
      sign: '셰프 로그인',
      title: '이메일로 로그인',
      boardHint: '처음 오셨나요?',
      boardAction: '회원가입',
      google: '구글로 로그인',
    ),
    LoginMode.signup: LoginCopy(
      sign: '셰프 회원가입',
      title: '새 계정 만들기',
      boardHint: '계정이 있나요?',
      boardAction: '로그인',
      google: '구글로 시작하기',
    ),
  };
}

/// 시안(1344×756) 좌표로 잡은 세로 위치. 회원가입은 비밀번호 확인 칸이 하나 더 있어 조금 촘촘하다.
class LoginLayout {
  final List<double> fields;
  final double message;
  final double google;

  const LoginLayout(this.fields, this.message, this.google);

  static const Map<LoginMode, LoginLayout> byMode = {
    LoginMode.signin: LoginLayout([232, 304], 380, 446),
    LoginMode.signup: LoginLayout([226, 294, 362], 436, 476),
  };
}

class LoginModel {
  final LoginMode mode;
  final LoginMessage? message;
  final bool busy;

  const LoginModel({
    this.mode = LoginMode.signin,
    this.message,
    this.busy = false,
  });

  LoginCopy get copy => LoginCopy.byMode[mode]!;
  LoginLayout get layout => LoginLayout.byMode[mode]!;

  LoginModel copyWith({
    LoginMode? mode,
    LoginMessage? message,
    bool clearMessage = false,
    bool? busy,
  }) {
    return LoginModel(
      mode: mode ?? this.mode,
      message: clearMessage ? null : (message ?? this.message),
      busy: busy ?? this.busy,
    );
  }
}
