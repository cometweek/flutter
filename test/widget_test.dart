import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:hello_world/main.dart';
import 'package:hello_world/home/page/home_page.dart';
import 'package:hello_world/login/service/login_service.dart';
import 'package:hello_world/feature/model/feature_model.dart';
import 'package:hello_world/feature/service/feature_service.dart';

void main() {
  // 테스트에서는 폰트를 내려받지 않는다.
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('앱은 로그인 화면으로 시작한다', (tester) async {
    await tester.pumpWidget(const HelloWorldApp());
    await tester.pump();

    expect(find.text('셰프 로그인'), findsWidgets); // 테두리용 글자가 겹쳐 있다
    expect(find.text('이메일로 로그인'), findsOneWidget);
    // Supabase 키 없이 실행하면 안내 문구가 보인다.
    expect(find.text(notConfiguredMessage), findsOneWidget);
  });

  testWidgets('나무판 버튼으로 회원가입 모드로 바꾼다', (tester) async {
    await tester.pumpWidget(const HelloWorldApp());
    await tester.pump();

    await tester.tap(find.text('회원가입'));
    await tester.pump();

    expect(find.text('셰프 회원가입'), findsWidgets);
    expect(find.text('비밀번호 확인'), findsOneWidget);
    expect(find.text('구글로 시작하기'), findsOneWidget);
  });

  group('LoginService 입력 검사', () {
    final service = LoginService();

    test('이메일과 비밀번호를 검사한다', () {
      expect(service.validateEmail(''), '이메일을 입력해 주세요.');
      expect(service.validateEmail('chef@wok'), '이메일 형식이 맞지 않아요.');
      expect(service.validateEmail(' chef@wok.kr '), isNull);
      expect(service.validatePassword('1234567'), '비밀번호는 8자 이상이어야 해요.');
      expect(service.validatePassword('12345678'), isNull);
    });

    test('회원가입은 비밀번호 확인까지 검사한다', () {
      expect(service.validateSignUp('chef@wok.kr', '12345678', '12345679'),
          '비밀번호 확인이 일치하지 않아요.');
      expect(service.validateSignUp('chef@wok.kr', '12345678', '12345678'),
          isNull);
    });
  });

  testWidgets('홈 화면에서 카운터가 증가한다', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.pumpAndSettle();

    expect(find.text('0'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('피처 엔지니어링 화면으로 이동해 테이블을 표시한다', (tester) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.table_chart_outlined));
    await tester.pumpAndSettle();

    expect(find.text('나이(Age)'), findsOneWidget);
    expect(find.text('177 (19.9%)'), findsOneWidget);

    // 결측치 필터: Age, Cabin, Embarked만 남는다.
    await tester.tap(find.text('결측치 있음'));
    await tester.pumpAndSettle();
    expect(find.text('운임(Fare)'), findsNothing);
    expect(find.text('객실 번호(Cabin)'), findsOneWidget);
  });

  group('FeatureService', () {
    final service = FeatureService();

    test('사용 여부와 처리방법을 바꾼다', () async {
      var state = await service.fetchInitialData();
      state = service.toggleFeature(state, 'Age', false);
      state = service.setTreatment(state, 'Fare', Treatment.logTransform);

      expect(
          state.features.firstWhere((f) => f.name == 'Age').selected, isFalse);
      expect(state.features.firstWhere((f) => f.name == 'Fare').treatment,
          Treatment.logTransform);
    });

    test('데이터 타입별 처리방법 목록이 다르다', () async {
      final state = await service.fetchInitialData();
      final sex = state.features.firstWhere((f) => f.name == 'Sex');
      final fare = state.features.firstWhere((f) => f.name == 'Fare');

      expect(service.treatmentsFor(sex), contains(Treatment.oneHot));
      expect(service.treatmentsFor(sex), isNot(contains(Treatment.fillMean)));
      expect(service.treatmentsFor(fare), contains(Treatment.standardize));
    });
  });
}
