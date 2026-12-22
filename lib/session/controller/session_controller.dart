import 'dart:async';

import 'package:flutter/foundation.dart';
import '../model/session_model.dart';
import '../service/session_service.dart';

/// 로그인 상태와 셰프 프로필을 들고 있고, 바뀌면 SessionGate가 맞는 화면을 보여 준다.
class SessionController extends ChangeNotifier {
  final SessionService _service;
  StreamSubscription<SessionUser?>? _sub;
  String? _loadedUserId;
  bool _initialized = false;

  SessionController({SessionService? service})
      : _service = service ?? SessionService();

  SessionModel _state = const SessionModel();
  SessionModel get state => _state;

  void _set(SessionModel next) {
    _state = next;
    notifyListeners();
  }

  /// 앱 시작 때 한 번: 세션을 확인하고 로그인 변화를 구독한다.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    if (!_service.isConfigured) {
      _set(const SessionModel(status: AuthStatus.unconfigured));
      return;
    }
    _sub = _service.authChanges().listen(_applyUser);
    await _applyUser(_service.currentUser);
  }

  Future<void> _applyUser(SessionUser? user) async {
    if (user == null) {
      _loadedUserId = null;
      _set(const SessionModel(status: AuthStatus.signedOut));
      return;
    }
    if (_loadedUserId == user.id) return; // 토큰 갱신 등
    _loadedUserId = user.id;
    try {
      final profile = await _service.loadProfile(user.id);
      if (_loadedUserId != user.id) return; // 읽는 사이 로그아웃했다
      _set(SessionModel(
        status: AuthStatus.signedIn,
        user: user,
        profile: profile ?? const ChefProfile(),
      ));
    } catch (_) {
      if (_loadedUserId != user.id) return;
      _set(SessionModel(
        status: AuthStatus.signedIn,
        user: user,
        storageError: '기록을 불러오지 못했어요. 서버 설정(테이블)을 확인해 주세요.',
      ));
    }
  }

  /// 처음 가입한 셰프의 닉네임·모자를 저장한다(닉네임은 미리 검사된 값).
  /// 실패하면 화면에 보여 줄 문구를 담은 [StateError]를 던진다.
  Future<void> completeProfile(String nickname, Hat hat) async {
    final user = _state.user;
    if (user == null) throw StateError('로그인이 필요해요.');
    final profile =
        _state.profile.copyWith(nickname: nickname.trim(), hat: hat);
    try {
      await _service.saveProfile(user.id, profile);
    } catch (_) {
      throw StateError('셰프 등록을 저장하지 못했어요. 잠시 후 다시 시도해 주세요.');
    }
    _set(SessionModel(
        status: AuthStatus.signedIn, user: user, profile: profile));
  }

  Future<void> signOut() async {
    try {
      await _service.signOut();
    } catch (_) {
      // 서버에 알리지 못해도 이 기기에서는 로그아웃한다
    }
    await _applyUser(null);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
