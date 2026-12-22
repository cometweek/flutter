import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// 로그인·셰프 등록 화면 공통: 시안 그림(1344×756)을 깔고, 같은 좌표에 실제 입력칸·버튼을 겹친다.
/// 웍앤샷(wok-and-shot)의 kitchen-screen.css를 옮겨 왔다.
const kitchenWidth = 1344.0;
const kitchenHeight = 756.0;

const kitchenInk = Color(0xFF3F1E0F);
const kitchenOutline = Color(0xFF5A2E14);
const letterboxColor = Color(0xFF1B1A1B);

TextStyle jua(double size, {Color color = kitchenInk}) =>
    GoogleFonts.jua(fontSize: size, color: color, height: 1.2);

/// 고정 크기 무대를 창에 꽉 차게, 비율 그대로 확대·축소한다.
/// 창과 무대의 비율이 달라 남는 곳은 [backdrop] 그림을 흐리게 늘려 채우고,
/// 그림이 없으면 [backgroundColor]로 채운다. 버튼·입력칸은 무대 안에만 있어 잘리지 않는다.
class GameStage extends StatelessWidget {
  final double width;
  final double height;
  final String? backdrop;
  final Color backgroundColor;
  final Widget child;

  const GameStage({
    super.key,
    this.width = kitchenWidth,
    this.height = kitchenHeight,
    this.backdrop,
    this.backgroundColor = letterboxColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (backdrop != null)
            ExcludeSemantics(
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: Image.asset(backdrop!, fit: BoxFit.cover),
              ),
            ),
          if (backdrop != null)
            const ColoredBox(color: Color.fromRGBO(30, 15, 7, 0.35)),
          // SizedBox.expand로 창 전체 크기를 주어야 FittedBox가 원래 크기보다 키운다.
          SizedBox.expand(
            child: FittedBox(
              child: SizedBox(width: width, height: height, child: child),
            ),
          ),
        ],
      ),
    );
  }
}

/// 크림색 입력칸. 누르면 주황 테두리, 오류면 빨간 테두리.
class KitchenTextBox extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final bool autofocus;
  final bool invalid;
  final bool obscure;
  final int? maxLength;
  final TextInputType keyboard;
  final String? autofill;
  final VoidCallback onChanged;
  final VoidCallback onSubmitted;

  const KitchenTextBox({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
    required this.onSubmitted,
    this.autofocus = false,
    this.invalid = false,
    this.obscure = false,
    this.maxLength,
    this.keyboard = TextInputType.text,
    this.autofill,
  });

  @override
  State<KitchenTextBox> createState() => _KitchenTextBoxState();
}

class _KitchenTextBoxState extends State<KitchenTextBox> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ring = widget.invalid
        ? const Color.fromRGBO(226, 86, 58, 0.6)
        : (_focus.hasFocus ? const Color.fromRGBO(242, 176, 74, 0.55) : null);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9EA),
        borderRadius: BorderRadius.circular(6),
        boxShadow:
            ring == null ? null : [BoxShadow(color: ring, spreadRadius: 3)],
      ),
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: TextField(
        controller: widget.controller,
        focusNode: _focus,
        autofocus: widget.autofocus,
        obscureText: widget.obscure,
        keyboardType: widget.keyboard,
        maxLength: widget.maxLength,
        autofillHints: widget.autofill == null ? null : [widget.autofill!],
        textInputAction: TextInputAction.done,
        style: jua(22),
        cursorColor: kitchenInk,
        onChanged: (_) => widget.onChanged(),
        onSubmitted: (_) => widget.onSubmitted(),
        decoration: InputDecoration(
          isCollapsed: true,
          counterText: '',
          border: InputBorder.none,
          hintText: widget.hint,
          hintStyle: jua(22, color: const Color(0xFF8F8579)),
        ),
      ),
    );
  }
}

/// 빨간 오류 알약 / 갈색 안내 알약.
class KitchenPill extends StatelessWidget {
  final String text;
  final bool error;

  const KitchenPill(this.text, {super.key, this.error = true});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: error ? const Color(0xFFC9361D) : const Color(0xFF6B3F22),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: jua(16, color: error ? Colors.white : const Color(0xFFFFF4DF)),
        ),
      ),
    );
  }
}

/// 화면 아래쪽 가운데에 뜨는 어두운 안내 알약.
class KitchenToast extends StatelessWidget {
  final String text;
  const KitchenToast(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 900),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
        decoration: BoxDecoration(
          color: const Color.fromRGBO(63, 30, 15, 0.92),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: jua(20, color: const Color(0xFFFFF4DF)),
        ),
      ),
    );
  }
}

/// 그림 위 버튼 자리에 겹친 투명 버튼. 올리면 살짝 밝게, 누르면 살짝 어둡게.
class KitchenHitArea extends StatelessWidget {
  final String label;
  final double radius;
  final bool busy;
  final VoidCallback onTap;
  final Widget? child;

  const KitchenHitArea({
    super.key,
    required this.label,
    required this.radius,
    required this.onTap,
    this.busy = false,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: MouseRegion(
        cursor: busy ? SystemMouseCursors.wait : SystemMouseCursors.click,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: busy ? null : onTap,
            borderRadius: BorderRadius.circular(radius),
            splashFactory: NoSplash.splashFactory,
            overlayColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.pressed)) {
                return const Color.fromRGBO(90, 40, 10, 0.12);
              }
              if (states.contains(WidgetState.hovered)) {
                return const Color.fromRGBO(255, 245, 215, 0.18);
              }
              return null;
            }),
            child: child ?? const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

/// 그림 속 '주방 입장!' 버튼 자리.
class KitchenEnterButton extends StatelessWidget {
  final String label;
  final bool busy;
  final VoidCallback onTap;

  const KitchenEnterButton({
    super.key,
    required this.label,
    required this.onTap,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 798,
      top: 580,
      width: 258,
      height: 82,
      child: KitchenHitArea(label: label, radius: 20, busy: busy, onTap: onTap),
    );
  }
}

/// 오른쪽 아래 빈 나무판 위 글자 버튼.
class KitchenBoardButton extends StatelessWidget {
  final String hint;
  final String action;
  final VoidCallback onTap;

  const KitchenBoardButton({
    super.key,
    required this.hint,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 1100,
      top: 654,
      width: 196,
      height: 86,
      child: KitchenHitArea(
        label: action,
        radius: 8,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Opacity(opacity: 0.8, child: Text(hint, style: jua(16))),
            const SizedBox(height: 2),
            Text(action, style: jua(26)),
          ],
        ),
      ),
    );
  }
}
