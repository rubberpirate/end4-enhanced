pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import qs.modules.common.functions

Singleton {
    id: root
    property string filePath: Directories.shellConfigPath
    property alias options: configOptionsJsonAdapter
    property bool ready: false
    property int readWriteDelay: 50 // milliseconds
    property bool blockWrites: false

    function setNestedValue(nestedKey, value) {
        let keys = nestedKey.split(".");
        let obj = root.options;
        let parents = [obj];

        // Traverse and collect parent objects
        for (let i = 0; i < keys.length - 1; ++i) {
            if (!obj[keys[i]] || typeof obj[keys[i]] !== "object") {
                obj[keys[i]] = {};
            }
            obj = obj[keys[i]];
            parents.push(obj);
        }

        // Convert value to correct type using JSON.parse when safe
        let convertedValue = value;
        if (typeof value === "string") {
            let trimmed = value.trim();
            if (trimmed === "true" || trimmed === "false" || !isNaN(Number(trimmed))) {
                try {
                    convertedValue = JSON.parse(trimmed);
                } catch (e) {
                    convertedValue = value;
                }
            }
        }

        obj[keys[keys.length - 1]] = convertedValue;
    }

    Timer {
        id: fileReloadTimer
        interval: root.readWriteDelay
        repeat: false
        onTriggered: {
            configFileView.reload()
        }
    }

    Timer {
        id: fileWriteTimer
        interval: root.readWriteDelay
        repeat: false
        onTriggered: {
            configFileView.writeAdapter()
        }
    }

    FileView {
        id: configFileView
        path: root.filePath
        watchChanges: true
        blockWrites: root.blockWrites
        onFileChanged: fileReloadTimer.restart()
        onAdapterUpdated: fileWriteTimer.restart()
        onLoaded: root.ready = true
        onLoadFailed: error => {
            if (error == FileViewError.FileNotFound) {
                writeAdapter();
            }
        }

        JsonAdapter {
            id: configOptionsJsonAdapter

            property string panelFamily: "ii" // "ii", "waffle"

            property JsonObject phone: JsonObject {
                // Active phone integration service: "" (auto/legacy), "iiTools", "kdeconnect", "off"
                property string service: "iiTools"
                property bool kdeconnectEnabled: true
                // Shell actions offered to the phone through KDE Connect's Run Command plugin
                // (mirror, recording, media, lock...). Written into kdeconnect's own config.
                property bool remoteCommands: true
                // Keep phone notifications in the desktop list/popups too, not only the Phone tab
                property bool mirrorNotificationsToDesktop: true
                property bool showPeripheralCards: true
                property JsonObject contacts: JsonObject {
                    property bool enabled: true
                    property list<string> favoriteIds: []
                    property bool showAvatars: true
                    property string sortBy: "first" // "first" | "last"
                    // Android exports every raw contact from every sync adapter, so
                    // spam lists and SIM imports show up as bare phone numbers
                    property bool hideUnnamed: true
                }
                property JsonObject scrcpy: JsonObject {
                    property bool stayAwake: false  // bare scrcpy default — don't add overhead
                    property bool turnScreenOff: false  // turning screen off causes input delay on Samsung (touch sampling rate drops)
                    property bool noPowerOn: false  // bare scrcpy default
                    property bool noAudio: false
                    property bool showTouches: false
                    property bool fullscreen: false
                    property bool alwaysOnTop: false
                    property int maxFps: 0  // 0 = use device's native frame rate (matches bare `scrcpy`)
                    // 8M starved a 120 Hz phone screen of bits (about 65 kbit a frame) and the picture
                    // smeared in motion; USB has the room, and the network is capped below.
                    property string bitRate: "20M"
                    property int maxSize: 0
                    property int videoBuffer: 0  // scrcpy 4.0 default is 0ms — 80ms adds visible latency
                    property bool useWireless: false
                    property bool autoWirelessIp: true  // resolve IP live from KDE Connect instead of the manual field
                    // Android 11+ wireless debugging re-rolls its port whenever adbd restarts (a screen
                    // unlock is enough), which kills any running scrcpy. `adb tcpip 5555` pins a classic
                    // TCP port that survives those restarts, until the phone reboots. Off by default:
                    // it reconfigures the phone's debugging daemon, which is the user's call to make.
                    property bool pinAdbPort: false
                    // Off when an external keeper (such as adbkeeper) owns the wireless adb link. Two keepers
                    // fight over it and leave two transports for one phone, and plain `adb` then fails with
                    // "more than one device". Off, the shell only reads `adb devices`.
                    property bool manageAdbConnection: true
                    // adbd comes back a few seconds after each restart, but whatever was
                    // mirroring died with it — reopen the same window once the phone answers.
                    property bool autoResume: true
                    // Caps for a session that runs over the network. Wi-Fi latency is
                    // jitter (power save, roaming scans, two hops through the AP), not
                    // bandwidth: fewer frames and bits mean shorter queues on the air.
                    // Only ever tightens the settings above; USB keeps them as they are.
                    property JsonObject wireless: JsonObject {
                        property bool limit: true
                        property int maxFps: 60
                        property string bitRate: "14M"
                        property int maxSize: 0
                        property string codec: "auto"
                    }
                    property string wirelessIp: ""
                    property string wirelessPort: "5555"
                    property bool showTerminal: false
                    // "uhid" makes the phone see a real hardware keyboard: accents, dead keys and the
                    // PC's layout work, and shortcuts reach apps. "sdk" is scrcpy's old injected-text
                    // mode, for the phones where UHID is refused.
                    property string keyboardMode: "uhid"
                    // Copy on either side, paste on the other, while a mirror is open.
                    property bool clipboardSync: true
                    // Phone screen recordings (scrcpy --record). Empty folder means ~/Videos.
                    property JsonObject recording: JsonObject {
                        property string folder: ""
                        property bool withAudio: true
                        // Its own quality, not the mirror's: a recording has no latency to
                        // protect, and a 60 fps file spends its bits on sharper frames than
                        // the phone's 120 Hz refresh would leave per frame. Over the network
                        // it is held to 16M, and to 6M on a weak link.
                        property string bitRate: "24M"
                        property int maxFps: 60
                    }
                    // The mirror the Phone sidebar draws inside itself.
                    property JsonObject embed: JsonObject {
                        // Off sends the Mirror card back to opening a separate
                        // scrcpy window, which is what it did before the
                        // sidebar could draw the phone itself.
                        property bool enabled: true
                        // The sidebar unloads its content soon after closing, which
                        // took the mirror down with it and made every trip back pay
                        // for a fresh connection. The session outlives the page by
                        // this much; the phone is still encoding during it, so 0
                        // turns the behaviour off entirely.
                        property int keepWarmSeconds: 120
                    }
                    property JsonObject appMode: JsonObject {
                        property bool enabled: true
                        property bool showAppIcons: true // Pull each app's launcher icon off the phone over adb
                        property string iconShape: "oneui" // Launcher-style mask for those icons, keys in AndroidIconMask.shapes
                        property bool flexDisplay: true
                        // What to do with the phone when a session ends: "home" leaves it on its
                        // home screen and unlocked, "continue" moves the app back to the phone's
                        // own screen instead of destroying it, "lock" puts the phone to sleep.
                        property string onSessionEnd: "home"
                        // Wake the phone and dismiss its lockscreen before launching. Only gets
                        // through when the phone already trusts this situation (extended unlock);
                        // a phone that wants its PIN is left alone and gets the unlock mirror.
                        property bool autoUnlock: true
                        property int displayWidth: 1280
                        property int displayHeight: 960
                        property int density: 160
                        property bool keepActive: true
                        property bool systemDecorations: true
                        property list<string> favoritePackages: []
                    }
                }
                property JsonObject webcam: JsonObject {
                    property bool enabled: false
                    property string cameraFacing: "front" // "front" | "back"
                    property string resolution: "1280x720" // "640x480" | "1280x720" | "1920x1080"
                    property int fps: 30
                    property string bitrate: "4M"
                    property bool mirrorHorizontally: false
                    property int rotateDegrees: 0 // 0 | 90 | 180 | 270
                    property string connection: "wifi" // "wifi" | "usb"
                    property string wifiIp: ""
                    property int port: 4747
                }
                property JsonObject microphone: JsonObject {
                    property bool enabled: false
                    property string connection: "wifi"
                    property string wifiIp: ""
                    property int port: 4748
                    property bool noiseSuppression: false
                    property bool echoCancellation: false
                    property bool autoGainControl: false
                    property int micGain: 100
                    property bool setAsDefault: false
                }
            }

            property JsonObject iiTools: JsonObject {
                property bool enable: true
                // The paired phone is the Phone tab's device (over KDE Connect's entry for
                // the same phone): ii tools drives the dock, widgets and toggles.
                property bool primary: true
                // TCP for the link, UDP for discovery (the same number).
                property int port: 47210
                property JsonObject remote: JsonObject {
                    property bool enable: true
                    property string biometricUnlockDevice: ""
                    // Shut down or restart the PC from the phone (the app asks first).
                    property bool power: true
                }
                // The PC's audio from the phone: devices, apps, EasyEffects.
                property JsonObject audio: JsonObject {
                    property bool enable: true
                }
                // The phone's media players on the PC (as MPRIS players: media widgets, keys).
                property JsonObject media: JsonObject {
                    property bool enable: true
                }
                // CPU, GPU, RAM and FPS on the phone, sampled only while its panel is open.
                property JsonObject perf: JsonObject {
                    property bool enable: true
                }
                // Tell the phone this PC's MAC addresses, so the app can wake it (Wake-on-LAN).
                property JsonObject wol: JsonObject {
                    property bool enable: true
                }
                // Tell the phone this PC's tailnet address when Tailscale is connected.
                property JsonObject tailscale: JsonObject {
                    property bool enable: false
                }
                property JsonObject usb: JsonObject {
                    property bool enable: true
                }
                // Other PCs linked to this one, straight from helper to helper (paired once
                // through the phone): the copied text and images go to them.
                property JsonObject pcLink: JsonObject {
                    property bool enable: true
                    property bool clipboard: true
                }
                // Do Not Disturb both ways: the shell's own (and chosen modes) silence the
                // phone; the phone's turns on the shell's, or a mode.
                property JsonObject dnd: JsonObject {
                    property bool enable: true
                    property bool phoneFollowsShell: true
                    // Modes that also silence the phone while active.
                    property list<string> modes: []
                    property bool shellFollowsPhone: true
                    // What the phone's DND turns on here: "" for the shell's own DND, or a mode id.
                    property string phoneTurnsOn: ""
                }
                // The PC's timers, recording, alarm and progress as Live Updates on the phone.
                property JsonObject pcLive: JsonObject {
                    property bool enable: true
                }
                // Focus and timers: control pomodoro, timers, stopwatch and alarms from the phone.
                property JsonObject focus: JsonObject {
                    property bool enable: true
                }
                // Voice & meeting console: Discord call controls, speaking roster, and active sensors.
                property JsonObject voice: JsonObject {
                    property bool enable: true
                }
                // What plays on the PC as a media player on the phone (lock screen,
                // Quick Settings), controlling the shell's active player.
                property JsonObject pcMedia: JsonObject {
                    property bool enable: true
                }
                // Media handoff: a web page playing here (xesam:url) continues on the phone
                // at the same point, from the phone's card or, on lock, a notification.
                property JsonObject handoff: JsonObject {
                    property bool onLock: true
                }
                // The PC's wallpaper as the phone's home and lock wallpaper, for a phone that
                // turned "Use the PC's wallpaper" on (a 3840 px JPEG, once per image).
                property JsonObject wallSync: JsonObject {
                    property bool enable: true
                }
                // The desktop wallpaper behind the phone's PC card (a 1080 px JPEG, once per image).
                property JsonObject look: JsonObject {
                    property bool enable: true
                }
                // The phone's storage in the file manager (SFTP + sshfs, as KDE Connect).
                property JsonObject files: JsonObject {
                    property bool enable: true
                }
                // Browse the phone's photos and videos in the Phone tab (read-only).
                property JsonObject gallery: JsonObject {
                    property bool enable: true
                }
                // The phone as this PC's touchpad (uinput: the input group) and keyboard.
                property JsonObject touchpad: JsonObject {
                    property bool enable: true
                }
                // A call's audio on this PC: it becomes the phone's Bluetooth headset (HFP)
                // for that call only. Needs the phone paired over Bluetooth.
                // The phone as a drawing pad for live draw, mapped onto the focused screen.
                property JsonObject draw: JsonObject {
                    property bool enable: true
                }
                property JsonObject present: JsonObject {
                    property bool enable: true
                }
                property JsonObject screen: JsonObject {
                    // Resolution, refresh, scale, side and bitrate are the phone's to choose.
                    property bool enable: true
                    // The screen may go over Wi-Fi through the link when no USB is plugged.
                    property bool wireless: true
                    // Keep playing on this PC too (capture default sink's monitor) instead
                    // of moving every stream onto a silent virtual sink.
                    property bool keepPcAudio: true
                }
                // The phone's camera as this PC's webcam over ii link, instead of DroidCam.
                property JsonObject camera: JsonObject {
                    property bool enable: true
                    property bool useDroidcam: false
                    // "auto": a v4l2loopback device when the module is there (every app
                    // sees it), else a PipeWire camera (no kernel module, fewer apps).
                    property string output: "auto" // "auto" | "v4l2" | "pipewire"
                }
                // The phone's microphone as this PC's mic over ii link (PipeWire source
                // `ii-tools-mic`), instead of scrcpy or DroidCam.
                property JsonObject mic: JsonObject {
                    property bool enable: true
                    property bool useDroidcam: false
                }
                property JsonObject callAudio: JsonObject {
                    property bool enable: true
                    // Every call on the PC by itself (ringing or dialled); off, only on request.
                    property bool auto: true
                }
                // The phone's next alarm, contacts with photos, battery and network, from
                // the app instead of ADB and KDE Connect.
                property JsonObject phoneData: JsonObject {
                    property bool enable: true
                }
                // The phone's calendars (Google, Samsung, Outlook…) in the Timetable, beside or
                // instead of khal. `hidden`/`shown` are phone calendar ids the user chose; one
                // never chosen follows the phone's own visibility. `prefer` is the source kept
                // when khal and the phone hold the same event ("khal" | "phone").
                property JsonObject calendar: JsonObject {
                    property bool enable: true
                    property bool write: true
                    property bool dedupe: true
                    property string prefer: "khal"
                    property bool colors: true
                    property bool hideDeclined: true
                    property bool notify: false
                    property list<string> hidden: []
                    property list<string> shown: []
                }
                // Screenshots both ways: the PC's go to the phone's gallery (queued until
                // it connects), the phone's land in Pictures/Screenshots/Phone with the
                // screenshot preview.
                property JsonObject screenshots: JsonObject {
                    property bool enable: true
                    // Every PC screenshot to the phone's gallery; off, the screenshot
                    // preview offers "Save to phone gallery" instead.
                    property bool autoToPhone: true
                }
                // The clipboard both ways, images included: what is copied here reaches
                // the phone while the link is up; the phone sends its own on request.
                property JsonObject clipboard: JsonObject {
                    property bool enable: true
                    // Let the phone browse cliphist entries and pull older copies.
                    property bool history: true
                }
                // "Send to PC" in the phone's share sheet: links to the browser or the AI
                // chat, text to notes, reminders or tasks, files to the shelf or the AI.
                property JsonObject share: JsonObject {
                    property bool enable: true
                }
                // Phone notifications over the link: Phone tab and popups, with icons,
                // images, actions and replies. KDE Connect's copies are then left out.
                property JsonObject notifications: JsonObject {
                    property bool enable: true
                }
                // Verification codes in the phone's notifications (SMS or app) become a popup
                // here with Copy; copied codes stay out of the clipboard history and are
                // cleared after a while.
                property JsonObject otp: JsonObject {
                    property bool enable: true
                    property bool autoCopy: true
                    property int clearAfter: 60 // seconds, 0 keeps it
                }
                // Calls reported by the app: the call card follows the phone and its buttons
                // work without ADB. Off, or app not reporting: the ADB path as before.
                property JsonObject calls: JsonObject {
                    property bool enable: true
                    // Pause playing PC MPRIS players while a call rings or is active, and
                    // resume only those still paused when it ends (both ii link and ADB).
                    property bool pauseMedia: true
                }
                // Images shared from the phone become the wallpaper (desktop, lock or both).
                property JsonObject wallpaper: JsonObject {
                    property bool enable: true
                }
                // The phone as a stream deck: the shell's actions, apps and these commands.
                property JsonObject deck: JsonObject {
                    property bool enable: true
                    // [{ id, name, icon, command }]: run with bash -c when tapped.
                    property list<var> commands: []
                }
                property JsonObject liveUpdates: JsonObject {
                    property bool enable: true
                }
                // The phone's screen time in the usage app (PC / Phone / All) and the bedtime
                // record. Costs nothing until the app shares it (its own toggle and usage access).
                property JsonObject usage: JsonObject {
                    property bool enable: true
                }
                // The phone's health data (Samsung Health, Health Connect) for ii Vitals.
                // Nothing flows until the app's own "Share with the PC" is on as well.
                property JsonObject vitals: JsonObject {
                    property bool enable: false
                }
                property JsonObject web: JsonObject {
                    property bool enable: false
                    property bool unlock: false
                    property string mode: "local"
                    property string name: ""
                    property int port: 47211
                    property int setupPort: 47212
                }
            }

            property JsonObject localsend: JsonObject {
                property bool autoStart: true
                property string downloadPath: Directories.localSendDownloadPath.replace("file://", "")
                property bool showNotifications: true
                property bool preferPopupOverNotification: true
            }

            property list<var> bluetoothDeviceImages: []

            property JsonObject policies: JsonObject {
                property int phone: 1
                property int ai: 1 // 0: No | 1: Yes | 2: Local
                property int weeb: 1 // 0: No | 1: Open | 2: Closet
            }

            property JsonObject ai: JsonObject {
                property string systemPrompt: "## Style\n- Use casual tone, don't be formal!\n- Always be brief and to the point, unless asked otherwise\n- Don't repeat the user's question\n- Be approachable: Avoid using overly complicated, domain-specific terms and provide analogies when asked to explain a concept\n\n## Context (ignore when irrelevant)\n- You are a helpful and inspiring sidebar assistant on a {DISTRO} Linux system\n- Desktop environment: {DE}\n- Current date & time: {DATETIME}\n- Focused app: {WINDOWCLASS}\n\n## Presentation\n- Use Markdown features in your response: \n  - **Bold** text to **highlight keywords** in your response\n  - **Split long information into small sections** with h2 headers and a relevant emoji at the start of it (for example `## 🐧 Linux`). Bullet points are preferred over long paragraphs, unless you're offering writing support or instructed otherwise by the user.\n- Asked to compare different options? You should firstly use a table to compare the main aspects, then elaborate or include relevant comments from online forums *after* the table. Make sure to provide a final recommendation for the user's use case!\n- Use LaTeX formatting for mathematical and scientific notations whenever appropriate. Enclose all LaTeX '$$' delimiters. NEVER generate LaTeX code in a latex block unless the user explicitly asks for it. DO NOT use LaTeX for regular documents (resumes, letters, essays, CVs, etc.).\n\nThanks!\n"
                property string tool: "functions" // search, functions, or none
                property string vllmEndpoint: "http://localhost:8000"
                property list<var> extraModels: [
                    {
                        "api_format": "openai", // Most of the time you want "openai". Use "gemini" for Google's models
                        "description": "This is a custom model. Edit the config to add more! | Anyway, this is DeepSeek R1 Distill LLaMA 70B",
                        "endpoint": "https://openrouter.ai/api/v1/chat/completions",
                        "homepage": "https://openrouter.ai/deepseek/deepseek-r1-distill-llama-70b:free", // Not mandatory
                        "icon": "spark-symbolic", // Not mandatory
                        "key_get_link": "https://openrouter.ai/settings/keys", // Not mandatory
                        "key_id": "openrouter",
                        "model": "deepseek/deepseek-r1-distill-llama-70b:free",
                        "name": "Custom: DS R1 Dstl. LLaMA 70B",
                        "requires_key": true
                    }
                ]
            }

            property JsonObject appearance: JsonObject {
                property string uiBackground: "themed"
                property bool extraBackgroundTint: true
                property int fakeScreenRounding: 2 // 0: None | 1: Always | 2: When not fullscreen
                property JsonObject icons: JsonObject {
                    property string theme: "Tela"
                    property bool followScheme: true
                    property bool dynamicColor: true
                    property bool preventBreezeOverride: true
                    property int keepGenerated: 6
                    property string lightVariant: "" // Optional explicit override, empty = auto
                    property string darkVariant: ""
                }
                property JsonObject fonts: JsonObject {
                    property string main: "Google Sans Flex"
                    property string numbers: "Google Sans Flex"
                    property string title: "Google Sans Flex"
                    property string iconNerd: "JetBrains Mono NF"
                    property string monospace: "JetBrains Mono NF"
                    property string reading: "Readex Pro"
                    property string expressive: "Space Grotesk"
                }
                property JsonObject transparency: JsonObject {
                    property bool enable: false
                    property bool automatic: true
                    property real backgroundTransparency: 0.11
                    property real contentTransparency: 0.57
                }
                property JsonObject wallpaperTheming: JsonObject {
                    property bool enableAppsAndShell: true
                    property bool enableQtApps: true
                    property bool lockKonsoleColors: true
                    property bool enableTerminal: true
                    property JsonObject terminalGenerationProps: JsonObject {
                        property real harmony: 0.6
                        property real harmonizeThreshold: 100
                        property real termFgBoost: 0.35
                        property bool forceDarkMode: false
                    }
                }
                property JsonObject palette: JsonObject {
                    property string type: "auto" // Allowed: auto, scheme-content, scheme-expressive, scheme-fidelity, scheme-fruit-salad, scheme-monochrome, scheme-neutral, scheme-rainbow, scheme-tonal-spot
                    property string accentColor: ""
                    property string namedScheme: "" // "" = from wallpaper. Allowed: any file name in scripts/colors/schemes (gruvbox)
                    property string namedSchemePrimary: ""
                    property string namedSchemeSecondary: ""
                }
            }

            property JsonObject audio: JsonObject {
                // Values in %
                property JsonObject protection: JsonObject {
                    // Prevent sudden bangs
                    property bool enable: false
                    property real maxAllowedIncrease: 10
                    property real maxAllowed: 99
                }
            }

            property JsonObject profile: JsonObject {
                property string avatarPath: ""
                property string avatarPicture: ""
                property string descriptionText: "::distro::"
                property string displayName: ""
                property bool onlinePresets: false
                property bool uploadGuideSeen: false

            }

            property JsonObject hyprland: JsonObject {
                property JsonObject animations: JsonObject {
                    property string animation: "normal"
                    property bool enable: true
                }
                property JsonObject autostartApps: JsonObject {
                    property bool enable: false
                    property list<var> apps: []
                }
                property JsonObject decoration: JsonObject {
                    property int rounding: 22
                    property real activeOpacity: 1.0
                    property real inactiveOpacity: 0.9
                    property JsonObject blur: JsonObject {
                        property bool enabled: true
                        property int size: 1
                        property int passes: 3
                    }
                    property JsonObject shadow: JsonObject {
                        property bool enabled: true
                        property int range: 4
                    }
                }
                property JsonObject general: JsonObject {
                    property int borderSize: 1
                    property int gapsIn: 2
                    property int gapsOut: 5
                    property string layout: "dwindle"
                    // Window border colors. Disabled by default so the colors
                    // generated by matugen in hyprland/colors.lua keep applying.
                    property JsonObject borderColor: JsonObject {
                        property bool enable: false
                        // Palette roles, resolved by Appearance.getColorFromName()
                        property string activeRole: "layer0Border"
                        property string inactiveRole: "layer0Border"
                        property real activeOpacity: 0.47
                        property real inactiveOpacity: 0.2
                    }
                }
                property JsonObject idle: JsonObject {
                    property int lock: 300
                    property int screenOff: 600
                    property int suspend: 10800
                }
                property JsonObject input: JsonObject {
                    property string kbLayout: "us"
                    property bool numlock: true
                    property int repeatDelay: 250
                    property int repeatRate: 35
                    property int followMouse: 1
                    property JsonObject touchpad: JsonObject {
                        property bool naturalScroll: false
                        property bool disableWhileTyping: true
                        property bool clickfingerBehavior: false
                        property real scrollFactor: 0.7
                    }
                }
                property JsonObject misc: JsonObject {
                    property bool focusOnActivate: false
                }
            }

            property JsonObject apps: JsonObject {
                property string bluetooth: "kcmshell6 kcm_bluetooth"
                property string changePassword: "kitty -1 --hold=yes fish -i -c 'passwd'"
                property string network: "kcmshell6 kcm_networkmanagement"
                property string manageUser: "kcmshell6 kcm_users"
                property string networkEthernet: "kcmshell6 kcm_networkmanagement"
                property string taskManager: "plasma-systemmonitor --page-name Processes"
                property string terminal: "kitty -1" // This is only for shell actions
                property string update: "kitty -1 --hold=yes fish -i -c 'pkexec pacman -Syu'"
                property string volumeMixer: `~/.config/hypr/hyprland/scripts/launch_first_available.sh "pavucontrol-qt" "pavucontrol"`
            }

            property JsonObject settings: JsonObject {
                property string style: "default" // default - minimal - dashboard
                property real borderSize: 1
                property real animationSpeed: 1
                property string borderColor: "layer0Border"
                property list<string> collapsedSections: []
            }

            property JsonObject cheatsheet: JsonObject {
                property string superKey: ""
                property bool useMacSymbol: false
                property bool useFnSymbol: false
                property bool useMouseSymbol: false
                property bool filterUnbinds: true
                property bool splitButtons: false
                property bool commandsTagsSidebar: false
                property JsonObject fontSize: JsonObject {
                    property int key: Appearance.font.pixelSize.smaller
                    property int comment: Appearance.font.pixelSize.smaller
                }
                property JsonObject typingTest: JsonObject {
                    property string language: "english_1k"
                    property string mode: "time"
                    property bool zenGuided: false
                    property int time: 30
                    property int words: 50
                    property bool punctuation: false
                    property bool numbers: false
                    property bool showLiveWpm: false
                    property bool showLiveAccuracy: false
                    property bool smoothCaret: true
                    property int fontSize: 26
                    property int visibleLines: 3
                    property string caretStyle: "line" // line, block, underline, off
                    property bool highlightCurrentWord: false
                    property bool blindMode: false
                    property bool quickRestart: false
                    property bool finishOnLastWord: true
                    property JsonObject keyboard: JsonObject {
                        property bool enable: true
                        property string layout: "qwerty" // qwerty, qwertz, azerty, dvorak, colemak
                        property bool highlightNextKey: true
                    }
                    property JsonObject sounds: JsonObject {
                        property bool enable: true
                        property string theme: "click1"
                        property string errorTheme: "error1"
                        property int volume: 55
                        property bool errorSound: true
                    }
                    property JsonObject history: JsonObject {
                        property bool enable: true
                        property int maxEntries: 100
                    }
                }
            }

            property JsonObject background: JsonObject {
                property string lockWall: ""
                property bool widgetsLocked: false
                property JsonObject collage: JsonObject {
                    property bool enable: false
                    property int gap: 30
                    property int margin: 30
                    property int radius: 30
                    property int primaryId: 1
                    property int nextId: 2
                    property string tree: "{\"t\":\"leaf\",\"id\":1,\"img\":\"\"}"
                }
                property bool showGrid: true
                property bool showBlur: false
                property real blurRadius: 32
                property string splitRatio: "100" // 25 50 100
                property string splitSide: "left"
                property bool showSnapLines: true
                property JsonObject widgets: JsonObject {
                    property bool blurWidgets: false
                    property real blurRadius: 32
                    property JsonObject glass: JsonObject {
                        property bool enable: false
                        property string tint: "transparent"
                        property real tintStrength: 0.3
                        property real rimWidth: 16
                        property real pull: 26
                        property real split: 0.06
                        property real haze: 3
                        property real vividness: 1.3
                        property real sheen: 0.55
                    }
                    property bool shadow: true
                    property list<string> menuHidden: []
                    property JsonObject clock: JsonObject {
                        property bool enable: true
                        property bool showOnlyWhenLocked: false
                        property string placementStrategy: "leastBusy" // "free", "leastBusy", "mostBusy"
                        property real x: 100
                        property real y: 100
                        property real z: 0
                        property string style: "cookie"        // Options: "cookie", "digital", "daily", "pixel"
                        property string color: ""
                        property string styleLocked: "cookie"  // Options: "cookie", "digital", "daily", "pixel"
                        property JsonObject cookie: JsonObject {
                            property bool aiStyling: false
                            property int sides: 14
                            property string dialNumberStyle: "full"   // Options: "dots" , "numbers", "full" , "none"
                            property string hourHandStyle: "fill"     // Options: "classic", "fill", "hollow", "hide"
                            property string minuteHandStyle: "medium" // Options "classic", "thin", "medium", "bold", "hide"
                            property string secondHandStyle: "dot"    // Options: "dot", "line", "classic", "hide"
                            property string dateStyle: "bubble"       // Options: "border", "rect", "bubble" , "hide"
                            property bool timeIndicators: true
                            property bool hourMarks: false
                            property bool dateInClock: true
                            property bool constantlyRotate: false
                            property bool useSineCookie: false
                        }
                        property JsonObject digital: JsonObject {
                            property bool adaptiveAlignment: true
                            property bool showDate: true
                            property bool animateChange: true
                            property bool vertical: false
                            property JsonObject font: JsonObject {
                                property string family: "Google Sans Flex"
                                property real weight: 350
                                property real width: 100
                                property real size: 90
                                property real roundness: 0
                            }
                        }
                        property JsonObject daily: JsonObject {
                            property string variant: "badge" // Options: "badge", "morning", "script", "bold"
                        }
                        property JsonObject pixel: JsonObject {
                            property string orientation: "vertical"
                        }
                        property JsonObject quote: JsonObject {
                            property bool enable: false
                            property string text: ""
                            property bool followClock: false
                        }
                    }
                    property JsonObject weather: JsonObject {
                        property bool enable: false
                        property string placementStrategy: "free" // "free", "leastBusy", "mostBusy"
                        property real x: 400
                        property real y: 100
                        property real z: 0
                        property string sizeMode: "1x3"
                        property bool expanded: false
                    }

                    property JsonObject calendar: JsonObject {
                        property bool enable: false
                        property string placementStrategy: "free" // "free", "leastBusy", "mostBusy"
                        property real x: 400
                        property real y: 100
                        property real z: 0
                        property string sizeMode: "2x2"
                    }
                    property JsonObject worldClock: JsonObject {
                        property bool enable: false
                        property list<string> timezones: ["Australia/Sydney", "Asia/Tokyo", "Europe/London", "America/New_York"]
                        property string placementStrategy: "free"
                        property real x: 400
                        property real y: 100
                        property real z: 0
                        property string sizeMode: "2x2"
                        property bool vertical: false
                        property int clockCount: 4 
                    }

                    property JsonObject notes: JsonObject {
                        property bool enable: false
                        property string placementStrategy: "free"
                        property real x: 400
                        property real y: 100
                        property real z: 0
                    }

                    property JsonObject todo: JsonObject {
                        property bool enable: false
                        property string placementStrategy: "free"
                        property real x: 400
                        property real y: 100
                        property real z: 0
                    }

                    property JsonObject userCard: JsonObject {
                        property bool enable: false
                        property string placementStrategy: "free"
                        property real x: 400
                        property real y: 100
                        property real z: 0
                        property string sizeMode: "1x2" 
                    }

                    property JsonObject images: JsonObject {
                        property bool enable: false
                        property string placementStrategy: "free"
                        property real x: 400
                        property real y: 100
                        property real z: 0
                    }

                    property JsonObject visualizer: JsonObject {
                        property bool enable: false
                        property string placementStrategy: "free"
                        property real x: 0
                        property real y: 0
                        property real z: -1000
                        property string style: "bars" // "bars", "mirror", "aurora", "ring", "dots"
                        property string colorSource: "theme" // "theme", "cover"
                        property real sensitivity: 1
                        property int height: 260 // mirror, aurora and dots
                        property int ringSize: 380
                    }

                    property JsonObject customImage: JsonObject {
                        property bool enable: false
                        property string placementStrategy: "free"
                        property real x: 400
                        property real y: 100
                        property real z: 0
                        property string path: ""
                        property string shape: "Cookie4Sided"
                        property real size: 200
                    }

                    property JsonObject imageCard: JsonObject {
                        property bool enable: false
                        property string placementStrategy: "free"
                        property real x: 400
                        property real y: 100
                        property real z: 0
                        property string path: ""
                        property string sizeMode: "1x2"
                    }

                    property JsonObject sticker: JsonObject {
                        property bool enable: false
                        property list<var> items: [] // if someone sees this and wants to add more stickers, make a PR too lazy 
                        property string placementStrategy: "free"
                        property real x: 400
                        property real y: 100
                        property real z: 0
                        property string path: ""
                        property real size: 200
                        property real rotation: 0
                        property string outlineColor: "#ffffff" //dont work =(
                        property real outlineWidth: 8
                    }

                    property JsonObject resources: JsonObject {
                        property bool enable: false
                        property string placementStrategy: "free"
                        property real x: 400
                        property real y: 100
                        property real z: 0
                        property bool vertical: false
                    }

                    property JsonObject battery: JsonObject {
                        property bool enable: true
                        property string placementStrategy: "free"
                        property real x: 600
                        property real y: 100
                        property real z: 0
                        property real size: 200
                    }

                    property JsonObject github: JsonObject {
                        property bool enable: false
                        property string username: "rubberpirate"
                        property string placementStrategy: "free"
                        property real x: 100
                        property real y: 500
                        property real z: 0
                    }

                    property JsonObject devices: JsonObject {
                        property bool enable: false
                        property string sizeMode: "2x2"
                        property string placementStrategy: "free"
                        property real x: 800
                        property real y: 100
                        property real z: 0
                    }

                    property JsonObject screentime: JsonObject {
                        property bool enable: false
                        property string sizeMode: "2x2"
                        property string placementStrategy: "free"
                        property real x: 200
                        property real y: 200
                        property real z: 0
                    }

                    property JsonObject ducky: JsonObject {
                        property bool enable: false
                        property string sizeMode: "2x2"
                        property string placementStrategy: "free"
                        property real x: 500
                        property real y: 200
                        property real z: 0
                    }

                    property JsonObject timers: JsonObject {
                        property bool enable: false
                        property string placementStrategy: "free"
                        property real x: 400
                        property real y: 100
                        property real z: 0
                        property bool vertical: false
                    }

                    property JsonObject media: JsonObject {
                        property bool enable: false
                        property bool showControls: true
                        property bool showLyrics: false
                        property bool showTitles: true
                        property string backgroundShape: "Cookie4Sided"
                        property string placementStrategy: "free" // "free", "leastBusy", "mostBusy"
                        property real x: 800
                        property real y: 500
                        property real z: 0
                        property string sizeMode: "1x3" 
                    }

                    property JsonObject customText: JsonObject {
                        property bool enable: false
                        property string placementStrategy: "free"
                        property real x: 400
                        property real y: 300
                        property real z: 0
                        property string content: "Hello world"
                        property string fontFamily: "Caveat"
                        property int fontSize: 72
                        property string color: "" // "" = automatic, otherwise an Appearance color name
                        property string alignment: "center" // "left", "center", "right"
                        property bool shadow: true
                    }
                }
                property JsonObject liveWallpaper: JsonObject {
                    property bool pauseOnBattery: false // Pause as soon as the charger is out
                    property real pauseBelowPercent: 0 // Or only under this charge, 0 to ignore
                }
                property list<string> screenList: [] 
                property string wallpaperPath: ""
                property bool centeredWallpaper: false
                property string centeredWallpaperShape: "Cookie7Sided"
                property int centeredWallpaperSize: 400
                property string centeredWallpaperColor: "primaryContainer"
                property bool centeredWallpaperOnlyWhenLocked: false
                property string centeredWallpaperImage: ""
                property string wallpaperAnimation: "magic"
                property bool enableWallpaperPreview: false
                property string thumbnailPath: ""
                property bool hideWhenFullscreen: true
                property JsonObject parallax: JsonObject {
                    property bool vertical: false
                    property bool autoVertical: false
                    property bool enableWorkspace: true
                    property real workspaceZoom: 1.0 // Relative to wallpaper size
                    property bool enableSidebar: true
                    property real widgetsFactor: 1.2
                }
            }

            property JsonObject bar: JsonObject {
                property JsonObject autoHide: JsonObject {
                    property bool enable: false
                    property int hoverRegionWidth: 2
                    property bool pushWindows: false
                    property JsonObject showWhenPressingSuper: JsonObject {
                        property bool enable: true
                        property int delay: 140
                    }
                }
                property bool showFrame: false
                property real frameThickness: 4
                property string frameColor: "black"
                property bool followFrameColor: false
                property bool centerOnlyReserveFrame: false
                property bool bottom: false // Instead of top
                property int cornerStyle: 0 // 0: Hug | 1: Float | 2: Plain rectangle | 3: M3 | 4: M3 Hug | 5: Panel | 6: Split Hug
                property string groupColor: "layer1"
                property bool floatStyleShadow: true // Show shadow behind bar when cornerStyle == 1 (Float)
                property string borderless: "pills"
                property list<var> widgetStyles: []
                property string topLeftIcon: "spark" // Options: "distro" or any icon name in ~/.config/quickshell/ii/assets/icons
                property bool showBackground: true
                property bool verbose: true
                property bool vertical: false
                property JsonObject resources: JsonObject {
                    property string style: "filled"
                    property bool showValue: false
                    property bool alwaysShowSwap: false
                    property bool alwaysShowCpu: true
                    property bool alwaysShowCpuTemp: false
                    property bool alwaysShowDisk: false
                    property bool alwaysShowRam: true
                    property int memoryWarningThreshold: 95
                    property int swapWarningThreshold: 85
                    property int cpuWarningThreshold: 90
                }

                property JsonObject aiUsage: JsonObject {
                    property bool claudeEnabled: true
                    property bool codexEnabled: true
                    property int tokenLimit: 1000000
                    property int updateInterval: 60
                }

                property JsonObject dynamicIsland: JsonObject {
                    property string visualizerStyle: "dots" // "dots", "wave", "none"
                    property bool showMediaControls: false
                    property string leftWidget: "none"
                    property string rightWidget: "none"
                }
                property JsonObject divider: JsonObject {
                    property string style: "rect" // rect - dot - space
                    property int spacing: 20
                }

                property JsonObject layouts: JsonObject {
                    property list<string> leftLayout: ["launcherButton", "workspaces", "activeWindow"]
                    property list<string> middleLayout: ["clockWidget"]
                    property list<string> rightLayout: ["sysTray", "utilButtons", "systemIcons", "powerButton"]
                }
                
                property list<string> screenList: [] // List of names, like "eDP-1", find out with 'hyprctl monitors' command
                property JsonObject battery: JsonObject {
                    property string style: "bar"
                    property bool showPercentage: true
                    property bool showCharging: true
                }
                property JsonObject utilButtons: JsonObject {
                    property bool showScreenSnip: true
                    property bool showColorPicker: true
                    property bool showMicToggle: false
                    property bool showKeyboardToggle: false
                    property bool showWallpaperToggle: true
                    property bool showDarkModeToggle: false
                    property bool showPerformanceProfileToggle: false
                    property bool showScreenRecord: false       
                    property bool isRecording: false
                }

                property JsonObject workspaces: JsonObject {
                    property bool monochromeIcons: true
                    property int shown: 10
                    property bool showAppIcons: false
                    property string indicatorStyle: "dot" // "dot" or "icon"
                    property string style: "default" // "default", "gnome", "dots", "ticks"
                    property bool alwaysShowNumbers: true
                    property int showNumberDelay: 300 // milliseconds
                    property list<string> numberMap: ["1", "2"] // Characters to show instead of numbers on workspace indicator
                    property bool useNerdFont: false
                }
                property JsonObject weather: JsonObject {
                    property bool enable: false
                    property bool enableGPS: true // gps based location
                    property string city: "" // When 'enableGPS' is false
                    property bool useUSCS: false // Instead of metric (SI) units
                    property int fetchInterval: 10 // minutes
                }
                property JsonObject indicators: JsonObject {
                    property JsonObject notifications: JsonObject {
                        property bool showUnreadCount: false
                    }
                }
                property JsonObject tooltips: JsonObject {
                    property bool enable: true
                    property bool clickToShow: false
                    property string style: "default"
                }
                property JsonObject media: JsonObject {
                    property string preferredPlayer: ""
                    property bool alwaysVisible: false
                    property bool onlyTitle: false
                    property int maxWidth: 280
                    property int minWidth: 100
                    property bool showLyrics: false
                }
            }

            property JsonObject battery: JsonObject {
                property int low: 20
                property int critical: 5
                property int full: 101
                property bool automaticSuspend: true
                property int suspend: 3
                property bool criticalNotify: true
                property int peripheralLow: 20
                property int peripheralCritical: 5
                property bool peripheralNotify: true
            }

            property JsonObject calendar: JsonObject {
                property string locale: "en-GB"
            }

            property JsonObject conflictKiller: JsonObject {
                property bool autoKillNotificationDaemons: false
                property bool autoKillTrays: false
            }

            property JsonObject crosshair: JsonObject {
                // Valorant crosshair format. Use https://www.vcrdb.net/builder
                property string code: "0;P;d;1;0l;10;0o;2;1b;0"
            }

            property JsonObject dock: JsonObject {
                property bool enable: false
                property bool showBackground: true
                property string style: "float" // float | hug
                property string position: "bottom" // bottom | left | right
                property bool showBorder: true
                property real borderWidth: 1
                property string borderColor: "layer0Border"
                property string backgroundColor: "layer0"
                property real radius: 23
                property bool followFrameColor: false
                property bool showPreviews: true
                property bool showTooltips: true // App name on hover; shown in the preview header when previews open
                property bool scrollToCycleWindows: false // Scroll on an app icon to focus its next/previous window
                property real iconSize: 33
                property real iconSpacing: 0
                property bool showPinButton: true
                property bool showAppsButton: true
                property bool showMedia: true
                property bool monochromeIcons: true
                property real height: 60
                property real magnification: 1.2
                property bool magnify: false
                property real hoverRegionHeight: 2
                property bool pinnedOnStartup: false
                property bool hoverToReveal: true // When false, only reveals on empty workspace
                property list<string> pinnedApps: [ // IDs of pinned entries
                    "org.kde.dolphin", "kitty",]
                property list<string> ignoredAppRegexes: []
            }

            property JsonObject interactions: JsonObject {
                property JsonObject scrolling: JsonObject {
                    property bool fasterTouchpadScroll: true // Apply shared touchpad sensitivity to scrollable views

                    // Both values multiply direct pixel movement and the angle fallback.
                    property real touchpadSensitivity: 3.5
                    property real touchpadScrollFactor: 1.0
                    // Legacy factors > 10 are divided by 450 to preserve relative
                    // preferences and per-list ratios, not the old absolute speed.

                    // Legacy fling/bounce options retained for config compatibility;
                    // direct touchpad tracking no longer adds inertia after release.
                    property real flingFriction: 0.002
                    property real flingStopThreshold: 0.01
                    property real bounceDamping: 0.3

                    // Legacy mouse options retained for config compatibility only.
                    // Native Qt scrolling does not use these or per-list boosts.
                    property int wheelScrollAmount: 100
                    property int wheelDurationMin: 200
                    property int wheelDurationMax: 400
                    property int mouseScrollDeltaThreshold: 120
                    property real mouseScrollFactor: 1.0
                }
                property JsonObject deadPixelWorkaround: JsonObject { // Hyprland leaves out 1 pixel on the right for interactions
                    property bool enable: false
                }
            }

            property JsonObject language: JsonObject {
                property string ui: "auto" // UI language. "auto" for system locale, or specific language code like "zh_CN", "en_US"
                property JsonObject translator: JsonObject {
                    property string engine: "auto" // Run `trans -list-engines` for available engines. auto should use google
                    property string targetLanguage: "auto" // Run `trans -list-all` for available languages
                    property string sourceLanguage: "auto"
                }
            }

            property JsonObject launcher: JsonObject {
                property bool useLegacy: false
                property string skin: "clover"
                property bool groupedSearch: true
                property list<string> pinnedApps: [ "org.kde.dolphin", "kitty", "cmake-gui"]
            }

            property JsonObject light: JsonObject {
                property JsonObject night: JsonObject {
                    property bool automatic: true
                    property string from: "19:00" // Format: "HH:mm", 24-hour time
                    property string to: "06:30"   // Format: "HH:mm", 24-hour time
                    property int colorTemperature: 5000
                }
                property JsonObject antiFlashbang: JsonObject {
                    property bool enable: false
                }
            }

            property JsonObject lock: JsonObject {
                property bool useHyprlock: false
                property bool launchOnStartup: false
                property bool showWidgets: false
                property bool showMedia: true
                property bool showToolbars: true
                property JsonObject blur: JsonObject {
                    property bool enable: true
                    property real radius: 100
                    property real extraZoom: 1.1
                    property int size: 20
                }
                property bool centerClock: true
                property bool showLockedText: true
                property JsonObject security: JsonObject {
                    property bool unlockKeyring: true
                    property bool requirePasswordToPower: false
                }
                property bool materialShapeChars: true
            }

            property JsonObject media: JsonObject {
                // Attempt to remove dupes (the aggregator playerctl one and browsers' native ones when there's plasma browser integration)
                property bool filterDuplicatePlayers: true
            }

            property JsonObject networking: JsonObject {
                property string userAgent: "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/123.0.0.0 Safari/537.36"
            }

            property JsonObject notifications: JsonObject {
                property string style: "standard"
                property int timeout: 7000
                property string position: "top_right"
            }

            property JsonObject osd: JsonObject {
                property int timeout: 1000
            }

            property JsonObject osk: JsonObject {
                property string layout: "qwerty_full"
                property bool pinnedOnStartup: false
            }

            property JsonObject overlay: JsonObject {
                property JsonObject discordVoice: JsonObject {
                    property bool joinLeaveNotices: false
                    property bool messageNotices: false
                    property bool messagePreview: false
                }
                property JsonObject perfMonitor: JsonObject {
                    // Steam got its MangoHud wiring once, on first run; after that the
                    // per-game switch in Settings decides.
                    property bool gamesAutoWired: false
                    // Pin the HUD on screen while a game is detected
                    property bool autoPin: false
                    property string style: "bars" // bars | graph | text
                    property string palette: "accent" // accent | container | mono
                    property bool fpsOnly: false
                    property string title: ""
                    property string footerText: ""
                    // Names shown instead of the detected models; empty = detected
                    property string cpuName: ""
                    property string gpuName: ""
                    // PCI slot of the monitored GPU, or "auto" (the discrete one)
                    property string gpuDevice: "auto"
                    property bool uppercase: true
                    property bool showIcons: false
                    property real scale: 1.0
                    property int width: 280
                    property real backgroundOpacity: 0.55
                    // Compositor blur behind the card (Hyprland's overlay layer)
                    property bool blur: false
                    // Corner the HUD snaps to: topLeft | topRight | bottomLeft | bottomRight | none (free)
                    property string anchor: "topLeft"
                    property int snapMargin: 16
                    property int updateInterval: 1000
                    // Seconds of frames behind the average and the 1% / 0.1% lows
                    property int statsWindow: 30
                    property int fpsTarget: 60
                    property bool colorCodeFps: true
                    property int hotTemp: 85
                    property bool showFps: true
                    property bool showFpsAverage: true
                    property bool showFpsLow1: true
                    property bool showFpsLow01: false
                    property bool showFrametime: true
                    property bool showFrametimeGraph: true
                    property bool showCpu: true
                    property bool showCpuUsage: true
                    property bool showCpuTemp: true
                    property bool showCpuClock: true
                    property bool showCpuPower: true
                    property bool showRam: true
                    property bool showSwap: false
                    property bool showGpu: true
                    property bool showGpuUsage: true
                    property bool showGpuTemp: true
                    property bool showGpuClock: true
                    property bool showGpuMemClock: false
                    property bool showGpuPower: true
                    property bool showGpuFan: false
                    property bool showVram: true
                    property bool showBattery: true
                    property bool showBatteryEnergy: true
                    property bool showBatteryPower: false
                    property bool showBatteryTime: false
                    property bool showDetails: true
                    property bool showProcess: true
                    property bool showResolution: true
                    property bool showDriver: true
                    property bool showSessionTime: true
                    property bool showClock: false
                    property bool showStutter: true
                    property bool showFpsCap: true
                    property bool showPowerProfile: true
                    property bool showGameMode: true
                    // Network: rates of the default route and a ping
                    property bool showNetwork: false
                    property bool showNetJitter: false
                    property bool showNetLoss: false
                    property bool showNetDown: true
                    property bool showNetUp: true
                    // Host to ping; empty = the default gateway (nothing leaves the LAN)
                    property string pingTarget: ""
                    // Numbers in the monospace font so they do not jitter as digits change
                    property bool monoNumbers: true
                    // Written into MangoHud.conf by "Set up MangoHud logging"
                    property int mangohudLogInterval: 100
                    property bool mangohudHideHud: true
                }

                property bool openingZoomAnimation: true
                property bool darkenScreen: true
                property real clickthroughOpacity: 0.8
                property JsonObject floatingImage: JsonObject {
                    property string imageSource: "https://media.tenor.com/H5U5bJzj3oAAAAAi/kukuru.gif"
                    property real scale: 0.5
                }
            }

            property JsonObject overview: JsonObject {
                property bool enable: true
                property string style: "default"
                property real scale: 0.18 // Relative to screen size
                property real rows: 2
                property real columns: 5
                property bool orderRightLeft: false
                property bool orderBottomUp: false
                property bool centerIcons: true
            }

            property JsonObject regionSelector: JsonObject {
                property bool showOnlyOnFocusedMonitor: false
                property bool enableOverlay: true
                property bool copyNotification: false
                property JsonObject targetRegions: JsonObject {
                    property bool windows: true
                    property bool layers: false
                    property bool content: true
                    property bool showLabel: false
                    property real opacity: 0.3
                    property real contentRegionOpacity: 0.8
                    property int selectionPadding: 5
                }
                property JsonObject rect: JsonObject {
                    property bool showAimLines: true
                }
                property JsonObject circle: JsonObject {
                    property int strokeWidth: 6
                    property int padding: 10
                }
                property JsonObject annotation: JsonObject {
                    property bool useSatty: false
                    property bool enableInlineEditor: true
                    property real fillOpacity: 0.25
                    property real highlighterOpacity: 0.4
                    property int badgeStartNumber: 1
                    property int blurStrength: 24
                }
            }

            property JsonObject resources: JsonObject {
                property int updateInterval: 3000
                property int historyLength: 60
            }

            property JsonObject tray: JsonObject {
                property bool monochromeIcons: true
                property bool showItemId: false
                property bool invertPinnedItems: true // Makes the below a whitelist for the tray and blacklist for the pinned area
                property list<var> pinnedItems: [ "Fcitx" ]
                property bool filterPassive: true
            }

            property JsonObject musicRecognition: JsonObject {
                property int timeout: 16
                property int interval: 4
            }

            property JsonObject search: JsonObject {
                property int nonAppResultDelay: 30 // This prevents lagging when typing
                property string engineBaseUrl: "https://www.google.com/search?q="
                property list<string> excludedSites: ["quora.com", "facebook.com"]
                property list<var> clipboardPins: []
                property bool clipboardPreviewPopup: false
                property bool sloppy: false // Uses levenshtein distance based scoring instead of fuzzy sort. Very weird.
                property JsonObject prefix: JsonObject {
                    property bool showDefaultActionsWithoutPrefix: true
                    property string action: "/"
                    property string app: ">"
                    property string clipboard: ";"
                    property string emojis: ":"
                    property string keybinds: "<"
                    property string symbols: "."
                    property string math: "="
                    property string shellCommand: "$"
                    property string webSearch: "?"
                }
                property JsonObject imageSearch: JsonObject {
                    property string imageSearchEngineBaseUrl: "https://lens.google.com/uploadbyurl?url="
                    property bool useCircleSelection: false
                }
                property JsonObject omni: JsonObject {
                    property bool enableFileSearch: false // Opt-in: "/" path & file search
                    property bool enableBrowserHistory: false // Opt-in: read-only browser & launcher history suggestions
                    property bool enableDirectUrl: false // Opt-in: launch typed domains/URLs directly
                    property bool enableAiShortcuts: false // Opt-in: gpt / chatgpt / claude / ai prefixes
                    property bool enableSpotify: false // Opt-in: p <song> / q <song> prefixes + queue daemon
                }
            }

            property JsonObject sidebar: JsonObject {
                property list<string> sectionOrder: ["banner", "quickToggles", "sliders", "media", "notifications", "bottom"]
                property bool banner: true
                property bool bottomGroup: true
                property bool mediaPlayer: false
                property string bannerImage: ""
                property real bannerFocusX: 0.5
                property real bannerFocusY: 0.5
                property bool keepRightSidebarLoaded: true
                property string leftLastPage: "home"
                property bool leftRememberPage: true
                property JsonObject translator: JsonObject {
                    property bool enable: false
                    property int delay: 300 // Delay before sending request. Reduces (potential) rate limits and lag.
                }
                property JsonObject football: JsonObject {
                    property bool enable: false
                    property int legs: 4
                    property list<string> markets: ["result", "goals", "corners"]
                    property bool alerts: false
                    property string alertsScope: "parlay"
                    property bool goalSound: false
                    property string goalSoundPath: ""
                    property bool cornerSound: false
                    property string cornerSoundPath: ""
                    property int soundVolume: 100
                    property bool notify: true
                }
                property JsonObject media: JsonObject {
                    property bool enable: true
                    property bool artColors: false
                    property string artShape: "Oval"
                    property bool showLyrics: true
                    property bool shapeArt: false
                    property bool blurredBackground: false
                }
                
                property JsonObject ai: JsonObject {
                    property bool textFadeIn: false
                }
                property JsonObject booru: JsonObject {
                    property bool allowNsfw: false
                    property string defaultProvider: "yandere"
                    property int limit: 20
                    property JsonObject zerochan: JsonObject {
                        property string username: "[unset]"
                    }
                }
                property JsonObject cornerOpen: JsonObject {
                    property bool enable: true
                    property bool bottom: false
                    property bool valueScroll: true
                    property bool clickless: false
                    property int cornerRegionWidth: 250
                    property int cornerRegionHeight: 5
                    property string bottomLeftAction: "sidebarLeftOpen"
                    property string bottomRightAction: "sidebarRightOpen"
                    property bool visualize: false
                    property bool clicklessCornerEnd: true
                    property int clicklessCornerVerticalOffset: 1
                }

                property JsonObject quickToggles: JsonObject {
                    property string style: "android" // Options: classic, android
                    property JsonObject android: JsonObject {
                        property int columns: 5
                        property list<var> toggles: [
                            { "size": 2, "type": "network" },
                            { "size": 2, "type": "bluetooth"  },
                            { "size": 1, "type": "idleInhibitor" },
                            { "size": 1, "type": "mic" },
                            { "size": 2, "type": "audio" },
                            { "size": 2, "type": "nightLight" }
                        ]
                    }
                }

                property JsonObject quickSliders: JsonObject {
                    property bool enable: true
                    property bool showMic: false
                    property bool showVolume: true
                    property bool showBrightness: true
                }
            }

            property JsonObject custom: JsonObject {
                property string distroIcon: "google-gemini-symbolic"
                property bool colorizeIcon: true
                property string iconColor: "onLayer0"
                property string iconsPath: ""
            }

            property JsonObject screenRecord: JsonObject {
                property string savePath: Directories.videos.replace("file://","") // strip "file://"
                property bool systemAudio: false
                property bool microphone: false
            }

            property JsonObject screenSnip: JsonObject {
                property string savePath: "" // only copy to clipboard when empty
            }

            property JsonObject sounds: JsonObject {
                property bool battery: false
                property bool pomodoro: false
                property string theme: "freedesktop"
            }

            property JsonObject time: JsonObject {
                // https://doc.qt.io/qt-6/qtime.html#toString
                property string format: "hh:mm"
                property bool showDate: true
                property string shortDateFormat: "dd/MM"
                property string dateWithYearFormat: "dd/MM/yyyy"
                property string dateFormat: "ddd, dd/MM"
                property JsonObject pomodoro: JsonObject {
                    property int breakTime: 300
                    property int cyclesBeforeLongBreak: 4
                    property int focus: 1500
                    property int longBreak: 900
                }
                property bool secondPrecision: false
            }

            property JsonObject updates: JsonObject {
                property bool enableCheck: true
                property int checkInterval: 120 // minutes
                property int adviseUpdateThreshold: 75 // packages
                property int stronglyAdviseUpdateThreshold: 200 // packages
            }
            
            property JsonObject wallpaperSelector: JsonObject {
                property bool useSystemFileDialog: false
                property bool showBlurBackground: false
                property bool showHomePath: true
                property string userPath: "" // This can be set to any path and it will show up as a quick access in the wallpaper selector"
                property string liveWallpapersPath: ""
                property bool showSearchbar: true
                property int columns: 4
                property bool closeAfterSelection: true
                property int changeInterval: 0 
                property string sortMode: "time"
                property string wallhavenApiKey: "" // fallback; keyring ("/wallhaven <key>") takes precedence
                property string wallhavenCategories: "111"
                property string wallhavenPurity: "100"
                property string wallhavenSorting: "relevance"
                property string wallhavenOrder: "desc"
                property string wallhavenRatios: ""
                property string wallhavenColors: ""
                property string wallhavenQuery: ""
                property string wallhavenTopRange: "1y"
            }

            property JsonObject windows: JsonObject {
                property bool showTitlebar: true // Client-side decoration for shell apps
                property bool centerTitle: true
            }

            property JsonObject hacks: JsonObject {
                property int arbitraryRaceConditionDelay: 20 // milliseconds
            }

            property JsonObject workSafety: JsonObject {
                property JsonObject enable: JsonObject {
                    property bool wallpaper: false
                    property bool clipboard: false
                }
                property JsonObject triggerCondition: JsonObject {
                    property list<string> networkNameKeywords: ["airport", "cafe", "college", "company", "eduroam", "free", "guest", "public", "school", "university"]
                    property list<string> fileKeywords: ["anime", "booru", "ecchi", "hentai", "yande.re", "konachan", "breast", "nipples", "pussy", "nsfw", "spoiler", "girl"]
                    property list<string> linkKeywords: ["hentai", "porn", "sukebei", "hitomi.la", "rule34", "gelbooru", "fanbox", "dlsite"]
                }
            }
        }
    }
}
