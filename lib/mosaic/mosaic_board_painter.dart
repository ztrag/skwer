import 'dart:math';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_gpu/gpu.dart' as gpu;
import 'package:skwer/mosaic/color_wave.dart';
import 'package:skwer/tetris/game_tetramino.dart';
import 'package:skwer/util/shader_cache.dart';

class MosaicBoardPainter {
  final int n;
  final Point<int> boardSize;
  final ValueNotifier<int> notifier = ValueNotifier(0);

  late final Uint8List _state1 = Uint8List(boardSize.x * boardSize.y * 4);
  late final Uint8List _state2 = Uint8List(boardSize.x * boardSize.y * 4);
  late final List<Uint8List> _waveColor = List.generate(
    3,
    (_) => Uint8List(boardSize.x * boardSize.y * 4),
  );
  late final List<Uint8List> _waveState = List.generate(
    3,
    (_) => Uint8List(boardSize.x * boardSize.y * 4),
  );
  late final List<gpu.Texture> _textures = List.generate(
    8,
    (i) => gpu.gpuContext.createTexture(
      gpu.StorageMode.hostVisible,
      boardSize.x,
      boardSize.y,
      format: gpu.PixelFormat.r8g8b8a8UNormInt,
      enableRenderTargetUsage: false,
      enableShaderReadUsage: true,
    ),
  );

  FragmentShader? _shader;

  MosaicBoardPainter(this.n, {required this.boardSize}) {
    _load();
  }

  void _load() async {
    _shader = await ShaderCache.load('shaders/mosaic_board_shader.frag');
  }

  bool get isLoaded => _shader != null;

  void prepare({
    required TileIndex index,
    required List<ColorWave> waves,
    double scale = 1.0,
    double brightness = 1.0,
    double mode = 0.0,
    double flash = 0.0,
  }) {
    if (index.x >= boardSize.x || index.y >= boardSize.y) {
      return;
    }

    final j = index.y * boardSize.x + index.x;

    _state1[j * 4 + 0] = (scale.clamp(0, 1) * 255).round();
    _state1[j * 4 + 1] = (brightness.clamp(0, 1) * 255).round();
    _state1[j * 4 + 2] = (mode.clamp(0, 1) * 255).round();
    _state1[j * 4 + 3] = (flash.clamp(0, 1) * 255).round();
    _state2[j * 4 + 0] = index.x;
    _state2[j * 4 + 1] = index.y;
    for (var i = 0; i < 3; i++) {
      final wave = i < waves.length
          ? waves[i]
          : ColorWave(
              color: waves.last.color,
              animation: 1,
              rotate: true,
              direction: const Point(0, 0),
            );
      _waveColor[i][j * 4 + 0] = (wave.color.r * 255).round();
      _waveColor[i][j * 4 + 1] = (wave.color.g * 255).round();
      _waveColor[i][j * 4 + 2] = (wave.color.b * 255).round();
      _waveColor[i][j * 4 + 3] = (wave.color.a * 255).round();
      _waveState[i][j * 4 + 0] = ((wave.direction.x + 1.0) * 127.5).round();
      _waveState[i][j * 4 + 1] = ((wave.direction.y + 1.0) * 127.5).round();
      _waveState[i][j * 4 + 2] = (wave.animation * 255).round();
      _waveState[i][j * 4 + 3] = (wave.rotate ? wave.animation * 255 : 0)
          .round();
    }

    notifier.value++;
  }

  void paint({
    required Canvas canvas,
    required Size size,
    required double density,
  }) {
    if (!isLoaded) {
      return;
    }
    int i = 0;
    final shader = _shader!;
    shader.setFloat(i++, n.toDouble());
    shader.setFloat(i++, size.width);
    shader.setFloat(i++, size.height);
    shader.setFloat(i++, boardSize.x.toDouble());
    shader.setFloat(i++, boardSize.y.toDouble());
    shader.setFloat(i++, density);

    _textures[0].overwrite(ByteData.sublistView(_state1));
    _textures[1].overwrite(ByteData.sublistView(_state2));
    _textures[2].overwrite(ByteData.sublistView(_waveColor[0]));
    _textures[3].overwrite(ByteData.sublistView(_waveColor[1]));
    _textures[4].overwrite(ByteData.sublistView(_waveColor[2]));
    _textures[5].overwrite(ByteData.sublistView(_waveState[0]));
    _textures[6].overwrite(ByteData.sublistView(_waveState[1]));
    _textures[7].overwrite(ByteData.sublistView(_waveState[2]));
    i = 0;
    for (final texture in _textures) {
      shader.setImageSampler(i++, texture.asImage());
    }

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..shader = shader,
    );
  }
}
