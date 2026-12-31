// SPDX-License-Identifier: GPL-2.0-or-later
// D'après l'effet « fadingpopups » de KWin (Vlad Zahorodnii). Menus, listes et bulles : ils grandissent un peu en apparaissant.
"use strict";

const ECARTEES = ["ksmserver ksmserver", "ksmserver-logout-greeter ksmserver-logout-greeter", "kscreenlocker_greet kscreenlocker_greet", "ksplashqml ksplashqml"];

function bulle(w) {
    if (ECARTEES.includes(w.windowClass) || w.lockScreen) return false;
    if (w.popupWindow || w.outline) return true;
    if (!w.managed) return !w.utility;
    return w.splash || w.toolbar || w.onScreenDisplay || w.appletPopup;
}
effects.windowAdded.connect((w) => {
    if (effects.hasActiveFullScreenEffect || !bulle(w) || !w.visible || !effect.grab(w, Effect.WindowAddedGrabRole)) return;
    const a = [{ type: Effect.Opacity, from: 0, to: 1, curve: QEasingCurve.OutCubic }];
    if (!w.tooltip && !w.outline) {
        a.push({ type: Effect.Scale, from: 0.94, to: 1, curve: QEasingCurve.OutBack });
        a.push({ type: Effect.Translation, from: { value1: 0, value2: w.appletPopup || w.onScreenDisplay ? 18 : -8 }, to: { value1: 0, value2: 0 }, curve: QEasingCurve.OutCubic });
    }
    w.bismoEntre = animate({ window: w, duration: animationTime(w.appletPopup ? 240 : 170), animations: a });
});
effects.windowClosed.connect((w) => {
    if (effects.hasActiveFullScreenEffect || !bulle(w) || !w.visible || w.skipsCloseAnimation || !effect.grab(w, Effect.WindowClosedGrabRole)) return;
    const a = [{ type: Effect.Opacity, from: 1, to: 0 }];
    if (w.appletPopup || w.onScreenDisplay) a.push({ type: Effect.Translation, from: { value1: 0, value2: 0 }, to: { value1: 0, value2: 12 } });
    w.bismoSort = animate({ window: w, duration: animationTime(130), curve: QEasingCurve.InCubic, animations: a });
});
effects.windowDataChanged.connect((w, role) => {
    if (role === Effect.WindowAddedGrabRole && w.bismoEntre && effect.isGrabbed(w, role)) { cancel(w.bismoEntre); delete w.bismoEntre; }
    if (role === Effect.WindowClosedGrabRole && w.bismoSort && effect.isGrabbed(w, role)) { cancel(w.bismoSort); delete w.bismoSort; }
});
