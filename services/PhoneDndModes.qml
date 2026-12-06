pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.services

Singleton {
    id: root

    readonly property var modes: [
        {id: "sleep", name: Translation.tr("Sleep"), icon: "bedtime"},
        {id: "work", name: Translation.tr("Work"), icon: "work"},
        {id: "focus", name: Translation.tr("Focus"), icon: "center_focus_strong"},
        {id: "gaming", name: Translation.tr("Gaming"), icon: "sports_esports"},
        {id: "theater", name: Translation.tr("Theater"), icon: "theaters"},
        {id: "presentation", name: Translation.tr("Presentation"), icon: "co_present"},
        {id: "relax", name: Translation.tr("Relax"), icon: "spa"},
        {id: "study", name: Translation.tr("Study"), icon: "menu_book"}
    ]
    property string activeModeId: ""
    property bool previousSilent: false

    function modeById(id) {
        return root.modes.find(mode => mode.id === id);
    }

    function activate(id): bool {
        if (!root.modeById(id)) return false;
        if (!root.activeModeId) root.previousSilent = Notifications.silent;
        root.activeModeId = id;
        Notifications.silent = true;
        return true;
    }

    function deactivate(): bool {
        if (!root.activeModeId) return false;
        root.activeModeId = "";
        Notifications.silent = root.previousSilent;
        return true;
    }

    function toggle(id): void {
        if (root.activeModeId === id) root.deactivate();
        else root.activate(id);
    }
}
