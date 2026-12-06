import qs
import qs.modules.common
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam

Scope {
    id: root

    enum ActionEnum { Unlock, Poweroff, Reboot }

    signal shouldReFocus()
    signal unlocked(targetAction: var)
    signal failed()

    // These properties are in the context and not individual lock surfaces
    // so all surfaces can share the same state.
    property string currentText: ""
    property bool unlockInProgress: false
    property bool showFailure: false
    property bool fingerprintsConfigured: false
    property var targetAction: LockContext.ActionEnum.Unlock
    property bool alsoInhibitIdle: false
    property string remotePassword: ""
    readonly property bool remoteUnlockInProgress: remotePassword.length > 0
    property bool phoneBiometricInProgress: false

    function resetTargetAction() {
        root.targetAction = LockContext.ActionEnum.Unlock;
    }

    function clearText() {
        root.currentText = "";
    }

    function resetClearTimer() {
        passwordClearTimer.restart();
    }

    function reset() {
        root.resetTargetAction();
        root.clearText();
        root.unlockInProgress = false;
        stopFingerPam();
    }

    Timer {
        id: passwordClearTimer
        interval: 10000
        onTriggered: {
            root.reset();
        }
    }

    onCurrentTextChanged: {
        if (currentText.length > 0) {
            showFailure = false;
            GlobalStates.screenUnlockFailed = false;
        }
        GlobalStates.screenLockContainsCharacters = currentText.length > 0;
        passwordClearTimer.restart();
    }

    function tryUnlock(alsoInhibitIdle = false) {
        if (root.remoteUnlockInProgress) return;
        root.alsoInhibitIdle = alsoInhibitIdle;
        root.unlockInProgress = true;

        stopFingerPam();

        pam.start();
    }

    function tryRemoteUnlock(password): void {
        if (root.unlockInProgress || pam.active || remotePam.active) {
            GlobalStates.remoteUnlockFinished(false, "busy");
            return;
        }
        stopFingerPam();
        passwordClearTimer.stop();
        root.remotePassword = password;
        root.unlockInProgress = true;
        if (remotePam.start() === false && root.remoteUnlockInProgress)
            root.completeRemoteUnlock(false, "unavailable");
    }

    function tryRemoteBiometricUnlock(): string {
        if (GlobalStates.activeLockContext !== root || !GlobalStates.screenLocked)
            return "unavailable";
        if (root.unlockInProgress || pam.active || remotePam.active)
            return "busy";
        stopFingerPam();
        root.alsoInhibitIdle = false;
        root.phoneBiometricInProgress = true;
        root.unlocked(LockContext.ActionEnum.Unlock);
        root.phoneBiometricInProgress = false;
        return "";
    }

    function completeRemoteUnlock(ok, code): void {
        if (!root.remoteUnlockInProgress) return;
        if (ok && GlobalStates.activeLockContext === root && GlobalStates.screenLocked) {
            root.alsoInhibitIdle = false;
            root.unlocked(LockContext.ActionEnum.Unlock);
        } else {
            if (ok) code = "unavailable";
            ok = false;
        }
        root.remotePassword = "";
        root.unlockInProgress = false;
        GlobalStates.remoteUnlockFinished(ok, code);
        if (!ok && GlobalStates.screenLocked) root.tryFingerUnlock();
    }

    function cancelRemoteUnlock(): void {
        if (!root.remoteUnlockInProgress) return;
        root.remotePassword = "";
        root.unlockInProgress = false;
        if (remotePam.active) remotePam.abort();
        if (GlobalStates.screenLocked) root.tryFingerUnlock();
    }

    PamContext {
        id: remotePam
        onPamMessage: {
            if (!responseRequired) return;
            if (responseVisible) {
                root.cancelRemoteUnlock();
                GlobalStates.remoteUnlockFinished(false, "unavailable");
            } else {
                respond(root.remotePassword);
            }
        }
        onError: root.completeRemoteUnlock(false, "unavailable")
        onCompleted: result => root.completeRemoteUnlock(result === PamResult.Success, result === PamResult.Success ? "" : "wrong_password")
    }

    function tryFingerUnlock() {
        if (root.fingerprintsConfigured) {
            fingerPam.start();
        }
    }

    function stopFingerPam() {
        if (fingerPam.active) {
            fingerPam.abort();
        }
    }

    Process {
        id: fingerprintCheckProc
        running: true
        command: ["bash", "-c", "fprintd-list $(whoami)"]
        stdout: StdioCollector {
            id: fingerprintOutputCollector
            onStreamFinished: {
                root.fingerprintsConfigured = fingerprintOutputCollector.text.includes("Fingerprints for user");
                root.tryFingerUnlock();
            }
        }
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                // console.warn("[LockContext] fprintd-list command exited with error:", exitCode, exitStatus);
                root.fingerprintsConfigured = false;
            }
        }
    }
    
    PamContext {
        id: pam

        // pam_unix will ask for a response for the password prompt
        onPamMessage: {
            if (this.responseRequired) {
                this.respond(root.currentText);
            }
        }

        // pam_unix won't send any important messages so all we need is the completion status.
        onCompleted: result => {
            if (result == PamResult.Success) {
                root.unlocked(root.targetAction);
            } else {
                root.clearText();
                root.unlockInProgress = false;
                GlobalStates.screenUnlockFailed = true;
                root.showFailure = true;

                root.tryFingerUnlock();
            }
        }
    }

    PamContext {
        id: fingerPam

        configDirectory: "pam"
        config: "fprintd.conf"

        onCompleted: result => {
            if (result == PamResult.Success) {
                root.unlocked(root.targetAction);
                stopFingerPam();
            } else if (result == PamResult.Error) { // if timeout or etc..
                tryFingerUnlock()
            }
        }
    }
}
