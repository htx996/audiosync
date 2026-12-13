# AudioSync 中文兼容性测试版

基于上游 AudioSync，保留原有 GPL-3.0-or-later 许可。

## 实验性变更

- 移植上游 PR #5 的 PTP 优先协商及回归测试。支持 PTP 的接收端优先尝试 PTP，保留 NTP 回退。
- macOS 静态界面简体中文、英语回退、设置内的语言选择；退出并重新打开应用后生效。
- 仍有动态错误、内置指南及网页遥控界面尚未完整翻译。
- 哈曼卡顿等接收器的实际兼容性必须通过硬件测试确认。

## 本地构建

在 Apple Silicon Mac 上安装 Xcode Command Line Tools 和 Rust（参见上游 docs/DEVELOPMENT.md）。

```sh
git clone -b fix/airplay-zh-hans https://github.com/htx996/audiosync.git
cd audiosync
./build.sh --no-install
./make-dmg.sh --app .build/app/AudioSync.app --out AudioSync-zh-Hans-test.dmg
```

测试版不使用上游正式更新签名；本地签名不等同于 Apple 公证。避免使用 --release，避免误从上游更新覆盖自定义版本。

## 硬件测试

1. 退出原版 AudioSync。安装测试版前备份原版应用。
2. 单独连接哈曼卡顿，再同时连接两台音箱。检查播放、音量、暂停、恢复和连续播放。
3. 若仍无声，退出应用后以 `AUDIOSYNC_DEBUG=1 /Applications/AudioSync.app/Contents/MacOS/AudioSync` 启动。
4. 对照测试：`AUDIOSYNC_DEBUG=1 AUDIOSYNC_AIRPLAY2_AUTO=0 /Applications/AudioSync.app/Contents/MacOS/AudioSync`。仅支持 AirPlay 2 的设备在此模式下无法播放。
5. 日志位于 `/tmp/audiosync-debug.log`，每次启动覆盖，分享前请删除设备标识和其他隐私信息。

本分支不是经过实机验证的正式修复版。
