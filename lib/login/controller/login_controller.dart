import 'package:flutter/foundation.dart';
import '../model/login_model.dart';
import '../service/login_service.dart';

class LoginController extends ChangeNotifier {
  final LoginService _service;
  bool _disposed = false;

  LoginController({LoginService? service})
      : _service = service ?? LoginService() {
    _state = LoginModel(message: _notConfigured);
  }

  late LoginModel _state;

  LoginModel get state => _state;

  LoginMessage? get _notConfigured => _service.isConfigured
      ? null
      : const LoginMessage(MessageKind.info, notConfiguredMessage);

  void switchMode() {
    final next =
        _state.mode == LoginMode.signin ? LoginMode.signup : LoginMode.signin;
    _state = LoginModel(mode: next, message: _notConfigured);
    notifyListeners();
  }

  /// 입력을 고치면 빨간 오류는 지운다.
  void onInputChanged() {
    if (_state.message?.isError ?? false) {
      _state = _state.copyWith(clearMessage: true);
      notifyListeners();
    }
  }

  void _show(MessageKind kind, String text) {
    _state = _state.copyWith(message: LoginMessage(kind, text));
    notifyListeners();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_state.busy) return;
    if (!_service.isConfigured) {
      _show(MessageKind.error, notConfiguredMessage);
      return;
    }
    _state = _state.copyWith(busy: true);
    notifyListeners();
    try {
      await action();
    } on AuthFailure catch (e) {
      _show(MessageKind.error, e.message);
    } catch (_) {
      _show(MessageKind.error, '요청을 처리하지 못했어요. 잠시 후 다시 시도해 주세요.');
    } finally {
      _state = _state.copyWith(busy: false);
      notifyListeners();
    }
  }

  /// 이메일 로그인·회원가입. 회원가입 후 메일 인증이 필요하면 true를 돌려줘
  /// 화면이 비밀번호 칸을 비우게 한다.
  Future<bool> submit({
    required String email,
    required String password,
    required String confirm,
  }) async {
    final problem = _state.mode == LoginMode.signin
        ? (_service.validateEmail(email) ?? _service.validatePassword(password))
        : _service.validateSignUp(email, password, confirm);
    if (problem != null) {
      _show(MessageKind.error, problem);
      return false;
    }

    var needsConfirm = false;
    await _run(() async {
      if (_state.mode == LoginMode.signin) {
        await _service.signInWithEmail(email, password);
        return; // 화면 이동은 로그인 상태가 바뀌면 SessionGate가 한다
      }
      final result = await _service.signUpWithEmail(email, password);
      if (result == SignUpResult.confirmEmail) {
        needsConfirm = true;
        _state = const LoginModel(
          mode: LoginMode.signin,
          message: LoginMessage(
            MessageKind.info,
            '인증 메일을 보냈어요. 메일의 링크를 누른 뒤 로그인해 주세요.',
          ),
        );
      }
    });
    return needsConfirm;
  }

  Future<void> signInWithGoogle() => _run(_service.signInWithGoogle);

  // 로그인되면 SessionGate가 이 화면을 치우므로, 그 뒤에 오는 알림은 버린다.
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
