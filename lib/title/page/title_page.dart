import 'package:flutter/material.dart';
import '../../common/widget/kitchen_widgets.dart';
import '../../session/controller/session_controller.dart';

const _bg = Color(0xFF262426);
const _text = Color(0xFFF5EFE6);

/// 타이틀(기본) 화면. 웍앤샷(wok-and-shot)의 title-screen.tsx를 옮겨 왔다.
/// 원본도 지금은 동작 확인용 최소 구현만 있다.
/// TODO(트윅님): 화면 디자인, 시작 버튼(→ 로비), 설정(소리·진동)
class TitlePage extends StatelessWidget {
  final SessionController session;

  const TitlePage({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return GameStage(
      width: 1280,
      height: 720,
      backgroundColor: _bg,
      child: ListenableBuilder(
        listenable: session,
        builder: (context, _) {
          final state = session.state;
          return ColoredBox(
            color: _bg,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: DefaultTextStyle(
                style: const TextStyle(color: _text, fontSize: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: const Text(
                        '웍 앤 샷',
                        style: TextStyle(
                            fontSize: 32, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('${state.profile.nickname} 셰프, 어서 오세요.'),
                    if (state.email != null) ...[
                      const SizedBox(height: 16),
                      Opacity(opacity: 0.7, child: Text(state.email!)),
                    ],
                    const SizedBox(height: 16),
                    const _TitleButton(label: '시작 (준비 중)', onPressed: null),
                    const SizedBox(height: 16),
                    _TitleButton(
                      label: '로그아웃',
                      secondary: true,
                      onPressed: session.signOut,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// 공용 버튼(원본 global.css의 .btn). 터치 영역 44px 이상.
class _TitleButton extends StatelessWidget {
  final String label;
  final bool secondary;
  final VoidCallback? onPressed;

  const _TitleButton({
    required this.label,
    required this.onPressed,
    this.secondary = false,
  });

  @override
  Widget build(BuildContext context) {
    final shape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
    const padding = EdgeInsets.symmetric(horizontal: 20);
    const minSize = Size(44, 44);
    const textStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.bold);

    final button = secondary
        ? OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: _text,
              side: const BorderSide(color: _text),
              shape: shape,
              padding: padding,
              minimumSize: minSize,
              textStyle: textStyle.copyWith(fontWeight: FontWeight.normal),
            ),
            child: Text(label),
          )
        : FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFE8A33D),
              foregroundColor: _bg,
              disabledBackgroundColor: const Color(0xFFE8A33D),
              disabledForegroundColor: _bg,
              shape: shape,
              padding: padding,
              minimumSize: minSize,
              textStyle: textStyle,
            ),
            child: Text(label),
          );

    return Opacity(opacity: onPressed == null ? 0.4 : 1, child: button);
  }
}
