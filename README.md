<div align="center">

# 💠 end4-enhanced

**An enhanced Hyprland & Quickshell desktop built on [illogical-impulse](https://github.com/end-4/dots-hyprland) by [@end-4](https://github.com/end-4) and [end4-pC](https://github.com/pctrade/end4-pC) by [@pctrade](https://github.com/pctrade)**

<a href="https://trendshift.io/repositories/84986?utm_source=trendshift-badge&amp;utm_medium=badge&amp;utm_campaign=badge-trendshift-84986" target="_blank" rel="noopener noreferrer"><img src="https://trendshift.io/api/badge/trendshift/repositories/84986/daily?language=QML" alt="rubberpirate%2Fend4-enhanced | Trendshift" width="250" height="55"/></a>

[English](README.md) | [简体中文](README.zh-CN.md) | [日本語](README.ja.md)

</div>

---

## 📸 Screenshots

<div align="center">

| 🪟 Desktop & Widgets | 🎛️ Desktop Menu & Widget Toggles |
|:---:|:---:|
| ![Desktop and Widgets](screenshots/screenshot-2026-12-05_00.04.07.png) | ![Desktop Menu and Widget Toggles](screenshots/screenshot-2026-12-05_00.04.42.png) |
| 🧩 Sidebars & Quick Controls | ⌨️ Cheatsheet & Typing Test |
| ![Sidebars and Quick Controls](screenshots/screenshot-2026-12-05_00.04.35.png) | ![Cheatsheet and Typing Test](screenshots/screenshot-2026-12-05_00.04.28.png) |
| 🏠 Dashboard Home | 📊 Drag-and-Drop Bar Layout |
| ![Dashboard Home](screenshots/screenshot-2026-12-05_00.05.00.png) | ![Configurable Bar Layout](screenshots/screenshot-2026-12-05_00.05.10.png) |
| 🍀 Clover App Launcher | ⚡ Launcher Commands (`>`) |
| ![Clover App Launcher](screenshots/screenshot-2026-12-05_00.04.14.png) | ![Launcher Commands](screenshots/screenshot-2026-12-05_00.04.22.png) |

</div>

---

## ✨ Features

- **🍀 Animated Launcher (`Clover` & `Omnitrix` skins):** Press `SUPER` to search apps in a rotating radial clover layout, or switch skins in **Settings → Interface → App launcher → Launcher skin** (or restore the original launcher anytime). Type `>` for quick actions, `<` to search keybinds, or `wallpaper` to browse local wallpapers inline.
- **🪟 Desktop Widgets:** Includes a scalloped battery widget, analog clock, focus/stopwatch/countdown timers, CPU/RAM/Battery resource cards, GitHub contribution heatmap, Buffer Ducky, audio visualizer, weather, notes, to-do, and more. Toggle widgets, lock positions, blur, and shadows from the desktop context menu.
- **🏠 Dashboard & Configurable Bar:** View live system metrics, hardware info, updates, calendar, and tasks from **Dashboard → Home**, and customize the top bar by dragging modules between Left, Center, and Right zones in **Settings → Bar → Bar layout**.
- **🧩 Sidebars & Notification Bubbles:** Left and right sidebars bring together date/weather, AI assistant, media controls, quick toggles (Wi-Fi, Bluetooth, Caffeine, Audio, Night Light), brightness/volume sliders, notifications, and calendar tools — alongside fluid liquid-drop notification bubbles extending from the bar island.
- **⌨️ Cheatsheet & Typing Test (`Super + /`):** Browse active Hyprland keybinds or switch to the built-in typing test featuring time, words, and zen modes, a live keyboard preview, custom word packs, and score history.

---

## 🎨 Community Presets

Share your whole desktop with one button, or try someone else's in a click.

**[end4-pCpresets](https://github.com/pctrade/end4-pCpresets)** is the community gallery for this shell. Open **Dashboard → Presets**, pick a preset and press **Download** to try it or **Install** to keep it. Made your own? Press **Upload**, choose a screenshot, and it is sent for you with one click. The first time, a terminal opens to install the [GitHub CLI](https://cli.github.com) (`gh`) and sign you in; if you skip that, the shell opens a GitHub page where you can drag the folder in instead. **Remove from gallery** takes your own preset back out.

- 🔒 **Private by design:** Nothing is collected from you — the shell only reads public files from GitHub.
- 🧹 **Clean exports:** Personal paths, keys, and commands are stripped before anything is shared.
- ✅ **Automated checks:** Every preset is checked automatically before merging.
- 👤 **Yours stays yours:** Only the author who shared a preset can update or remove it.

[Browse the gallery](https://github.com/pctrade/end4-pCpresets) · [How to share yours](https://github.com/pctrade/end4-pCpresets#share-your-preset)

---

## ⚡ Installation

Clone this repository and run the installer as your desktop user.

```bash
git clone https://github.com/rubberpirate/end4-enhanced.git
cd end4-enhanced
./install.sh        # Migrate an existing illogical-impulse installation
./install.sh full   # Install illogical-impulse, then migrate
```

Choose one of the two commands. Full mode runs the [upstream installer](https://ii.clsty.link/en/ii-qs/01setup/#automated-installation), which may prompt for input or sudo.

Both modes install the Quickshell, Hyprland, and Fish dotfiles under `~/.config` and set end4-enhanced as the Hyprland startup shell. Existing illogical-impulse preferences, Hyprland custom overrides, and monitor layouts are kept. The installer prints the location of its backups.

Run the installer from a Hyprland terminal to switch the running shell immediately. From a TTY, the shell starts at the next Hyprland login.

Run `./install.sh update` from your checkout or choose **Update Dots** in Settings → About to pull the current branch with a fast-forward-only merge and install the updated dotfiles. Keep the checkout in place so the button can find the installer.

### ⚙️ Settings keybind

To toggle the settings panel from Hyprland, add this binding to your config:

```lua
hl.bind("SUPER + escape", hl.dsp.global("quickshell:settingsToggle"), {description = "Toggle settings"})
```

> [!NOTE]
> Settings is an overlay panel rather than a regular window, so `Super + Q` will not close it. Use the same keybind to toggle it or press `Escape`.

---

## ❓ FAQ

### Phone integration

Install the [latest ii tools APK](https://github.com/P3DROVFX/ii-tools/releases/latest) on Android.

Open **Settings → Phone**, select **ii tools**, then choose **Configure → Pair a phone**. The Link helper card provides the matching helper download and a rebuild option. Scan the QR code in the Android app. The **Phone** tab in the left sidebar provides device actions and the Mirror, Webcam, Mic, and Stats controls. The Mirror tab shows an install guide if scrcpy is missing.

Android pairing also works over USB with ADB installed and USB debugging approved on the phone. For iPhone, iPad, and other browsers, enable **Web access** in the ii tools configuration and follow the pairing guide. The web companion and web password unlock are off by default.

Locking from ii tools opens Quickshell’s built-in lock screen. To unlock from the app, enter your Linux account password or use biometrics on the phone selected in **Phone → ii tools → Phone biometric unlock**. A screen locked by Hyprlock still uses Hyprlock’s local authentication.

Press **Super+Shift+S** to capture a region. Right-drag to annotate it before copying, or use the screenshot preview to save, edit, extract text, or send the capture to the phone. Search for **Screenshots** to open the clipboard image utility.

The phone integration and screenshot tools are adapted from [ii-p3drovfx](https://github.com/P3DROVFX/ii-p3drovfx). Press **Super** for grouped search. Find the other launcher styles under **Interface → App launcher**.

### Where is the desktop battery widget?

The base config includes a scalloped battery widget with an animated charge ring, percentage, and charging estimate. Toggle it under **Settings → Desktop → Widgets → Battery** or **Desktop Menu → Widgets → Battery**. Unlock widget positions to move or resize it. See the [battery widget notes](modules/ii/background/widgets/battery/README.md).

### How do I use the launcher and see keybinds?

- Open the launcher (`SUPER`) and type to search apps, or type `<` to browse configured keybinds. Use arrow keys, `Tab`, or the mouse wheel to rotate through results, and press `Enter` to activate.
- Type `>` for Wallpaper, Theme, Settings, and session commands, or type `wallpaper` to pick local wallpapers inline.
- Enable **Settings → Interface → App launcher → Use old app launcher** to restore the original launcher. `SUPER + Tab` opens the workspace overview, and `Super + /` opens the **Cheatsheet** (**Keybinds** & **Typing test**). See the [launcher notes](modules/ii/launcher/README.md) for more details.

### Why doesn't Settings have a search bar?

The launcher already searches Settings — open the launcher (`SUPER`) and type what you're looking for (e.g., `wallpaper`, `bar`, `blur`) to match page names and section keywords and jump straight to the right Settings page.

---

Want to help? See [contributing.md](contributing.md) for the code layout, widget guidelines, and checks to run before opening a pull request.

## 🙏 Credits

Huge thanks to the creators whose work made this shell possible:

- **[@end-4](https://github.com/end-4)** — for creating [dots-hyprland](https://github.com/end-4/dots-hyprland) / `illogical-impulse`, the original shell and dotfiles architecture.
- **[@pctrade](https://github.com/pctrade)** — for creating [end4-pC](https://github.com/pctrade/end4-pC) and [end4-pCpresets](https://github.com/pctrade/end4-pCpresets), on which this fork is built.
- **[@LilaccFlowerr](https://github.com/LilaccFlowerr)** — for creating [Nebula](https://github.com/LilaccFlowerr/Nebula), from which the clover app launcher and scalloped battery widget were adapted.
- **[@P3DROVFX](https://github.com/P3DROVFX)** created the [ii tools Android app](https://github.com/P3DROVFX/ii-tools) and [ii-p3drovfx](https://github.com/P3DROVFX/ii-p3drovfx), the source of this fork’s phone integration and screenshot tools.

---

<div align="center">

Made with ❤️ — feel free to fork and make it your own

</div>
