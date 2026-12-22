import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../common/widget/kitchen_widgets.dart';
import '../controller/login_controller.dart';
import '../model/login_model.dart';

/// 로그인 화면 — 이메일 로그인·회원가입, 구글 로그인.
/// 웍앤샷(wok-and-shot)의 login-screen.tsx를 옮겨 왔다.
/// 로그인되면 SessionGate가 처음 가입한 셰프는 셰프 등록, 아니면 타이틀 화면으로 보낸다.
class LoginPage extends StatefulWidget {
  final LoginController? controller;

  const LoginPage({super.key, this.controller});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final LoginController _controller;
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? LoginController();
  }

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _clearPasswords() {
    _password.clear();
    _confirm.clear();
  }

  void _switchMode() {
    _clearPasswords();
    _controller.switchMode();
  }

  Future<void> _submit() async {
    final needsConfirm = await _controller.submit(
      email: _email.text,
      password: _password.text,
      confirm: _confirm.text,
    );
    if (needsConfirm && mounted) _clearPasswords();
  }

  @override
  Widget build(BuildContext context) {
    return GameStage(
      backdrop: 'assets/login/background-login.jpg',
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => _buildStage(_controller.state),
      ),
    );
  }

  Widget _buildStage(LoginModel state) {
    final copy = state.copy;
    final layout = state.layout;
    final message = state.message;
    final invalid = message?.isError ?? false;
    final signup = state.mode == LoginMode.signup;

    final fields = <_FieldSpec>[
      _FieldSpec(
        key: 'email',
        controller: _email,
        hint: '이메일 (예: chef@wok.kr)',
        keyboard: TextInputType.emailAddress,
        autofill: AutofillHints.email,
      ),
      _FieldSpec(
        key: 'password',
        controller: _password,
        hint: signup ? '비밀번호 (8자 이상)' : '비밀번호',
        obscure: true,
        autofill: signup ? AutofillHints.newPassword : AutofillHints.password,
      ),
      if (signup)
        _FieldSpec(
          key: 'confirm',
          controller: _confirm,
          hint: '비밀번호 확인',
          obscure: true,
          autofill: AutofillHints.newPassword,
        ),
    ];

    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset('assets/login/background-login.jpg',
              fit: BoxFit.fill),
        ),

        // 간판 글자: 크림색 글자 + 진한 갈색 테두리
        Positioned(
          left: 842,
          top: 50,
          width: 282,
          height: 54,
          child: Center(child: _OutlinedText(copy.sign)),
        ),

        // 종이 위 제목
        Positioned(
          left: 746,
          top: 198,
          child: Row(
            children: [
              Image.asset('assets/login/icon-pencil.png', width: 40),
              const SizedBox(width: 8),
              Text(copy.title, style: jua(30)),
            ],
          ),
        ),

        // 입력칸: 시안에서 떼어 낸 틀 그림 + 그 안의 실제 입력칸
        AutofillGroup(
          child: Stack(
            children: [
              for (var i = 0; i < fields.length; i++)
                Positioned(
                  key: ValueKey('field-${fields[i].key}'),
                  left: 740,
                  top: layout.fields[i],
                  width: 494,
                  height: 70,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.asset('assets/login/input-frame.png',
                            fit: BoxFit.fill),
                      ),
                      Positioned(
                        left: 14,
                        top: 12,
                        width: 466,
                        height: 46,
                        child: KitchenTextBox(
                          controller: fields[i].controller,
                          hint: fields[i].hint,
                          obscure: fields[i].obscure,
                          keyboard: fields[i].keyboard,
                          autofill: fields[i].autofill,
                          autofocus: i == 0,
                          invalid: invalid,
                          onChanged: _controller.onInputChanged,
                          onSubmitted: _submit,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),

        if (message != null)
          Positioned(
            left: 760,
            top: layout.message,
            width: 456,
            child: KitchenPill(message.text, error: message.isError),
          ),

        Positioned(
          left: 837,
          top: layout.google,
          width: 300,
          height: 52,
          child: _GoogleButton(
            label: copy.google,
            onPressed: state.busy ? null : _controller.signInWithGoogle,
          ),
        ),

        KitchenEnterButton(
          label: signup ? '회원가입하고 주방 입장' : '로그인하고 주방 입장',
          busy: state.busy,
          onTap: _submit,
        ),

        KitchenBoardButton(
          hint: copy.boardHint,
          action: copy.boardAction,
          onTap: _switchMode,
        ),
      ],
    );
  }
}

class _FieldSpec {
  final String key;
  final TextEditingController controller;
  final String hint;
  final bool obscure;
  final TextInputType keyboard;
  final String autofill;

  const _FieldSpec({
    required this.key,
    required this.controller,
    required this.hint,
    required this.autofill,
    this.obscure = false,
    this.keyboard = TextInputType.text,
  });
}

/// 간판 글자(크림색 + 갈색 테두리).
class _OutlinedText extends StatelessWidget {
  final String text;
  const _OutlinedText(this.text);

  @override
  Widget build(BuildContext context) {
    final base = jua(38);
    return Stack(
      children: [
        // 테두리만 그리는 글자. 화면 읽기에는 아래 글자 하나만 읽힌다.
        ExcludeSemantics(
          child: Text(
            text,
            style: base.copyWith(
              color: null,
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 6
                ..strokeJoin = StrokeJoin.round
                ..color = kitchenOutline,
            ),
          ),
        ),
        Text(text, style: base.copyWith(color: const Color(0xFFFFF3DC))),
      ],
    );
  }
}

/// 시안 테두리 색을 따른 흰 알약 구글 버튼.
class _GoogleButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;

  const _GoogleButton({required this.label, required this.onPressed});

  @override
  State<_GoogleButton> createState() => _GoogleButtonState();
}

class _GoogleButtonState extends State<_GoogleButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    const shadow = Color.fromRGBO(107, 63, 34, 0.55);
    return Semantics(
      button: true,
      enabled: widget.onPressed != null,
      child: MouseRegion(
        cursor: widget.onPressed == null
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        child: GestureDetector(
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 80),
            transform: Matrix4.translationValues(0, _pressed ? 2 : 0, 0),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFAF0),
              border: Border.all(color: const Color(0xFF6B3F22), width: 3),
              borderRadius: BorderRadius.circular(999),
              boxShadow: [
                BoxShadow(color: shadow, offset: Offset(0, _pressed ? 2 : 4)),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.string(_googleMark, width: 26, height: 26),
                const SizedBox(width: 12),
                Text(widget.label, style: jua(22)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 구글 'G' 로고(공식 4색).
const _googleMark = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48">
  <path fill="#EA4335" d="M24 9.5c3.5 0 6.6 1.2 9.1 3.6l6.8-6.8C35.8 2.4 30.3 0 24 0 14.6 0 6.6 5.4 2.7 13.3l7.9 6.1C12.5 13.6 17.8 9.5 24 9.5z"/>
  <path fill="#4285F4" d="M46.1 24.5c0-1.6-.1-3.1-.4-4.5H24v9h12.4c-.5 2.9-2.2 5.3-4.6 7l7.2 5.6c4.2-3.9 7.1-9.7 7.1-17.1z"/>
  <path fill="#FBBC05" d="M10.6 28.6c-.5-1.4-.8-3-.8-4.6s.3-3.2.8-4.6l-7.9-6.1C1 16.6 0 20.2 0 24s1 7.4 2.7 10.7l7.9-6.1z"/>
  <path fill="#34A853" d="M24 48c6.5 0 11.9-2.1 15.9-5.8l-7.2-5.6c-2.2 1.5-5.1 2.4-8.7 2.4-6.2 0-11.5-4.1-13.4-9.9l-7.9 6.1C6.6 42.6 14.6 48 24 48z"/>
</svg>
''';
