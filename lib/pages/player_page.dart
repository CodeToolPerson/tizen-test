import 'package:flutter/material.dart';
import 'package:video_player_videohole/video_player.dart';

/// 全屏播放页：video_player_videohole。
class PlayerPage extends StatefulWidget {
  const PlayerPage({super.key, required this.title, required this.url});

  final String title;
  final String url;

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  VideoPlayerController? _controller;
  bool _ready = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    setState(() {
      _ready = false;
      _error = null;
    });
    try {
      if (widget.url.startsWith('rtp://')) {
        throw Exception('RTP 暂不支持，请用 HTTP/HTTPS');
      }
      final controller = VideoPlayerController.network(
        widget.url,
        httpHeaders: const {
          'User-Agent': 'Mozilla/5.0 (SMART-TV; Tizen) AppleWebKit/537.36',
        },
      );
      _controller = controller;
      controller.addListener(_onPlayerTick);
      // 与官方 example 一致：先 play() 置 isPlaying，再等 initialize 完成。
      // 对方认为 await initialize() 后再 play() 会误走 pause 分支。
      controller.initialize().then((_) {
        if (!mounted) return;
        if (controller.value.hasError) {
          setState(() {
            _error = controller.value.errorDescription ?? '播放器报错';
          });
          return;
        }
        setState(() => _ready = true);
      }).catchError((Object e) {
        if (!mounted) return;
        setState(() => _error = e.toString());
      });
      controller.play();
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    }
  }

  void _onPlayerTick() {
    if (!mounted) return;
    final c = _controller;
    if (c != null && c.value.hasError && _error == null) {
      setState(() => _error = c.value.errorDescription ?? '播放器报错');
      return;
    }
    setState(() {});
  }

  Future<void> _togglePlayPause() async {
    final c = _controller;
    if (c == null) return;
    try {
      if (c.value.isPlaying) {
        await c.pause();
      } else {
        await c.play();
      }
    } catch (_) {}
    if (mounted) setState(() {});
  }

  void _retry() {
    _controller?.removeListener(_onPlayerTick);
    _controller?.dispose();
    _controller = null;
    _start();
  }

  @override
  void dispose() {
    _controller?.removeListener(_onPlayerTick);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(widget.title),
        actions: [
          IconButton(onPressed: _retry, icon: const Icon(Icons.refresh), tooltip: '重试'),
          IconButton(onPressed: _showInfo, icon: const Icon(Icons.info_outline), tooltip: '流信息'),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 64),
              const SizedBox(height: 16),
              Text(_error!, style: const TextStyle(color: Colors.white70), textAlign: TextAlign.center),
              const SizedBox(height: 24),
              FilledButton(onPressed: _retry, child: const Text('重试')),
            ],
          ),
        ),
      );
    }

    if (!_ready || _controller == null) {
      return const Center(child: CircularProgressIndicator(color: Colors.white));
    }

    final c = _controller!;
    final ratio = c.value.aspectRatio == 0 ? 16 / 9 : c.value.aspectRatio;
    return Stack(
      children: [
        Center(
          child: AspectRatio(
            aspectRatio: ratio,
            child: VideoPlayer(c),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: ColoredBox(
            color: Colors.black54,
            child: Row(
              children: [
                IconButton(
                  autofocus: true,
                  color: Colors.white,
                  icon: Icon(c.value.isPlaying ? Icons.pause : Icons.play_arrow),
                  onPressed: _togglePlayPause,
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Text(
                    '${c.value.size.width.toInt()}×${c.value.size.height.toInt()}'
                    '${c.value.isBuffering ? ' · buffering' : ''}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showInfo() {
    final c = _controller;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('流信息'),
        content: SelectableText(
          [
            '标题: ${widget.title}',
            'URL: ${widget.url}',
            if (c != null && c.value.isInitialized) ...[
              '分辨率: ${c.value.size.width.toInt()}×${c.value.size.height.toInt()}',
              '时长: ${c.value.duration}',
              '播放中: ${c.value.isPlaying}',
              '缓冲中: ${c.value.isBuffering}',
              if (c.value.hasError) '错误: ${c.value.errorDescription}',
            ],
          ].join('\n'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('关闭')),
        ],
      ),
    );
  }
}
