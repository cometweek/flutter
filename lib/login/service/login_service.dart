import 'package:supabase_flutter/supabase_flutter.dart';
import '../../session/service/session_service.dart';

const notConfiguredMessage = '서버 연결 전이에요. Supabase 키를 넣고 실행해 주세요.';

const passwordMin = 8;
final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

/// 사용자에게 보여 줄 한국어 문구를 담은 오류.
class AuthFailure implements Exception {
  final String message;
  const AuthFailure(this.message);

  @override
  String toString() => message;
}

enum SignUpResult { signedIn, confirmEmail }

class LoginService {
  bool get isConfigured => SessionService.hasKeys;

  SupabaseClient _client() {
    if (!isConfigured) throw const AuthFailure(notConfiguredMessage);
    return Supabase.instance.client;
  }

  /// 로그인·인증 메일에서 돌아올 주소(지금 페이지, # 앞까지).
  String get _returnUrl => '${Uri.base.origin}${Uri.base.path}';

  // ───────── 입력 검사 ─────────

  /// 이메일 형식이 맞으면 null, 아니면 오류 문구.
  String? validateEmail(String raw) {
    final email = raw.trim();
    if (email.isEmpty) return '이메일을 입력해 주세요.';
    if (!_emailPattern.hasMatch(email)) return '이메일 형식이 맞지 않아요.';
    return null;
  }

  /// 비밀번호가 8자 이상이면 null, 아니면 오류 문구.
  String? validatePassword(String password) {
    if (password.isEmpty) return '비밀번호를 입력해 주세요.';
    if (password.length < passwordMin) {
      return '비밀번호는 $passwordMin자 이상이어야 해요.';
    }
    return null;
  }

  /// 회원가입 입력 전체를 검사한다. 첫 번째 오류 문구 또는 null.
  String? validateSignUp(String email, String password, String confirm) {
    return validateEmail(email) ??
        validatePassword(password) ??
        (password == confirm ? null : '비밀번호 확인이 일치하지 않아요.');
  }

  // ───────── 인증 ─────────

  String _toKorean(AuthException error) {
    switch (error.code) {
      case 'invalid_credentials':
        return '이메일 또는 비밀번호가 맞지 않아요.';
      case 'email_not_confirmed':
        return '이메일 인증을 먼저 끝내 주세요. 받은 메일의 링크를 눌러 주세요.';
      case 'user_already_exists':
      case 'email_exists':
        return '이미 가입된 이메일이에요. 로그인해 주세요.';
      case 'weak_password':
        return '비밀번호가 너무 쉬워요. 더 길고 복잡하게 정해 주세요.';
      case 'over_email_send_rate_limit':
      case 'over_request_rate_limit':
        return '요청이 많아요. 잠시 후 다시 시도해 주세요.';
      default:
        return '요청을 처리하지 못했어요. 잠시 후 다시 시도해 주세요.';
    }
  }

  Future<void> signInWithEmail(String email, String password) async {
    try {
      await _client()
          .auth
          .signInWithPassword(email: email.trim(), password: password);
    } on AuthException catch (e) {
      throw AuthFailure(_toKorean(e));
    }
  }

  /// 회원가입. 이메일 인증을 켜 둔 프로젝트면 confirmEmail(메일 확인 필요),
  /// 꺼 두었으면 바로 로그인되어 signedIn을 돌려준다.
  Future<SignUpResult> signUpWithEmail(String email, String password) async {
    final AuthResponse res;
    try {
      res = await _client().auth.signUp(
            email: email.trim(),
            password: password,
            emailRedirectTo: _returnUrl,
          );
    } on AuthException catch (e) {
      throw AuthFailure(_toKorean(e));
    }
    // 이미 가입된 이메일이면 Supabase는 오류 대신 identities가 빈 사용자를 돌려준다
    final identities = res.user?.identities;
    if (res.user != null && identities != null && identities.isEmpty) {
      throw const AuthFailure('이미 가입된 이메일이에요. 로그인해 주세요.');
    }
    return res.session != null
        ? SignUpResult.signedIn
        : SignUpResult.confirmEmail;
  }

  /// 구글 로그인 페이지로 이동한다. 돌아오면 supabase_flutter가 ?code= 를 세션으로 바꾼다.
  Future<void> signInWithGoogle() async {
    try {
      await _client()
          .auth
          .signInWithOAuth(OAuthProvider.google, redirectTo: _returnUrl);
    } on AuthException catch (e) {
      throw AuthFailure(_toKorean(e));
    }
  }
}
