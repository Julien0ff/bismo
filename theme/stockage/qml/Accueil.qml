import QtQuick
import QtQuick.Window
import QtQuick.Controls.Basic as C
import "../accueil"

// « Stockage » : ce qui prend de la place, ce qu'on peut enlever, et une vérification des fichiers.
// La fenêtre propose, la personne décide : rien n'est coché ni enlevé d'avance.
Window {
    id: ui
    width: 920; height: 700; minimumWidth: 760; minimumHeight: 560; visible: true
    title: t("titre"); color: nuit ? "#231f38" : "#ffffff"

    // ---- ce que les pièces de l'accueil attendent
    readonly property real u: .75
    readonly property string police: "Bismo Sans"
    readonly property bool animations: true
    property bool clavier: false
    readonly property bool nuit: Application.styleHints.colorScheme === Qt.Dark
    readonly property color encre: nuit ? "#f3f1fb" : "#17161f"
    readonly property color gris: nuit ? "#c3bedb" : "#5d5a70"
    readonly property color accent: nuit ? "#7b55f5" : "#5b32dd"
    readonly property color creux: nuit ? "#322d4c" : "#f3f2f9"

    readonly property bool fr: !Qt.locale().name.startsWith("en")
    readonly property var textes: ({
        titre: ["Stockage", "Storage"], libres: ["%1 libres", "%1 free"], sur: ["sur %1", "of %1"],
        images: ["Images", "Pictures"], videos: ["Vidéos", "Videos"], musique: ["Musique", "Music"], documents: ["Documents", "Documents"], bureau: ["Bureau", "Desktop"], telechargements: ["Téléchargements", "Downloads"], apps: ["Apps ajoutées", "Added apps"], corbeille: ["Corbeille", "Trash"], reste: ["Bismo et le reste", "Bismo and the rest"],
        place: ["Faire de la place", "Free up space"], cherche: ["Je regarde tes dossiers…", "Looking through your folders…"], propre: ["Rien à ranger, tout est propre.", "Nothing to tidy, all clean."],
        corbeilleP: ["Ce que tu as déjà supprimé", "What you already deleted"], vider: ["Vider", "Empty"], viderT: ["Vider la corbeille ?", "Empty the trash?"], viderP: ["Ce qu’elle contient sera perdu pour de bon.", "What’s inside will be gone for good."],
        cache: ["Fichiers temporaires", "Temporary files"], cacheP: ["Les apps les refont toutes seules si besoin", "Apps make them again if they need to"],
        vieux: ["Vieux téléchargements", "Old downloads"], vieuxP: ["Là depuis plus de deux mois", "There for over two months"], doubles: ["Fichiers en double", "Duplicate files"], doublesP: ["Exactement les mêmes. Une copie reste toujours.", "Exactly the same. One copy always stays."],
        gros: ["Gros fichiers", "Large files"], grosP: ["Plus de 500 Mo chacun", "Over 500 MB each"], inutiles: ["Apps qui ne servent plus", "Apps you no longer use"], inutilesP: ["Pas ouvertes depuis trois mois", "Not opened in three months"], toutes: ["Apps ajoutées", "Added apps"], toutesP: ["Celles que tu as installées depuis la boutique", "The ones you installed from the store"],
        voir: ["Voir", "View"], retour: ["Retour", "Back"], jeter: ["Mettre à la corbeille", "Move to trash"], tous: ["Tout cocher", "Select all"], aucun: ["Tout décocher", "Clear"], copie: ["L’autre copie : %1", "Other copy: %1"],
        retirer: ["Désinstaller", "Uninstall"], retirerT: ["Désinstaller %1 ?", "Uninstall %1?"], retirerP: ["Tes fichiers restent. Tu pourras la reprendre dans la boutique.", "Your files stay. You can get it again from the store."], attends: ["Un instant…", "One moment…"],
        vu: ["Ouverte pour la dernière fois le %1", "Last opened on %1"], jamais: ["Jamais ouverte", "Never opened"], annuler: ["Annuler", "Cancel"],
        fait: ["%1 de moins. Vide la corbeille pour récupérer la place.", "%1 less. Empty the trash to get the space back."], faitCache: ["%1 de plus.", "%1 more free."], faitVide: ["La corbeille est vide.", "The trash is empty."], garde: ["J’ai laissé %1 fichier(s), modifié(s) entre-temps.", "I left %1 file(s), changed in the meantime."], rateApp: ["Je n’ai pas pu la désinstaller.", "I couldn’t uninstall it."], rateVide: ["Je n’ai pas pu vider la corbeille.", "I couldn’t empty the trash."],
        virus: ["Vérifier tes fichiers", "Check your files"], virusP: ["Cherche les virus connus, surtout ceux de Windows, utile avant de prêter une clé. Il vérifie quand tu le demandes, il ne surveille pas en continu.", "Looks for known viruses, mostly Windows ones, handy before lending a USB stick. It checks when you ask, it doesn’t watch all the time."],
        sans: ["L’outil de vérification n’est pas installé sur ce PC.", "The checking tool isn’t installed on this PC."], prendre: ["Télécharger la liste", "Download the list"], prendreP: ["Il me faut d’abord la liste des virus connus : environ 110 Mo.", "First I need the list of known viruses: about 110 MB."], prend: ["Je télécharge la liste des virus connus…", "Downloading the list of known viruses…"], rateBase: ["Je n’ai pas pu la télécharger. Vérifie ta connexion, puis réessaie.", "I couldn’t download it. Check your connection, then try again."],
        liste: ["Liste du %1", "List from %1"], maj: ["Mettre à jour la liste", "Update the list"], analyserT: ["Mes téléchargements", "My downloads"], analyse: ["%1 fichiers vérifiés sur %2", "%1 of %2 files checked"], prepare: ["Je me prépare, ça peut prendre une minute…", "Getting ready, this can take a minute…"], arreter: ["Arrêter", "Stop"],
        sain: ["Aucun virus connu dans ces %1 fichiers.", "No known virus in these %1 files."], sainVide: ["Ce dossier est vide.", "This folder is empty."], nonvus: ["%1 fichier(s) non vérifié(s) : trop gros ou illisibles.", "%1 file(s) not checked: too large or unreadable."], trouve: ["%1 fichier(s) suspect(s)", "%1 suspicious file(s)"], trouveP: ["N’ouvre rien de tout ça. Une fausse alerte reste possible.", "Don’t open any of this. A false alarm is possible."], isoler: ["Mettre à la corbeille", "Move to trash"], isole: ["C’est dans la corbeille. Vide-la pour t’en débarrasser.", "It’s in the trash. Empty it to get rid of it."], sansApps: ["Aucune pour l’instant.", "None for now."], memoire: ["Il manque de la mémoire pour vérifier. Ferme quelques apps, puis réessaie.", "There isn’t enough free memory to check. Close a few apps, then try again."], rateScan: ["La vérification n’a pas pu aller au bout.", "The check couldn’t finish."] })
    function t(k, x, y) { return (textes[k] || ["", ""])[fr ? 0 : 1].replace("%1", x ?? "").replace("%2", y ?? "").replace(/\(s\)/g, x > 1 ? "s" : "") }
    function poids(o) { const n = fr ? ["o", "Ko", "Mo", "Go", "To"] : ["B", "KB", "MB", "GB", "TB"]; let i = 0; while (o >= 1000 && i < 4) { o /= 1000; i++ } return Number(o).toLocaleString(Qt.locale(), "f", i > 2 && o < 100 ? 1 : 0) + "\u00a0" + n[i] }
    function jour(s) { return new Date(s * 1000).toLocaleDateString(Qt.locale(), fr ? "d MMMM yyyy" : "MMMM d, yyyy") }
    readonly property var traits: ({ corbeille: "M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13M10 11v5M14 11v5", cache: "M12 3v4M12 17v4M3 12h4M17 12h4M6 6l2.500 2.500M15.500 15.500L18 18M18 6l-2.500 2.500M8.500 15.500L6 18".replace(/500/g, "5"), vieux: "M12 4v11M7 10l5 5l5-5M5 20h14", doubles: "M9 9h11v11H9zM15 9V4H4v11h5", gros: "M6 3h8l5 5v13H6zM14 3v5h5", apps: "M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 17h6", virus: "M12 3l8 3v6c0 5-4 8-8 9c-4-1-8-4-8-9V6zM8.500 12l2.500 2.500l4.500-4.500".replace(/500/g, "5"), retour: "M14 6l-6 6l6 6", coche: "M5 12.5l4.500 4.500L19 7.500".replace(/500/g, "5") })

    // ---- l'état
    property var disque: null
    property var parts: ({})
    property var donnees: ({ corbeille: 0, cache: 0, vieux: [], gros: [], doubles: [], apps: [] })
    property bool pret: false
    property var av: null
    property string page: ""       // "", ou la liste ouverte
    property var coches: ({})
    property string mot: ""
    property var question: null    // { titre, texte, oui, faire }
    property string occupe: ""     // l'app qu'on désinstalle
    property string verif: ""      // "", base, analyse
    property var avance: null
    property var resultat: null
    property string motVirus: ""
    property real pris: 0
    readonly property var couleurs: ({ images: "#fb5a9f", videos: "#9a6bff", musique: "#ffb13f", documents: "#3a96fa", bureau: "#7fd0ff", telechargements: "#2fcfa5", apps: "#e8734a", corbeille: "#8f97b5", reste: nuit ? "#6c6690" : "#c5c2d6" })
    readonly property var segments: {
        if (!disque) return []
        const r = ["images", "videos", "musique", "documents", "bureau", "telechargements", "apps", "corbeille"].map(n => ({ n: n, v: parts[n] || 0 }))
        r.push({ n: "reste", v: Math.max(0, disque.total - disque.libre - r.reduce((a, x) => a + x.v, 0)) })
        return r.filter(x => x.v > disque.total / 2000)
    }
    readonly property var inutiles: donnees.apps.filter(a => a.inutile)
    readonly property var liste: page === "apps" ? donnees.apps : page ? donnees[page] : []
    readonly property var choisis: liste.filter(x => coches[x.chemin])
    function somme(l) { return l.reduce((a, x) => a + x.taille, 0) }
    function lire() { pret = false; moteur.lancer("etat", ["bismo-stockage", "etat"]) }
    function ouvrir(p) { coches = ({}); mot = ""; page = p }
    function cocher(f) { const c = Object.assign({}, coches); if (c[f]) delete c[f]; else c[f] = true; coches = c }
    function demander(titre, texte, oui, faire) { question = { titre: titre, texte: texte, oui: oui, faire: faire } }
    function analyser(ou) { resultat = null; motVirus = ""; avance = null; verif = "analyse"; moteur.lancer("virus", ["bismo-stockage", "analyser", ou]) }
    function prendre() { resultat = null; motVirus = ""; verif = "base"; pris = 0; moteur.lancer("virus", ["bismo-stockage", "base"]) }
    Component.onCompleted: lire()
    onClosing: if (verif === "analyse") moteur.lancer("arreter", ["bismo-stockage", "arreter"])
    Connections {
        target: moteur
        function onLigne(nom, texte) {
            let j; try { j = JSON.parse(texte) } catch (x) { return }
            if (j.disque) ui.disque = j.disque
            if (j.parts) ui.parts = j.parts
            if (nom === "etat") { const d = Object.assign({}, ui.donnees); let n = false; for (const k in d) if (j[k] !== undefined) { d[k] = j[k]; n = true } if (n) ui.donnees = d }
            if (j.antivirus) ui.av = j.antivirus
            if (j.pret) ui.pret = true
            if (j.jetes) { ui.mot = (j.jetes.faits ? ui.t("fait", ui.poids(j.jetes.octets)) : "") + (j.jetes.refuses.length ? " " + ui.t("garde", j.jetes.refuses.length) : ""); ui.coches = ({}); ui.lire() }
            if (j.libere !== undefined) { ui.mot = ui.t("faitCache", ui.poids(j.libere)); ui.lire() }
            if (j.videe !== undefined) { ui.mot = ui.t(j.videe ? "faitVide" : "rateVide"); ui.lire() }
            if (j.retiree !== undefined) { ui.mot = j.retiree ? "" : ui.t("rateApp"); ui.occupe = ""; ui.lire() }
            if (j.base === false) ui.motVirus = ui.t("rateBase")
            if (j.pris !== undefined) ui.pris = j.pris
            if (j.memoire === false) ui.motVirus = ui.t("memoire")
            if (j.analyse) ui.avance = j.analyse
            if (j.resultat) ui.resultat = j.resultat
            if (j.isoles !== undefined) { ui.resultat = null; ui.motVirus = j.refuses.length ? ui.t("garde", j.refuses.length) : ui.t("isole"); ui.lire() }
        }
        function onFini(nom, code) {
            if (nom === "virus") { if (code !== 0 && ui.verif === "analyse") ui.motVirus = ui.t("rateScan"); ui.verif = ""; ui.avance = null }
            else if (nom === "retirer") ui.occupe = ""
            else if (nom === "etat") ui.pret = true
        }
    }

    component Titre: Text { color: ui.encre; font { family: ui.police; pixelSize: 21; weight: Font.Bold } Accessible.role: Accessible.Heading; Accessible.name: text }
    component Petite: Text { color: ui.gris; wrapMode: Text.WordWrap; textFormat: Text.PlainText; font { family: ui.police; pixelSize: 15 } Accessible.role: Accessible.StaticText; Accessible.name: text }
    component Barre: C.ScrollBar { policy: size < 1 ? C.ScrollBar.AlwaysOn : C.ScrollBar.AlwaysOff; contentItem: Rectangle { implicitWidth: 6; radius: 3; color: Qt.alpha(ui.encre, .3) } }

    // ---- la page d'accueil
    Flickable {
        id: accueil
        visible: !ui.page; enabled: visible && !ui.question
        anchors.fill: parent; contentHeight: col.height + 56; boundsBehavior: Flickable.StopAtBounds
        C.ScrollBar.vertical: Barre {}
        Column {
            id: col
            x: 40; y: 14; width: parent.width - 80
            Row {
                spacing: 10
                Text { id: gros; text: ui.disque ? ui.t("libres", ui.poids(ui.disque.libre)) : " "; color: ui.encre; font { family: ui.police; pixelSize: 38; weight: Font.Bold } }
                Text { anchors.baseline: gros.baseline; text: ui.disque ? ui.t("sur", ui.poids(ui.disque.total)) : ""; color: ui.gris; font { family: ui.police; pixelSize: 18 } }
            }
            Item { width: 1; height: 14 }
            Rectangle {
                width: parent.width; height: 26; radius: 13; color: ui.creux
                Row {
                    id: jauge
                    x: 4; y: 4; spacing: 3
                    Repeater {
                        model: ui.segments
                        Rectangle { required property var modelData; height: 18; radius: 6; color: ui.couleurs[modelData.n]; width: Math.max(8, (col.width - 8 - 3 * ui.segments.length) * modelData.v / ui.disque.total) }
                    }
                }
            }
            Item { width: 1; height: 12 }
            Flow {
                width: parent.width; spacing: 18
                Repeater {
                    model: ui.segments
                    Row { required property var modelData; spacing: 7
                        Rectangle { width: 11; height: 11; radius: 4; color: ui.couleurs[modelData.n]; anchors.verticalCenter: parent.verticalCenter }
                        Text { text: ui.t(modelData.n) + "  " + ui.poids(modelData.v); color: ui.gris; font { family: ui.police; pixelSize: 14 } } }
                }
            }
            Item { width: 1; height: 28 }
            Titre { text: ui.t("place") }
            Item { width: 1; height: 8 }
            Petite { visible: ui.mot !== ""; width: parent.width; text: ui.mot; color: ui.encre; bottomPadding: 8 }
            Ligne { visible: ui.donnees.corbeille > 0; trait: ui.traits.corbeille; teinte: "#c5cadd"; nom: ui.t("corbeille"); detail: ui.t("corbeilleP"); poids: ui.poids(ui.donnees.corbeille); bouton: ui.t("vider")
                onClic: ui.demander(ui.t("viderT"), ui.t("viderP"), ui.t("vider"), () => moteur.lancer("corbeille", ["bismo-stockage", "corbeille"])) }
            Ligne { visible: ui.donnees.cache > 50e6; trait: ui.traits.cache; teinte: "#ffcf7a"; nom: ui.t("cache"); detail: ui.t("cacheP"); poids: ui.poids(ui.donnees.cache); bouton: ui.t("vider"); onClic: moteur.lancer("cache", ["bismo-stockage", "cache"]) }
            Ligne { visible: ui.donnees.vieux.length > 0; trait: ui.traits.vieux; teinte: "#7fe6c8"; nom: ui.t("vieux"); detail: ui.t("vieuxP"); poids: ui.poids(ui.somme(ui.donnees.vieux)); bouton: ui.t("voir"); onClic: ui.ouvrir("vieux") }
            Ligne { visible: ui.donnees.doubles.length > 0; trait: ui.traits.doubles; teinte: "#ff9ccb"; nom: ui.t("doubles"); detail: ui.t("doublesP"); poids: ui.poids(ui.somme(ui.donnees.doubles)); bouton: ui.t("voir"); onClic: ui.ouvrir("doubles") }
            Ligne { visible: ui.donnees.gros.length > 0; trait: ui.traits.gros; teinte: "#8fc9ff"; nom: ui.t("gros"); detail: ui.t("grosP"); poids: ui.poids(ui.somme(ui.donnees.gros)); bouton: ui.t("voir"); onClic: ui.ouvrir("gros") }
            Ligne { visible: ui.donnees.apps.length > 0; trait: ui.traits.apps; teinte: "#c9abff"; nom: ui.t(ui.inutiles.length ? "inutiles" : "toutes"); detail: ui.t(ui.inutiles.length ? "inutilesP" : "toutesP"); poids: ui.poids(ui.somme(ui.inutiles.length ? ui.inutiles : ui.donnees.apps)); bouton: ui.t("voir"); onClic: ui.ouvrir("apps") }
            Petite { visible: !ui.pret; text: ui.t("cherche"); topPadding: 8 }
            Petite { visible: ui.pret && !ui.mot && !ui.donnees.corbeille && ui.donnees.cache <= 50e6 && !ui.donnees.vieux.length && !ui.donnees.doubles.length && !ui.donnees.gros.length && !ui.donnees.apps.length; text: ui.t("propre"); topPadding: 8 }

            Item { width: 1; height: 28 }
            Titre { text: ui.t("virus") }
            Item { width: 1; height: 6 }
            Petite { width: parent.width; text: ui.t("virusP") }
            Item { width: 1; height: 12 }
            Rectangle {
                width: parent.width; height: boite.height + 36; radius: 22; color: ui.resultat && ui.resultat.trouves.length ? (ui.nuit ? "#4a2338" : "#ffe9ef") : ui.creux
                Column {
                    id: boite
                    x: 20; y: 18; width: parent.width - 40; spacing: 12
                    Petite { visible: !!ui.av && !ui.av.la; text: ui.t("sans"); color: ui.encre }
                    Petite { visible: !!ui.av && ui.av.la && !ui.av.date && !ui.verif; width: parent.width; text: ui.t("prendreP"); color: ui.encre }
                    Petite { visible: ui.motVirus !== ""; width: parent.width; text: ui.motVirus; color: ui.encre }
                    Petite { visible: ui.verif === "base"; text: ui.t("prend") + (ui.pris > 1e6 ? "  " + ui.poids(ui.pris) : ""); color: ui.encre }
                    Column {
                        visible: ui.verif === "analyse"; width: parent.width; spacing: 10
                        Petite { text: ui.avance && ui.avance.vus ? ui.t("analyse", ui.avance.vus, ui.avance.total) : ui.t("prepare"); color: ui.encre }
                        Rectangle { width: parent.width; height: 8; radius: 4; color: Qt.alpha(ui.encre, .12)
                            Rectangle { height: 8; radius: 4; color: ui.accent; width: ui.avance && ui.avance.total ? parent.width * Math.min(1, ui.avance.vus / ui.avance.total) : 0; Behavior on width { NumberAnimation { duration: 200 } } } }
                    }
                    Column {
                        visible: !!ui.resultat; width: parent.width; spacing: 6
                        Text { width: parent.width; wrapMode: Text.WordWrap; color: ui.encre; font { family: ui.police; pixelSize: 18; weight: Font.Bold }
                            text: !ui.resultat ? "" : ui.resultat.trouves.length ? ui.t("trouve", ui.resultat.trouves.length) : !ui.resultat.bon ? ui.t("rateScan") : ui.resultat.vus ? ui.t("sain", ui.resultat.vus - ui.resultat.rates - ui.resultat.gros) : ui.t("sainVide") }
                        Petite { visible: !!ui.resultat && ui.resultat.trouves.length > 0; width: parent.width; text: ui.t("trouveP"); color: ui.encre }
                        Repeater { model: ui.resultat ? ui.resultat.trouves.slice(0, 20) : []; Petite { required property var modelData; width: boite.width; wrapMode: Text.WrapAnywhere; text: "• " + modelData.nom + " (" + modelData.virus + ")"; color: ui.encre } }
                        Petite { visible: !!ui.resultat && ui.resultat.gros + ui.resultat.rates > 0; width: parent.width; text: ui.resultat ? ui.t("nonvus", ui.resultat.gros + ui.resultat.rates) : "" }
                    }
                    Flow {
                        visible: !!ui.av && ui.av.la; width: parent.width; spacing: 10
                        Petit { visible: !!ui.resultat && ui.resultat.trouves.length > 0; plein: true; texte: ui.t("isoler"); onClic: moteur.lancer("isoler", ["bismo-stockage", "isoler"]) }
                        Petit { visible: !!ui.av && !ui.av.date && !ui.verif; plein: true; texte: ui.t("prendre"); onClic: ui.prendre() }
                        Petit { visible: !!ui.av && ui.av.date > 0 && !ui.verif && ui.av.telechargements !== ""; plein: !(ui.resultat && ui.resultat.trouves.length); texte: ui.t("analyserT"); onClic: ui.analyser(ui.av.telechargements) }
                        Repeater { model: ui.av && ui.av.date > 0 && !ui.verif ? ui.av.cles : []; Petit { required property var modelData; texte: modelData.nom; onClic: ui.analyser(modelData.chemin) } }
                        Petit { visible: !!ui.av && ui.av.date > 0 && !ui.verif; texte: ui.t("maj"); aide: ui.av ? ui.t("liste", ui.jour(ui.av.date)) : ""; onClic: ui.prendre() }
                        Petit { visible: ui.verif === "analyse"; texte: ui.t("arreter"); onClic: moteur.lancer("arreter", ["bismo-stockage", "arreter"]) }
                    }
                    Petite { visible: !!ui.av && ui.av.la && ui.av.date > 0 && !ui.verif; text: ui.av ? ui.t("liste", ui.jour(ui.av.date)) : ""; font.pixelSize: 13 }
                }
            }
        }
    }

    // ---- une liste à trier
    Item {
        visible: !!ui.page; enabled: visible && !ui.question
        anchors.fill: parent
        Row {
            id: haut
            x: 28; y: 8; height: 52; spacing: 10
            Rectangle {
                width: 44; height: 44; radius: 22; anchors.verticalCenter: parent.verticalCenter; color: sr.containsMouse ? ui.creux : "transparent"
                activeFocusOnTab: true; Accessible.role: Accessible.Button; Accessible.name: ui.t("retour"); Accessible.onPressAction: ui.ouvrir(""); Keys.onReturnPressed: ui.ouvrir(""); Keys.onSpacePressed: ui.ouvrir("")
                Trait { anchors.centerIn: parent; d: ui.traits.retour; epais: 2.4 } MouseArea { id: sr; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ui.ouvrir("") } Halo {}
            }
            Titre { anchors.verticalCenter: parent.verticalCenter; text: ui.page === "apps" ? ui.t("toutes") : ui.t(ui.page || "gros") }
        }
        Petite { id: sous; x: 82; anchors { top: haut.bottom; topMargin: -4 } width: parent.width - 132; text: ui.mot || (ui.page === "apps" && !ui.liste.length ? ui.t("sansApps") : "") || ui.t((ui.page === "apps" ? "toutes" : ui.page || "gros") + "P") }
        ListView {
            id: vue
            anchors { top: sous.bottom; topMargin: 14; left: parent.left; leftMargin: 40; right: parent.right; rightMargin: 40; bottom: bas.top }
            clip: true; model: ui.liste; spacing: 6; boundsBehavior: Flickable.StopAtBounds
            C.ScrollBar.vertical: Barre {}
            delegate: Rectangle {
                id: f
                required property var modelData
                readonly property bool app: ui.page === "apps"
                readonly property bool coche: !app && !!ui.coches[modelData.chemin]
                width: vue.width - 12; height: 66; radius: 18; color: coche ? Qt.alpha(ui.accent, ui.nuit ? .35 : .13) : sf.containsMouse && !app ? Qt.darker(ui.creux, 1.04) : ui.creux
                activeFocusOnTab: !app; Accessible.role: app ? Accessible.ListItem : Accessible.CheckBox; Accessible.name: modelData.nom + ", " + ui.poids(modelData.taille); Accessible.checked: coche
                Accessible.onPressAction: if (!app) ui.cocher(modelData.chemin)
                Keys.onSpacePressed: if (!app) ui.cocher(modelData.chemin)
                MouseArea { id: sf; anchors.fill: parent; enabled: !f.app; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ui.cocher(f.modelData.chemin) }
                Rectangle { id: cc; visible: !f.app; x: 18; anchors.verticalCenter: parent.verticalCenter; width: 24; height: 24; radius: 8; color: f.coche ? ui.accent : "transparent"; border { width: f.coche ? 0 : 2; color: ui.gris } Trait { visible: f.coche; anchors.centerIn: parent; width: 18; height: 18; d: ui.traits.coche; couleur: "#fff"; epais: 3 } }
                Column {
                    anchors { left: parent.left; leftMargin: f.app ? 20 : 58; right: tf.left; rightMargin: 14; verticalCenter: parent.verticalCenter } spacing: 1
                    Text { width: parent.width; elide: Text.ElideMiddle; text: f.modelData.nom; textFormat: Text.PlainText; color: ui.encre; font { family: ui.police; pixelSize: 16; weight: Font.DemiBold } }
                    Text { width: parent.width; elide: Text.ElideMiddle; textFormat: Text.PlainText; color: ui.gris; font { family: ui.police; pixelSize: 13 }
                        text: f.app ? (f.modelData.vu ? ui.t("vu", ui.jour(f.modelData.vu)) : ui.t("jamais")) : f.modelData.garde ? ui.t("copie", f.modelData.garde.replace(/^\/home\/[^/]+\//, "")) : f.modelData.chemin.replace(/^\/home\/[^/]+\//, "") }
                }
                Text { id: tf; anchors { right: f.app ? bd.left : parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter } text: ui.poids(f.modelData.taille); color: ui.encre; font { family: ui.police; pixelSize: 15; weight: Font.Bold } }
                Petit { id: bd; visible: f.app; enabled: !ui.occupe; anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter } texte: ui.occupe === f.modelData.id ? ui.t("attends") : ui.t("retirer"); aide: f.modelData.nom
                    onClic: ui.demander(ui.t("retirerT", f.modelData.nom), ui.t("retirerP"), ui.t("retirer"), () => { ui.occupe = f.modelData.id; moteur.lancer("retirer", ["bismo-stockage", "retirer", f.modelData.id, f.modelData.ou]) }) }
                Halo {}
            }
        }
        Item {
            id: bas
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: ui.page === "apps" ? 20 : 78
            Row {
                visible: ui.page !== "apps"; anchors { right: parent.right; rightMargin: 40; verticalCenter: parent.verticalCenter } spacing: 10
                Petit { visible: ui.liste.length > 0; texte: ui.choisis.length ? ui.t("aucun") : ui.t("tous"); onClic: { const c = {}; if (!ui.choisis.length) ui.liste.forEach(x => c[x.chemin] = true); ui.coches = c } }
                Petit { visible: ui.choisis.length > 0; plein: true; texte: ui.t("jeter") + "  ·  " + ui.poids(ui.somme(ui.choisis)); onClic: moteur.lancer("jeter", ["bismo-stockage", "jeter"], JSON.stringify(ui.choisis)) }
            }
        }
        Shortcut { sequence: "Escape"; enabled: !!ui.page && !ui.question; onActivated: ui.ouvrir("") }
    }

    // ---- ce qui ne se rattrape pas se confirme
    Rectangle {
        anchors.fill: parent; visible: !!ui.question; color: ui.nuit ? "#b3120f22" : "#8017161f"
        MouseArea { anchors.fill: parent; hoverEnabled: true; onClicked: ui.question = null }
        Rectangle {
            anchors.centerIn: parent; width: 440; height: cq.height + 52; radius: 28; color: ui.color
            MouseArea { anchors.fill: parent }
            Column {
                id: cq
                x: 28; y: 26; width: parent.width - 56; spacing: 10
                Titre { width: parent.width; wrapMode: Text.WordWrap; text: ui.question ? ui.question.titre : "" }
                Petite { width: parent.width; text: ui.question ? ui.question.texte : "" }
                Item { width: 1; height: 6 }
                Row { anchors.right: parent.right; spacing: 10
                    Petit { texte: ui.t("annuler"); onClic: ui.question = null }
                    Petit { plein: true; texte: ui.question ? ui.question.oui : ""; onClic: { const f = ui.question.faire; ui.question = null; f() } } }
            }
        }
        Shortcut { sequence: "Escape"; enabled: !!ui.question; onActivated: ui.question = null }
    }
}
