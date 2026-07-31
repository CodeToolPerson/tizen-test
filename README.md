# Tizen Player Test

当前使用本地 fork：`packages/video_player_videohole`（基于 0.5.9）。

补丁要点：裸 HTTP `.ts` / `/live/` 按直播处理；duration=0 占位；跳过误 `seek`/`pause`。

默认 URL 为 XC `.ts` 直链；也可改成 HLS 对照。

## 跑真机（Profile）

```bash
./run_demo.sh
```

换插件后若启动失败，脚本会先 `sdb uninstall` 再安装。
