import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hello_world/main.dart';
import 'package:hello_world/register/service/register_service.dart';
import 'package:hello_world/session/controller/session_controller.dart';
import 'package:hello_world/session/model/session_model.dart';
import 'package:hello_world/session/service/session_service.dart';

/// Supabase 없이 로그인 상태와 프로필을 흉내 낸다.
class FakeSessionService implements SessionService {
  SessionUser? user;
  final Map<String, ChefProfile> profiles = {};
  bool failSave = false;
  final _changes = StreamController<SessionUser?>.broadcast();

  FakeSessionService({this.user});

  @override
  bool get isConfigured => true;

  @override
  SessionUser? get currentUser => user;

  @override
  Stream<SessionUser?> authChanges() => _changes.stream;

  @override
  Future<ChefProfile?> loadProfile(String userId) async => profiles[userId];

  @override
  Future<void> saveProfile(String userId, ChefProfile profile) async {
    if (failSave) throw Exception('db down');
    profiles[userId] = profile;
  }

  @override
  Future<void> signOut() async {
    user = null;
    _changes.add(null);
  }
}

const _chef = SessionUser(id: 'u1', email: 'chef@wok.kr');

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;

  Future<SessionController> pumpApp(
      WidgetTester tester, FakeSessionService service) async {
    final session = SessionController(service: service);
    await tester.pumpWidget(HelloWorldApp(session: session));
    await tester.pump();
    return session;
  }

  testWidgets('처음 로그인한 셰프는 등록 화면을 거쳐 타이틀로 간다', (tester) async {
    final service = FakeSessionService(user: _chef);
    await pumpApp(tester, service);

    expect(find.text('닉네임을 입력하세요 (예: 불타는웍)'), findsOneWidget);

    // 너무 짧은 닉네임
    await tester.enterText(find.byType(TextField), '웍');
    await tester.tap(find.bySemanticsLabel('주방 입장!'));
    await tester.pump();
    expect(find.text('닉네임은 2자 이상이어야 해요.'), findsOneWidget);

    // 모자를 고르고 등록
    await tester.tap(find.bySemanticsLabel('불타는 반다나'));
    await tester.enterText(find.byType(TextField), ' 불타는웍 ');
    await tester.tap(find.bySemanticsLabel('주방 입장!'));
    await tester.pump();

    expect(service.profiles['u1']!.nickname, '불타는웍');
    expect(service.profiles['u1']!.hat, Hat.bandana);
    expect(find.text('불타는웍 셰프, 어서 오세요.'), findsOneWidget);
    expect(find.text('chef@wok.kr'), findsOneWidget);
  });

  testWidgets('저장에 실패하면 등록 화면에 오류를 띄운다', (tester) async {
    final service = FakeSessionService(user: _chef)..failSave = true;
    await pumpApp(tester, service);

    await tester.enterText(find.byType(TextField), '불타는웍');
    await tester.tap(find.bySemanticsLabel('주방 입장!'));
    await tester.pump();

    expect(find.text('셰프 등록을 저장하지 못했어요. 잠시 후 다시 시도해 주세요.'), findsOneWidget);
  });

  testWidgets('등록을 마친 셰프는 바로 타이틀, 로그아웃하면 로그인 화면', (tester) async {
    final service = FakeSessionService(user: _chef);
    service.profiles['u1'] = const ChefProfile(nickname: '스피드웍', hat: Hat.cap);
    await pumpApp(tester, service);

    expect(find.text('스피드웍 셰프, 어서 오세요.'), findsOneWidget);

    await tester.tap(find.text('로그아웃'));
    await tester.pump();
    await tester.pump();

    expect(find.text('이메일로 로그인'), findsOneWidget);
  });

  test('닉네임은 앞뒤 공백을 빼고 2~12자', () {
    final service = RegisterService();
    expect(service.validateNickname('  웍  '), '닉네임은 2자 이상이어야 해요.');
    expect(service.validateNickname('가나다라마바사아자차카타파'), '닉네임은 12자 이하여야 해요.');
    expect(service.validateNickname('불타는웍'), isNull);
  });
}
