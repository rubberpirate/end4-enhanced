



<div align="center">

# 💠 end4-pC

**[illogical-impulse](https://github.com/end-4/dots-hyprland)（作者：[@end-4](https://github.com/end-4)）の個人フォーク**
**pctrade** がカスタマイズおよびメンテナンス

[English](README.md) | [简体中文](README.zh-CN.md) | [日本語](README.ja.md)

</div>

---

## 🎬 紹介動画

<p align="center">
  <a href="https://www.youtube.com/watch?v=o0Vsh7eVchs">
    <img src="https://img.youtube.com/vi/o0Vsh7eVchs/maxresdefault.jpg" alt="Material 3 Expressive x Linux" width="85%" style="border-radius: 12px; box-shadow: 0px 10px 30px rgba(0,0,0,0.5);"/>
  </a>
</p>

</div>

---

## 📸 スクリーンショット
<div align="center">

| 🎵 歌詞 | 🖼️ オンライン壁紙 |
|:---:|:---:|
| ![スクリーンショット 1](screenshots/1.png) | ![スクリーンショット 2](screenshots/2.png) |
| 🪟 デスクトップウィジェット | 🔧 Hyprland の設定 |
| ![スクリーンショット 5](screenshots/5.png) | ![スクリーンショット 6](screenshots/6.png) |
| ⚙️ カスタマイズ可能なバー | ✨ その他の機能 |
| ![スクリーンショット 3](screenshots/3.png) | ![スクリーンショット 4](screenshots/4.png) |

</div>

---

## 🎨 コミュニティプリセット

デスクトップ全体をワンボタンで共有したり、他の人のプリセットをすぐに試したりできます。

**[end4-pCpresets](https://github.com/pctrade/end4-pCpresets)** はこのシェル用のコミュニティギャラリーです。**Dashboard → Presets** を開き、プリセットを選んで **Download** で試すか、**Install** で保存します。自分のプリセットを共有するには **Upload** を押してスクリーンショットを選び、プルリクエストで送るだけです。git は不要です。

- 🔒 **プライバシー重視:** あなたのデータは一切収集されません。シェルは GitHub の公開ファイルを読み込むだけです。
- 🧹 **クリーンなエクスポート:** 共有前に個人のパス、キー、コマンドが取り除かれます。
- ✅ **すべてのプリセットは自動チェック**され、手作業でマージされます。

[ギャラリーを見る](https://github.com/pctrade/end4-pCpresets) · [共有の方法](https://github.com/pctrade/end4-pCpresets#share-your-preset)

---

## ⚡ インストール

通常ユーザーでリポジトリをクローンし、インストーラーを実行します。

```bash
git clone https://github.com/rubberpirate/end4-enhanced.git
cd end4-enhanced
./install.sh        # 既存の illogical-impulse から移行
./install.sh full   # illogical-impulse をインストールしてから移行
```

どちらか一方のコマンドを実行してください。`full` では[公式インストーラー](https://ii.clsty.link/en/ii-qs/01setup/#automated-installation)が入力や sudo を求める場合があります。

Quickshell、Hyprland、Fish の設定が `~/.config` にインストールされ、end4-enhanced が Hyprland の起動時に読み込まれます。既存の illogical-impulse の設定、Hyprland のカスタム設定、モニター配置は保持されます。上書きしたファイルのバックアップ先は実行時に表示されます。

Hyprland 内の端末で実行した場合はその場でシェルを切り替えます。TTY から実行した場合は次回の Hyprland ログイン時に起動します。

### ⚙️ 設定用キーバインド

設定パネルを開くには、Hyprland の設定に次の内容を追加します。

```lua
hl.bind("SUPER + escape", hl.dsp.global("quickshell:settingsToggle"), {description = "Toggle settings"})
```

> **注意：** 設定は通常のウィンドウではなくオーバーレイパネルであるため、`Super + Q` では閉じられません。同じキーバインドで切り替えるか、`Escape` を押してください。

## 🙏 クレジット

このプロジェクトを実現してくださった皆さまに心から感謝します。

- **[@end-4](https://github.com/end-4)** — オリジナルの [dots-hyprland](https://github.com/end-4/dots-hyprland) / illogical-impulse シェルを作成。この dotfiles プロジェクトはまさに傑作です 🫡
- **[@gh0stzk](https://github.com/gh0stzk)** — 天気ウィジェットの実現に必要な天気 API 連携を提供 🙌
- **[@StarS2112](https://github.com/StarS2112)** — このフォークを紹介 🙌

---

<div align="center">

❤️ を込めて制作 — 自由にフォークして、自分だけのものを作ってください

</div>
