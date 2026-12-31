# 听书（audiobook_reader）

导入 txt 等电子书，调用 iPhone 系统语音朗读的工具 App。当前为一期骨架：已打通文件导入、分段朗读、播放/暂停/上一句/下一句/停止、语速调节。

## 一、技术链路

```
Windows 本机写代码（Flutter）
  → push 到 GitHub 仓库
  → GitHub Actions 拉起云端 Mac（macOS runner）编译出未签名 IPA
  → 下载 IPA 到 Windows
  → Sideloadly / Impactor 用个人 Apple ID 签名
  → 数据线装到 iPhone；7 天后重新签名续签
```

- 本机不装 Xcode、不连苹果证书后台；签名装机由侧载工具完成。
- 云端编译只负责出未签名包，不接触 Apple ID。

## 二、本机环境（已安装）

| 工具 | 版本/路径 | 说明 |
|---|---|---|
| Git | 2.56.1，`D:\software\Git` | 提交代码、打标签触发流水线 |
| Flutter SDK | 3.50.4（Dart 3.14.4），`D:\software\flutter` | 国内镜像：`PUB_HOSTED_URL=https://pub.flutter-io.cn`、`FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn` |
| 编辑器 | 暂未装 VS Code | 代码由工程生成，需要查看/修改时再装 |

常用命令（在工程目录下执行）：

```powershell
flutter pub get        # 获取依赖
flutter analyze        # 静态分析
flutter test           # 跑测试
flutter build ios      # 本机 Windows 不可用；iOS 构建只在云端 Mac 执行
```

## 三、云端出包步骤

1. GitHub 公开仓库：https://github.com/leekale/audiobook_reader （公开仓库 Actions 免费额度充足；私有仓库按 macOS 分钟计费）。
2. 把本工程代码推送到仓库：

   ```powershell
   git init
   git add .
   git commit -m "一期骨架：txt 导入 + 分段朗读"
   git branch -M main
   git remote add origin https://github.com/leekale/audiobook_reader.git
   git push -u origin main
   ```

3. 仓库网页打开 **Actions** 标签页，选择 **iOS 未签名包构建**，点 **Run workflow**（手动触发）；或推送标签 `v0.1.0` 自动触发。
4. 构建完成后，在本次运行的 **Artifacts** 里下载 `audiobook-reader-unsigned-ipa`，解压得到 `.ipa` 文件。

> 流水线文件：`.github/workflows/build-ios-unsigned.yml`。日常提交不自动构建，只在手动或打标签时出包，节省云端额度。

## 四、侧载装机（二选一）

### 方案 A：Sideloadly（图形界面，推荐）

1. 官网下载安装：https://sideloadly.io/
2. iPhone 数据线连电脑，手机上信任电脑。
3. 打开 Sideloadly：
   - 拖入下载的 `.ipa`；
   - 填入你的 Apple ID 和密码；
   - 点 **Start**，工具用你的 Apple ID 现场签名并安装。
4. 首次装机后，在 iPhone **设置 → 通用 → VPN 与设备管理** 里信任对应的开发者证书。

### 方案 B：Impactor（开源，Windows/Mac/Linux）

从 GitHub releases 下载 PlumeImpactor，流程同上：拖入 IPA → 填 Apple ID → 签名安装。

## 五、7 天续签

- 免费账号签名的描述文件 **7 天后过期**，过期后 App 图标还在但点开闪退。
- 续签：重新连手机，用 Sideloadly / Impactor 把同一个 IPA 再签一次即可，无需重新构建。
- 到期前打开工具刷新一次即可。

## 六、免费账号限制（当前路线）

| 项目 | 限制 |
|---|---|
| 设备 | 最多 3 台，7 天滚动过期 |
| 同时侧载 App | 最多 3 个 |
| App ID | 最多 10 个，7 天滚动 |
| 不可用能力 | 推送通知、iCloud、内购、Sign in with Apple 等 |
| 上架 / TestFlight | 不可用（需付费 99 美元/年） |

本 App 用本地沙箱存书、系统 TTS 朗读，不依赖上述受限能力。

## 七、二期规划（待办）

- [ ] epub、mobi 格式解析（一期仅 txt；mobi 可先转 epub 导入）
- [ ] 朗读断点持久化：记住书籍 + 段落 + 句子位置，下次打开续读
- [ ] 后台锁屏朗读、锁屏播放控件、来电/耳机中断恢复
- [ ] 句子级高亮当前朗读内容
- [ ] 音色选择、语速/音调记忆
- [ ] 书籍列表与本地书库管理
