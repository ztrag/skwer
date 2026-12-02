import 'package:material_ui/material_ui.dart';
import 'package:skwer/skwer/game_widget.dart' as s;
import 'package:skwer/tetris/game_widget.dart' as t;

enum Games {
  skwer('skwer'),
  tetris('tetris');

  final String name;

  const Games(this.name);

  Widget widget(VoidCallback onExit) {
    switch (this) {
      case Games.skwer:
        return s.GameWidget(onExit: onExit);
      case Games.tetris:
        return t.GameWidget(onExit: onExit);
    }
  }
}
