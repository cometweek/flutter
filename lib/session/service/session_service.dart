import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/session_model.dart';

/// Supabase 접속 정보. 실행할 때 넣는다:
///   flutter run -d chrome --web-port 8080 --dart-define-from-file=env.json
/// env.json은 env.example.json을 복사해서 만든다(git에는 올라가지 않는다).
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

/// 세션 확인과 셰프 프로필(profiles 테이블) 읽기·쓰기.
/// 테이블 구조는 wok-and-shot/supabase/schema.sql을 따른다.
class SessionService {
  /// main()에서 한 번 부른다. 키가 없으면 아무것도 하지 않는다.
  static Future<void> initialize() async {
    if (!hasKeys) return;
    await Supabase.initialize(
        url: supabaseUrl, publishableKey: supabaseAnonKey);
  }

  static bool get hasKeys =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  bool get isConfigured => hasKeys;

  SupabaseClient get _db => Supabase.instance.client;

  static SessionUser? _toUser(Session? session) {
    final user = session?.user;
    return user == null ? null : SessionUser(id: user.id, email: user.email);
  }

  /// 지금 로그인한 사용자. 구글 로그인에서 막 돌아왔다면 교환이 끝난 뒤의 사용자다.
  SessionUser? get currentUser =>
      isConfigured ? _toUser(_db.auth.currentSession) : null;

  /// 로그인 상태가 바뀔 때마다 사용자(로그아웃이면 null)를 보낸다.
  Stream<SessionUser?> authChanges() {
    if (!isConfigured) return const Stream.empty();
    return _db.auth.onAuthStateChange.map((data) => _toUser(data.session));
  }

  /// 셰프 프로필. 아직 없으면(셰프 등록 전) null.
  Future<ChefProfile?> loadProfile(String userId) async {
    final row = await _db
        .from('profiles')
        .select('nickname, hat, coins')
        .eq('id', userId)
        .maybeSingle();
    if (row == null) return null;
    return ChefProfile(
      nickname: (row['nickname'] as String?) ?? '',
      hat: Hat.parse(row['hat'] as String?),
      coins: (row['coins'] as num?)?.toInt() ?? 0,
    );
  }

  Future<void> saveProfile(String userId, ChefProfile profile) async {
    await _db.from('profiles').upsert({
      'id': userId,
      'nickname': profile.nickname.trim(),
      'hat': profile.hat.name,
      'coins': profile.coins,
    });
  }

  Future<void> signOut() => _db.auth.signOut();
}
