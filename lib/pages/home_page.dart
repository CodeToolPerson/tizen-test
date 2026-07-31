import 'package:flutter/material.dart';

import 'player_page.dart';

/// 仅自定义 URL 起播，用于 Tizen 播放器对比。
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  //  直播测试：https://cf.network-max.online/live/2a305d32bfb4/38003fb8dd/483974.ts
  //  电影测试：https://cf.network-max.online/movie/2a305d32bfb4/38003fb8dd/372030.mkv
  static const _defaultUrl = 'https://cf.network-max.online/movie/2a305d32bfb4/38003fb8dd/372030.mkv';

  final _urlController = TextEditingController(text: _defaultUrl);

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _play() {
    final url = _urlController.text.trim();
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('请输入播放地址')));
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlayerPage(title: '自定义源', url: url),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text('backend: videohole(fork)', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Colors.white70)),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('播放 URL', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            TextField(
              controller: _urlController,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(labelText: '播放地址', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(autofocus: true, onPressed: _play, icon: const Icon(Icons.play_arrow), label: const Text('播放')),
            ),
          ],
        ),
      ),
    );
  }
}
