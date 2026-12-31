// SPDX-License-Identifier: GPL-2.0-or-later
// D'après les effets « scale » et « squash » de KWin (Vlad Zahorodnii). Ouvrir, fermer, réduire, rouvrir.
// Une fenêtre naît d'un cristal à sept couches et y retourne (voir shaders/cristal.frag).
"use strict";

const ECARTEES = ["ksmserver ksmserver", "ksmserver-logout-greeter ksmserver-logout-greeter", "ksplashqml ksplashqml"];
const OUVRIR = 440, FERMER = 260, REDUIRE = 440, ROUVRIR = 480;
const cristal = effect.addFragmentShader(Effect.MapTexture, "cristal.frag"); // 0 si la carte graphique n'en veut pas

// la part « cristal » du mouvement ; 1 = cristal entier, 0 = fenêtre normale
function enCristal(w) { return cristal && w.normalWindow && !w.dialog && !w.modal; } // les boîtes de dialogue restent discrètes
function couches(w, de, a, courbe, duree) {
    if (!enCristal(w)) return [];
    const g = w.geometry, e = w.expandedGeometry || g;
    effect.setUniform(cristal, "marges", [g.x - e.x, g.y - e.y, e.x + e.width - g.x - g.width, e.y + e.height - g.y - g.height]);
    return [{ type: Effect.ShaderUniform, fragmentShader: cristal, uniform: "ferme", from: de, to: a, curve: courbe, duration: duree }];
}

function vraieFenetre(w) {
    if (w.windowClass === "plasmashell plasmashell" || w.windowClass === "plasmashell org.kde.plasmashell") return w.hasDecoration; // ses menus ont leur propre effet
    if (ECARTEES.includes(w.windowClass) || w.lockScreen || w.outline || w.popupWindow || !w.managed) return false;
    return w.hasDecoration || w.normalWindow || w.dialog;
}
function finir(w, ...noms) {
    for (const n of noms) if (w[n]) { cancel(w[n]); delete w[n]; }
}
// où va la fenêtre : son icône dans la barre, sinon le bas de l'écran
function icone(w) {
    const i = w.iconGeometry, g = w.geometry;
    if (i.width > 0 && i.height > 0) return i;
    const e = effects.virtualScreenGeometry;
    return { x: g.x + g.width / 2 - 24, y: e.y + e.height - 60, width: 48, height: 48 };
}
function trajet(w) {
    const g = w.geometry, i = icone(w);
    return {
        grand: { value1: g.width, value2: g.height },
        petit: { value1: i.width, value2: i.height },
        la: { value1: i.x - g.x - (g.width - i.width) / 2, value2: i.y - g.y - (g.height - i.height) / 2 },
        ici: { value1: 0, value2: 0 },
    };
}

function ouverte(w) {
    if (effects.hasActiveFullScreenEffect || !vraieFenetre(w) || !w.visible || effect.isGrabbed(w, Effect.WindowAddedGrabRole)) return;
    w.bismoOuvre = animate({
        window: w, duration: animationTime(OUVRIR),
        animations: [
            ...couches(w, 1, 0, QEasingCurve.InOutCubic, animationTime(OUVRIR)),
            { type: Effect.Scale, from: enCristal(w) ? 0.42 : 0.88, to: 1, curve: QEasingCurve.OutBack },
            { type: Effect.Opacity, from: 0, to: 1, curve: QEasingCurve.OutCubic, duration: animationTime(OUVRIR * 0.25) },
        ],
    });
}
function fermee(w) {
    if (effects.hasActiveFullScreenEffect || !vraieFenetre(w) || !w.visible || w.skipsCloseAnimation || effect.isGrabbed(w, Effect.WindowClosedGrabRole)) return;
    finir(w, "bismoOuvre", "bismoReduit", "bismoRouvre");
    w.bismoFerme = animate({
        window: w, duration: animationTime(FERMER), curve: QEasingCurve.InCubic,
        animations: [
            ...couches(w, 0, 1, QEasingCurve.OutCubic, animationTime(FERMER)),
            { type: Effect.Scale, from: 1, to: enCristal(w) ? 0.3 : 0.9 },
            { type: Effect.Opacity, from: 1, to: 0, curve: QEasingCurve.InExpo },
        ],
    });
}
function reduite(w) {
    if (effects.hasActiveFullScreenEffect) return;
    if (w.bismoRouvre && redirect(w.bismoRouvre, Effect.Backward)) return; // on a changé d'avis en route
    finir(w, "bismoOuvre", "bismoRouvre", "bismoReduit");
    const t = trajet(w), d = animationTime(REDUIRE);
    w.bismoReduit = animate({
        window: w, duration: d, keepAlive: false,
        animations: [ // elle se referme en cristal, rétrécit, puis tombe dans son icône
            ...couches(w, 0, 1, QEasingCurve.OutCubic, d),
            { type: Effect.Size, from: t.grand, to: t.petit, curve: QEasingCurve.InOutCubic },
            { type: Effect.Translation, from: t.ici, to: t.la, curve: QEasingCurve.InCubic },
            { type: Effect.Opacity, from: 1, to: 0, curve: QEasingCurve.InExpo },
        ],
    });
}
function rouverte(w) {
    if (effects.hasActiveFullScreenEffect) return;
    if (w.bismoReduit && redirect(w.bismoReduit, Effect.Backward)) return;
    finir(w, "bismoReduit", "bismoRouvre");
    const t = trajet(w), d = animationTime(ROUVRIR);
    w.bismoRouvre = animate({
        window: w, duration: d, keepAlive: false,
        animations: [
            ...couches(w, 1, 0, QEasingCurve.InOutCubic, d),
            { type: Effect.Size, from: t.petit, to: t.grand, curve: QEasingCurve.OutQuart },
            { type: Effect.Translation, from: t.la, to: t.ici, curve: QEasingCurve.OutQuint },
            { type: Effect.Opacity, from: 0, to: 1, curve: QEasingCurve.OutCubic, duration: d * 0.25 },
        ],
    });
}
function suivre(w) {
    w.minimizedChanged.connect(() => (w.minimized ? reduite(w) : rouverte(w)));
}
effects.windowAdded.connect((w) => { suivre(w); ouverte(w); });
effects.windowClosed.connect(fermee);
effects.windowDataChanged.connect((w, role) => { // un autre effet prend la fenêtre en main
    if (role === Effect.WindowAddedGrabRole && effect.isGrabbed(w, role)) finir(w, "bismoOuvre");
    if (role === Effect.WindowClosedGrabRole && effect.isGrabbed(w, role)) finir(w, "bismoFerme");
});
for (const w of effects.stackingOrder) suivre(w);
