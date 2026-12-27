pragma Singleton

import Quickshell
import Quickshell.Services.Notifications
import QtQuick
import QtQml

// Notifications. Only one shell can receive them at a time, so this stays out of
// the way until it's told to take over: set `notifications` in Theme.qml, or run
// with UNFOLD_NOTIFY=1. If another shell has them, it waits for that one to quit.
Singleton {
    id: root

    readonly property bool on: Theme.notifications
    property bool quiet: false

    readonly property var list: [...(server.object?.trackedNotifications.values ?? [])].reverse()

    // When each one arrived, by id
    property var times: ({})
    readonly property date now: clock.date

    signal arrived(notice: var)

    function age(notice: var): string {
        const then = times[notice?.id];
        const minutes = then ? Math.floor((now - then) / 60000) : 0;
        return minutes < 1 ? "now" : minutes < 60 ? `${minutes}m` : minutes < 1440 ? `${Math.floor(minutes / 60)}h` : `${Math.floor(minutes / 1440)}d`;
    }

    // Some apps send HTML whether you ask for it or not
    function plain(text: string): string {
        return text.replace(/<br\s*\/?>/gi, " ").replace(/<[^>]*>/g, "").replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, "\"").replace(/&#39;|&apos;/g, "'").replace(/&amp;/g, "&").replace(/\s+/g, " ").trim();
    }

    // How long it stays out, in ms. Urgent ones wait for you.
    function stay(notice: var): int {
        if (notice.urgency === NotificationUrgency.Critical)
            return 0;
        const asked = notice.expireTimeout;
        const ms = asked > 100 ? asked : asked * 1000;
        return ms > 0 ? Math.max(3000, Math.min(15000, ms)) : 5000;
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    PersistentProperties {
        id: kept
        reloadableId: "unfold-notices"
        property alias quiet: root.quiet
    }

    Instantiator {
        id: server
        active: root.on

        delegate: NotificationServer {
            keepOnReload: true
            actionsSupported: true
            persistenceSupported: true

            onNotification: notice => {
                notice.tracked = true;
                const times = Object.assign({}, root.times);
                times[notice.id] = new Date();
                root.times = times;
                if (!notice.lastGeneration && (!root.quiet || notice.urgency === NotificationUrgency.Critical))
                    root.arrived(notice);
            }
        }
    }
}
