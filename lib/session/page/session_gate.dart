import 'package:flutter/material.dart';
import '../../common/widget/kitchen_widgets.dart';
import '../../login/page/login_page.dart';
import '../../register/page/register_page.dart';
import '../../title/page/title_page.dart';
import '../controller/session_controller.dart';
import '../model/session_model.dart';

/// 지금 단계의 화면만 보여 준다(원본 app.tsx의 Gate).
/// 로그인 전 → 로그인, 로그인했지만 셰프 등록 전 → 셰프 등록, 둘 다 끝 → 타이틀.
class SessionGate extends StatelessWidget {
  final SessionController session;

  const SessionGate({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        switch (session.state.step) {
          case AppStep.loading:
            // 처음 세션을 확인하는 동안은 빈 무대만 보인다
            return const Scaffold(backgroundColor: letterboxColor);
          case AppStep.login:
            return const LoginPage(key: ValueKey('login'));
          case AppStep.register:
            return RegisterPage(
                key: const ValueKey('register'), session: session);
          case AppStep.title:
            return TitlePage(key: const ValueKey('title'), session: session);
        }
      },
    );
  }
}
