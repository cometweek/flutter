import 'package:flutter/foundation.dart';
import '../../session/controller/session_controller.dart';
import '../../session/model/session_model.dart';
import '../model/register_model.dart';
import '../service/register_service.dart';

class RegisterController extends ChangeNotifier {
  final SessionController _session;
  final RegisterService _service;
  bool _disposed = false;

  RegisterController({
    required SessionController session,
    RegisterService? service,
  })  : _session = session,
        _service = service ?? RegisterService();

  RegisterModel _state = const RegisterModel();
  RegisterModel get state => _state;

  void _set(RegisterModel next) {
    _state = next;
    notifyListeners();
  }

  void selectHat(Hat hat) => _set(_state.copyWith(hat: hat));

  /// 입력을 고치면 오류는 지운다.
  void onInputChanged() {
    if (_state.error != null) _set(_state.copyWith(clearError: true));
  }

  /// 셰프 등록. 마치면 SessionGate가 알아서 타이틀 화면으로 보낸다.
  Future<void> submit(String nickname) async {
    final problem = _service.validateNickname(nickname);
    _set(problem == null
        ? _state.copyWith(clearError: true)
        : _state.copyWith(error: problem));
    if (problem != null || _state.busy) return;

    _set(_state.copyWith(busy: true));
    try {
      await _session.completeProfile(nickname, _state.hat);
    } on StateError catch (e) {
      _set(_state.copyWith(error: e.message, busy: false));
    } catch (_) {
      _set(_state.copyWith(error: '셰프 등록을 저장하지 못했어요.', busy: false));
    }
  }

  Future<void> signOut() => _session.signOut();

  // 등록되면 SessionGate가 이 화면을 치우므로, 그 뒤에 오는 알림은 버린다.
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
