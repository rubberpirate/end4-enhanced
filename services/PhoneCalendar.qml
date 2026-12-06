pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.modules.common

Singleton {
    id: root

    property var phoneFeed: null
    property bool phoneLive: false
    readonly property date rangeStart: new Date(new Date().getFullYear(), new Date().getMonth(), 1)
    readonly property date rangeEnd: new Date(rangeStart.getFullYear(), rangeStart.getMonth() + 3, 0)
    readonly property var phoneCalendars: {
        const options = Config.options.iiTools.calendar;
        return (root.phoneFeed?.calendars ?? []).map(calendar => {
            const phoneId = String(calendar.id ?? "");
            return {
                phoneId,
                displayName: String(calendar.name ?? phoneId),
                account: String(calendar.account ?? ""),
                provider: String(calendar.provider ?? ""),
                readOnly: calendar.readOnly === true,
                shown: options.shown.includes(phoneId) || !options.hidden.includes(phoneId) && calendar.visible !== false
            };
        });
    }
    readonly property var phoneEvents: root.phoneFeed?.events ?? []

    function setPhoneFeed(feed, live): void {
        root.phoneFeed = feed;
        root.phoneLive = live;
    }

    function setPhoneCalendarShown(id, shown): void {
        const options = Config.options.iiTools.calendar;
        options.shown = options.shown.filter(value => value !== id).concat(shown ? [id] : []);
        options.hidden = options.hidden.filter(value => value !== id).concat(shown ? [] : [id]);
    }
}
