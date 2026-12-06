import QtQuick
import Quickshell
import qs.modules.common
import qs.modules.ii.cheatsheet
import qs.modules.ii.cheatsheet.typing
import qs.services

ShellRoot {
    id: root
    property bool failed: false
    function check(condition, message) {
        if (!condition) { failed = true; console.error("FAIL: " + message); }
    }
    function find(item, predicate) {
        if (predicate(item)) return item;
        for (const child of item.children ?? []) {
            const result = find(child, predicate);
            if (result) return result;
        }
        return null;
    }
    Cheatsheet { id: sheet }
    TypingTestEngine { id: sample; mode: "words"; wordLimit: 2; languagePack: ({words: ["one", "two"]}) }
    Timer {
        interval: 1200; running: true
        onTriggered: {
            sample.reset(true);
            const text = sample.targetText;
            for (let i = 1; i <= text.length; i++) sample.updateInput(text.slice(0, i));
            root.check(sample.isFinished && sample.accuracy === 100, "typing completes with correct accuracy");
            root.check(sample.resultPayload().inputText === undefined, "results do not save typed text");
            const path = Quickshell.env("CHEATSHEET_CHECK_IMAGE");
            if (path) sheet.window.contentItem.children[0].grabToImage(result => result.saveToFile(path + ".keys.png"));
        }
    }
    Timer {
        interval: 500; running: true
        onTriggered: { sheet.opened = true; sheet.window.currentTab = 0; }
    }
    Timer {
        interval: 1600; running: true
        onTriggered: {
            root.check(sheet.window !== null && sheet.window.visible, "cheatsheet opens");
            root.check(root.find(sheet.window.contentItem, i => i.sections !== undefined)?.sections.length > 0, "current shell keybinds load");
            root.check(root.find(sheet.window.contentItem, i => i.text === "Elements") === null, "Elements is absent");
            sheet.window.currentTab = 1;
        }
    }
    Timer {
        interval: 2500; running: true
        onTriggered: {
            const surface = root.find(sheet.window.contentItem, i => typeof i.focusInput === "function" && typeof i.setMode === "function");
            root.check(surface !== null, "typing surface loads");
            if (surface) {
                surface.focusInput();
                surface.setMode("words");
                surface.setWords(10);
                surface.showPage("settings");
                root.check(surface.page === "settings" && surface.handleEscape() && surface.page === "test", "settings and Escape work");
                surface.showPage("history"); surface.showPage("stats"); surface.showPage("test");
            }
            root.check(TypingLanguages.currentPack?.words.length > 0, "bundled language loads offline");
            const path = Quickshell.env("CHEATSHEET_CHECK_IMAGE");
            if (path) sheet.window.contentItem.children[0].grabToImage(result => result.saveToFile(path));
        }
    }
    Timer {
        interval: 3100; running: true
        onTriggered: {
            root.check(sheet.window !== null, "cheatsheet stays open while typing");
            if (!sheet.window) return;
            const viewport = root.find(sheet.window.contentItem, i => i.engine !== undefined && i.targetWords !== undefined);
            const input = root.find(sheet.window.contentItem, i => i.objectName === "typingInput");
            root.check(input !== null && input.activeFocus, "typing input receives keyboard focus");
            if (input && viewport) {
                input.text = viewport.engine.targetText.slice(0, 1);
                input.textEdited();
                viewport.engine.startedAt -= 2000;
                input.text = viewport.engine.targetText;
                input.textEdited();
                root.check(viewport.engine.isFinished, "committed TextInput text finishes the word test");
                root.check(TypingHistory.results.length > 0, "finished test records score history");
            }
        }
    }
    Timer {
        interval: 3600; running: true
        onTriggered: {
            sheet.opened = false;
            if (!root.failed) console.log("CHEATSHEET CHECK PASSED");
            Qt.quit();
        }
    }
}
