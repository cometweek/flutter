import 'package:flutter/material.dart';
import 'session/controller/session_controller.dart';
import 'session/page/session_gate.dart';
import 'session/service/session_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SessionService.initialize();
  runApp(const HelloWorldApp());
}

class HelloWorldApp extends StatefulWidget {
  /// 테스트에서 가짜 세션을 넣을 때 쓴다.
  final SessionController? session;

  const HelloWorldApp({super.key, this.session});

  @override
  State<HelloWorldApp> createState() => _HelloWorldAppState();
}

class _HelloWorldAppState extends State<HelloWorldApp> {
  late final SessionController _session;

  @override
  void initState() {
    super.initState();
    _session = (widget.session ?? SessionController())..initialize();
  }

  @override
  void dispose() {
    if (widget.session == null) _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '웍앤샷',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      // 로그인 → 셰프 등록 → 타이틀 중 지금 단계의 화면을 보여 준다.
      home: SessionGate(session: _session),
    );
  }
}
