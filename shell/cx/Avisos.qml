pragma Singleton

// Notificações: o que chega fica guardado para a central (Super+N); o canto (Cantos.qml) mostra as
// novas. Com "não perturbe", não aparecem no canto, mas continuam na central.
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.cx

Singleton {
    id: root

    readonly property var todas: servidor.trackedNotifications.values
    // Ids que já saíram do canto (continuam na central).
    property var ocultas: ({})
    readonly property var noCanto: todas.filter(n => !ocultas[n.id]).slice(-4)

    function ocultar(n) {
        ocultas = Object.assign({}, ocultas, { [n.id]: true });
    }

    function abrir(n) {
        const padrao = n.actions.find(a => a.identifier === "default");
        if (padrao)
            padrao.invoke();
        else
            n.dismiss();
    }

    function limpar() {
        todas.slice().forEach(n => n.dismiss());
    }

    NotificationServer {
        id: servidor

        keepOnReload: false
        bodySupported: true
        imageSupported: true
        actionsSupported: true
        onNotification: aviso => {
            aviso.tracked = true;
            if (Preferencias.naoPerturbe)
                root.ocultar(aviso);
            // A central guarda as últimas 50, para não crescer sem fim.
            if (servidor.trackedNotifications.values.length > 50)
                servidor.trackedNotifications.values[0].dismiss();
        }
    }
}
