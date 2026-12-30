pragma ComponentBehavior: Bound
import qs
import qs.services
import qs.modules.common
import qs.modules.common.functions
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

Scope {
    id: root

    required property Component lockSurface
    property bool startupInitialized: false
    property alias context: lockContext
    property Component sessionLockSurface: WlSessionLockSurface {
        id: sessionLockSurface
        color: "transparent"
        Loader {
            active: GlobalStates.screenLocked
            anchors.fill: parent
            opacity: active ? 1 : 0
            Behavior on opacity {
                animation: Appearance.animation.elementMoveFast.colorAnimation.createObject(this)
            }
            sourceComponent: root.lockSurface
        }
    }

    Process {
        id: unlockKeyringProc
        onExited: (exitCode, exitStatus) => {
            KeyringStorage.fetchKeyringData();
        }
    }
    function unlockKeyring() {
        unlockKeyringProc.exec({
            environment: ({
                "UNLOCK_PASSWORD": lockContext.currentText
            }),
            command: ["bash", "-c", Quickshell.shellPath("scripts/keyring/unlock.sh")]
        })
    }

    // This stores all the information shared between the lock surfaces on each screen.
    // https://github.com/quickshell-mirror/quickshell-examples/tree/master/lockscreen
    LockContext {
        id: lockContext

        Connections {
            target: GlobalStates
            function onScreenLockedChanged() {
                if (GlobalStates.screenLocked) {
                    lockContext.reset();
                    lockContext.tryFingerUnlock();
                }
            }
        }

        onUnlocked: (targetAction) => {
            // Perform the target action if it's not just unlocking
            if (targetAction == LockContext.ActionEnum.Poweroff) {
                Session.poweroff();
                return;
            } else if (targetAction == LockContext.ActionEnum.Reboot) {
                Session.reboot();
                return;
            }

            // Unlock the keyring if configured to do so
            if (Config.options.lock.security.unlockKeyring && !lockContext.remoteUnlockInProgress && !lockContext.phoneBiometricInProgress)
                root.unlockKeyring();

            // Unlock the screen before exiting, or the compositor will display a
            // fallback lock you can't interact with.
            GlobalStates.screenLocked = false;

            // Reset
            lockContext.reset();

            // Post-unlock actions
            if (lockContext.alsoInhibitIdle) {
                lockContext.alsoInhibitIdle = false;
                Idle.toggleInhibit(true);
            }
        }
    }

    WlSessionLock {
        id: lock
        locked: GlobalStates.screenLocked
        surface: root.sessionLockSurface
        onSecureChanged: {
            if (lock.secure) {
                GlobalStates.activeLockContext = lockContext;
                GlobalStates.startupLockPending = false;
            } else if (GlobalStates.activeLockContext === lockContext) {
                GlobalStates.activeLockContext = null;
            }
        }
    }

    Timer {
        id: hyprlockCooldown
        interval: 1500
    }

    function lock() {
        if (Config.options.lock.useHyprlock) {
            if (hyprlockCooldown.running) return;
            // A leftover Hyprlock process can outlive its lock surface.
            // The compositor arbiters ownership of the session lock.
            Quickshell.execDetached(["hyprlock"]);
            hyprlockCooldown.start();
            return;
        }
        GlobalStates.screenLocked = true;
    }

    Connections {
        target: GlobalStates
        function onPhoneLockRequested() {
            console.info("[LockScreen] Lock requested by ii tools");
            GlobalStates.screenLocked = true;
        }
    }

    IpcHandler {
        target: "lock"

        function activate(): void {
            root.lock();
        }
        function focus(): void {
            lockContext.shouldReFocus();
        }
    }

    CompositorGlobalShortcut {
        name: "lock"
        description: "Locks the screen"

        onPressed: {
            root.lock()
        }
    }

    CompositorGlobalShortcut {
        name: "lockFocus"
        description: "Re-focuses the lock screen. This is because Hyprland after waking up for whatever reason"
            + "decides to keyboard-unfocus the lock screen"

        onPressed: {
            lockContext.shouldReFocus();
        }
    }

    function initIfReady() {
        if (root.startupInitialized || !Config.ready || !Persistent.ready) return;
        root.startupInitialized = true;
        if (Config.options.lock.launchOnStartup && Persistent.isNewHyprlandInstance) {
            root.lock();
        } else {
            KeyringStorage.fetchKeyringData();
            GlobalStates.startupLockPending = false;
        }
    }
    // The config and state can both be ready before this panel connects to them.
    Component.onCompleted: Qt.callLater(root.initIfReady)
    Connections {
        target: Config
        function onReadyChanged() {
            Qt.callLater(root.initIfReady);
        }
    }
    Connections {
        target: Persistent
        function onReadyChanged() {
            Qt.callLater(root.initIfReady);
        }
    }
}
