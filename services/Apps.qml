pragma Singleton

import QtQuick
import Quickshell

// Aplicaciones instaladas: buscar y abrir.
Singleton {
    // Primero las que empiezan por el texto, luego las que tienen una palabra que
    // empieza así y al final las que solo lo contienen.
    function search(text) {
        const query = text.trim().toLowerCase();
        const rank = app => {
            const name = app.name.toLowerCase();
            return name.startsWith(query) ? 0 : name.includes(" " + query) ? 1 : 2;
        };
        return DesktopEntries.applications.values
            .filter(app => app.name.toLowerCase().includes(query))
            .sort((a, b) => rank(a) - rank(b) || a.name.localeCompare(b.name));
    }

    function launch(app) {
        if (app.runInTerminal)
            Quickshell.execDetached(["kitty", ...app.command]);
        else
            app.execute();
    }
}
