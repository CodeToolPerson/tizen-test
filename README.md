# Tizen Player Test

当前依赖兄弟目录 fork：`../video_player_videohole`（基于 upstream 0.5.9 + TS 直播修复）。

开 GitHub 仓后可改为 `git:` 依赖；提上游 PR 请另 fork `flutter-tizen/plugins`。

默认 URL 为 XC `.ts` 直链；也可改成 HLS 对照。

## 跑真机（Profile）

```bash
./run_demo.sh
```

换插件后若启动失败，脚本会先 `sdb uninstall` 再安装。
