# Compositor 简体中文汉化版（基于官方 v1.7.4）

本项目是基于开源 macOS 原生轻量图像编辑器 **[robbietilton/Compositor](https://github.com/robbietilton/Compositor)** 官方 **`v1.7.4`**（MIT 协议）源码进行的**非官方简体中文本地化版本**，本地独立编译打包，适用于 Apple Silicon（M 系列芯片）的 macOS 设备。

> 英文原版说明文档保留在 [README.en.md](./README.en.md)，原项目版权与 MIT 许可归原作者 Robbie Tilton 所有（详见 [LICENSE](./LICENSE)）。

---

## 一、下载与安装（推荐直接使用安装包）

1. 前往本仓库右侧的 **[Releases](../../releases/latest)** 页面，下载最新的安装包：
   * `Compositor-1.7.4-zh-Hans-arm64.dmg`（Apple Silicon Mac，macOS 26.0+）
   * 可使用同目录下的 `SHA256SUMS.txt` 校验文件完整性。
2. 双击打开 `.dmg` 镜像，将 **`Compositor.app`** 拖入右侧 **`Applications`（应用程序）** 文件夹即可完成安装。

### 首次打开 macOS 安全提示说明
由于本汉化包为本地临时签名（Ad-hoc Signed），未经过 Apple Developer ID 公证，首次双击时如果系统提示「无法验证开发者」或「已损坏/无法打开」，请按以下任一方式允许运行：
* **方式一（系统设置）**：先双击一次触发提示并点「完成」→ 打开 **系统设置 › 隐私与安全性** → 在底部找到 Compositor 并点击 **「仍要打开」**。
* **方式二（右键打开）**：在「应用程序」文件夹中右键（或按住 Control 点击）`Compositor.app` → 选择 **「打开」** → 在弹窗中确认 **「打开」**。

---

## 二、汉化内容与特性

本版本共包含 **2,151 条简体中文译文**，术语尽量与 Photoshop 简体中文版习惯对齐：

* **顶部菜单栏与快捷键**：`文件 / 编辑 / 选择 / 图像 / 滤镜 / 图层 / 显示 / 窗口 / 帮助` 全量汉化，涵盖调整图层、滤镜、对齐与分布、CMYK 校样、撤销/重做历史名称及快捷键设置（快捷键面板支持中英文混合搜索）。
* **工具栏与命令面板（`⌘F`）**：左侧工具提示、状态栏与快捷命令面板均已中文化。
* **混合模式与图层面板**：所有图层混合模式（正常、正片叠底、滤色、叠加、柔光等）、图层右键菜单、蒙版子菜单、图层样式行、筛选搜索与悬浮提示全部汉化。
* **滤镜、调整与 Camera Raw**：覆盖官方 `v1.7.4` 全部功能与修复（散景、变形宽银幕眩光、星芒、柔雾、棱镜等镜头效果、渐进模糊、RGB 分离、减少杂色、轮廓光、体积光、通道打包、GIF/视频时间轴、HDR 视频预览色彩一致、16 位深度转换等）。
* **工程文件 100% 互通**：仅在界面展示层通过 `L10n` 动态翻译，保留所有 `Codable` 枚举的英文原始 `rawValue`，`.comp` 项目文件与官方原版完全兼容。
* **防自动更新覆盖**：已移除 `Sparkle` 自动更新框架，避免官方英文版自动更新覆盖本地中文界面。

---

## 三、如何自行从源码编译

无需安装完整版 Xcode，只需安装 macOS Command Line Tools（Swift 6.3+ 与 `MacOSX26.5.sdk`）并提前准备一份官方 `Compositor.app`（用于提取 `Assets.car` / 图标 / Camera Raw 查找表等静态资源）：

```bash
./scripts/build-zh.sh
```

脚本会自动完成：
1. 编译全部 C 与 Swift 源码（`arm64-apple-macosx26.0`）；
2. 打包 `zh-Hans.lproj/Localizable.strings` 进 `Compositor.app` 并完成本地签名；
3. 生成 `.dmg` 安装镜像和 `SHA256SUMS.txt` 输出到 `dist/` 目录。

---

## 四、致谢与声明

* 上游原项目：[robbietilton/Compositor](https://github.com/robbietilton/Compositor)（MIT License）
* 汉化架构与基础词典参考：[Pengjingyu1992/Compositor-ZH](https://github.com/Pengjingyu1992/Compositor-ZH)（借鉴其 `Localization.swift` 动态翻译方案与基础术语词表，并在此基础上针对官方 `v1.7.4` 补齐了全部新增界面与控件汉化）
* 本仓库为个人学习与日常使用的非官方汉化构建，如原作者推出官方多语言版本，推荐优先使用官方版。
