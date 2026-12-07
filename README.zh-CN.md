



<div align="center">

# 💠 end4-pC

**[illogical-impulse](https://github.com/end-4/dots-hyprland)（作者：[@end-4](https://github.com/end-4)）的个人分支**
由 **pctrade** 定制并维护

[English](README.md) | [简体中文](README.zh-CN.md) | [日本語](README.ja.md)

</div>

---

## 🎬 展示

<p align="center">
  <a href="https://www.youtube.com/watch?v=o0Vsh7eVchs">
    <img src="https://img.youtube.com/vi/o0Vsh7eVchs/maxresdefault.jpg" alt="Material 3 Expressive x Linux" width="85%" style="border-radius: 12px; box-shadow: 0px 10px 30px rgba(0,0,0,0.5);"/>
  </a>
</p>

</div>

---

## 📸 截图
<div align="center">

| 🎵 歌词 | 🖼️ 在线壁纸 |
|:---:|:---:|
| ![截图 1](screenshots/1.png) | ![截图 2](screenshots/2.png) |
| 🪟 桌面小组件 | 🔧 Hyprland 配置 |
| ![截图 5](screenshots/5.png) | ![截图 6](screenshots/6.png) |
| ⚙️ 可配置的状态栏 | ✨ 以及更多功能 |
| ![截图 3](screenshots/3.png) | ![截图 4](screenshots/4.png) |

</div>

---

## 🎨 社区预设

一键分享你的整个桌面，也可以一键试用别人的。

**[end4-pCpresets](https://github.com/pctrade/end4-pCpresets)** 是本 Shell 的社区预设库。打开 **Dashboard → Presets**，选择预设后点击 **Download** 试用，或点击 **Install** 永久保存。想分享自己的？点击 **Upload**，选择一张截图，再通过 Pull Request 提交即可，无需使用 git。

- 🔒 **注重隐私：** 不会收集你的任何数据，Shell 只读取 GitHub 上的公开文件。
- 🧹 **导出已清理：** 分享前会移除个人路径、密钥和命令。
- ✅ **每个预设都会自动检查**，并由人工合并。

[浏览预设库](https://github.com/pctrade/end4-pCpresets) · [如何分享你的预设](https://github.com/pctrade/end4-pCpresets#share-your-preset)

---

## ⚡ 安装

以普通用户身份克隆此仓库并运行安装脚本。

```bash
git clone https://github.com/rubberpirate/end4-enhanced.git
cd end4-enhanced
./install.sh        # 从现有的 illogical-impulse 迁移
./install.sh full   # 先安装 illogical-impulse，再迁移
```

任选其中一条安装命令。`full` 模式会运行[上游安装脚本](https://ii.clsty.link/en/ii-qs/01setup/#automated-installation)，可能提示输入或要求 sudo。

两种模式都会将 Quickshell、Hyprland 和 Fish 配置安装至 `~/.config`，并让 Hyprland 在启动时加载 end4-enhanced。现有的 illogical-impulse 偏好设置、Hyprland 自定义配置和显示器布局会保留。安装脚本会显示被覆盖文件的备份位置。

在 Hyprland 的终端中运行脚本可立即切换 shell。从 TTY 运行时，shell 会在下次登录 Hyprland 时启动。

### ⚙️ 设置快捷键

要打开设置面板，请将以下内容添加到 Hyprland 配置中：

```lua
hl.bind("SUPER + escape", hl.dsp.global("quickshell:settingsToggle"), {description = "Toggle settings"})
```

> **注意：** 设置是一个覆盖面板，而不是普通窗口，因此 `Super + Q` 无法将其关闭。请使用同一个快捷键进行切换，或按 `Escape`。

## 🙏 致谢

衷心感谢促成此项目的人们：

- **[@end-4](https://github.com/end-4)** — 创建了原始的 [dots-hyprland](https://github.com/end-4/dots-hyprland) / illogical-impulse shell。这个 dotfiles 项目堪称杰作 🫡
- **[@gh0stzk](https://github.com/gh0stzk)** — 提供了天气 API 集成，让天气小组件得以实现 🙌
- **[@StarS2112](https://github.com/StarS2112)** — 展示了此分支 🙌

---

<div align="center">

用 ❤️ 制作——欢迎自由分支并打造属于你自己的版本

</div>
