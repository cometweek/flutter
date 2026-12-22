import 'package:flutter/material.dart';
import '../../common/widget/kitchen_widgets.dart';
import '../../session/controller/session_controller.dart';
import '../controller/register_controller.dart';
import '../model/register_model.dart';
import '../service/register_service.dart';

/// 셰프 등록 화면 — 처음 로그인한 사람만 온다(닉네임이 없을 때).
/// 웍앤샷(wok-and-shot)의 register-screen.tsx를 옮겨 왔다.
class RegisterPage extends StatefulWidget {
  final SessionController session;

  const RegisterPage({super.key, required this.session});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  late final RegisterController _controller;
  final _nickname = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = RegisterController(session: widget.session);
  }

  @override
  void dispose() {
    _controller.dispose();
    _nickname.dispose();
    super.dispose();
  }

  void _submit() => _controller.submit(_nickname.text);

  @override
  Widget build(BuildContext context) {
    return GameStage(
      backdrop: 'assets/login/background-register.jpg',
      child: ListenableBuilder(
        listenable: Listenable.merge([_controller, widget.session]),
        builder: (context, _) => _buildStage(
          _controller.state,
          widget.session.state.storageError,
        ),
      ),
    );
  }

  Widget _buildStage(RegisterModel state, String? storageError) {
    return Stack(
      children: [
        Positioned.fill(
          child: Semantics(
            label: '웍 앤 샷 — 새내기 셰프 등록',
            header: true,
            child: Image.asset('assets/login/background-register.jpg',
                fit: BoxFit.fill),
          ),
        ),

        Positioned(
          left: 752,
          top: 248,
          width: 468,
          height: 40,
          child: Semantics(
            label: '셰프 이름',
            textField: true,
            child: KitchenTextBox(
              controller: _nickname,
              hint: '닉네임을 입력하세요 (예: 불타는웍)',
              maxLength: nicknameInputMax,
              autofill: AutofillHints.nickname,
              autofocus: true,
              invalid: state.error != null,
              onChanged: _controller.onInputChanged,
              onSubmitted: _submit,
            ),
          ),
        ),

        if (state.error != null)
          Positioned(
            left: 960,
            top: 318,
            width: 262,
            child: KitchenPill(state.error!),
          ),

        // 셰프 모자 선택
        for (final card in HatCard.all)
          Positioned(
            left: card.left,
            top: 346,
            width: 174,
            height: 178,
            child: _HatButton(
              card: card,
              selected: state.hat == card.hat,
              onTap: () => _controller.selectHat(card.hat),
            ),
          ),

        KitchenEnterButton(
          label: '주방 입장!',
          busy: state.busy,
          onTap: _submit,
        ),

        KitchenBoardButton(
          hint: '다른 계정으로',
          action: '로그아웃',
          onTap: _controller.signOut,
        ),

        if (storageError != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 110,
            child: Center(child: KitchenToast(storageError)),
          ),
      ],
    );
  }
}

/// 모자 카드. 올리면 살짝 뜨고, 누르면 살짝 눌린다.
class _HatButton extends StatefulWidget {
  final HatCard card;
  final bool selected;
  final VoidCallback onTap;

  const _HatButton({
    required this.card,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_HatButton> createState() => _HatButtonState();
}

class _HatButtonState extends State<_HatButton> {
  bool _hover = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final dy = _pressed ? 1.0 : (_hover ? -2.0 : 0.0);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: widget.selected,
      button: true,
      label: widget.card.hat.label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            transform: Matrix4.translationValues(0, dy, 0),
            child: Image.asset(
              widget.selected ? widget.card.onAsset : widget.card.offAsset,
              width: 174,
              height: 178,
              fit: BoxFit.fill,
              gaplessPlayback: true,
            ),
          ),
        ),
      ),
    );
  }
}
