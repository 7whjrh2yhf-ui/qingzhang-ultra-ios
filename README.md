# 清账 Ultra（SwiftUI 原生 iOS App）

真正的 **iPhone 原生应用**（SwiftUI + SwiftData + Apple Vision + WidgetKit + ActivityKit + AppIntents），**0 元免费开源**，无需支付苹果开发者年费，直接托管在 GitHub 即可免费安装到 iPhone。

## 为什么是真·原生应用？
- **SwiftData 原生数据库**：纯本机持久化存储，离线极速读写。
- **Apple Vision 离线 OCR + 原生 AppIntents**：配合 iPhone「轻点背面」快捷指令，后台直接识别付款截图并跨渠道 30 分钟自动防重，不污染相册。
- **真·WidgetKit 桌面 & 锁屏小组件**：原生支持小号（2×2）、中号（4×2）、锁屏矩形组件，昼夜自适应。
- **真·ActivityKit 灵动岛实况**：原生驱动 iPhone 灵动岛显示今日花费与安全额度。
- **Swift Charts + 金融学模型 + 24h 冷静期 + 正则规则引擎 + BYOK AI 财务顾问**。

## 两种 0 元免费安装到 iPhone 的方法

### 方式一：用你自己的 Mac + 免费 Xcode 直接真机安装（最推荐）
1. 在 Mac App Store 免费安装 **Xcode**。
2. 下载本仓库，在终端进入目录运行：
   ```bash
   bash scripts/setup_xcode.sh
   ```
3. 在打开的 Xcode 中选中 `QingZhangUltra` 和 `QingZhangWidget` 两个 Target → **Signing & Capabilities** → Team 选择你自己的免费 Apple ID，把 Bundle Identifier 稍微改个独一无二的名字（如 `com.你的名字.qingzhang`）。
4. 用数据线连上 iPhone，点击左上角 **▶ Run** 即可直接装进手机！

### 方式二：无 Mac / 分享给别人安装（GitHub Actions 自动打包 `.ipa`）
1. 把本仓库推送到公开的 GitHub 仓库后，顶部 **Actions** 会自动免费调用云端 macOS 机器编译出 `QingZhangUltra-unsigned.ipa`。
2. 任何人在 **Actions → Artifacts** 下载这个 `.ipa` 安装包，用免费工具 **AltStore / SideStore / Sideloadly** 自签即可安装到 iPhone（无需 $99/年 苹果开发者账号）。
