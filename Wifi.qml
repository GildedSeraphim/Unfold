pragma Singleton

import Quickshell
import Quickshell.Networking
import QtQuick

Singleton {
    id: root

    readonly property bool wifiOn: Networking.wifiEnabled
    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var connected: (wifi?.networks.values ?? []).find(n => n.connected) ?? null

    // Yours first, then strongest. Strength is rounded, so rows don't keep swapping.
    readonly property var networks: [...(wifi?.networks.values ?? [])].filter(n => n.name).sort((a, b) => {
        return b.connected - a.connected || b.known - a.known || bars(b) - bars(a) || a.name.localeCompare(b.name);
    })

    function bars(network: var): int {
        return Math.max(1, Math.min(4, Math.ceil((network?.signalStrength ?? 0) * 4)));
    }

    function open(network: var): bool {
        return network.security === WifiSecurityType.Open || network.security === WifiSecurityType.Owe;
    }

    function takesPassword(network: var): bool {
        return [WifiSecurityType.Sae, WifiSecurityType.Wpa2Psk, WifiSecurityType.WpaPsk].includes(network.security);
    }

    function toggle(): void {
        Networking.wifiEnabled = !Networking.wifiEnabled;
    }
}
