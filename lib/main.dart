import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'game/batting_game.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(
    ColoredBox(
      color: const Color(0xFF2E7D4F),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: GameWidget(game: BattingGame()),
      ),
    ),
  );
}
