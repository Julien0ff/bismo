.pragma library
// Les traits du panneau, sur une grille de 24
var wifi = "M3.5 9.5a12.5 12.5 0 0 1 17 0M6.7 13a8 8 0 0 1 10.6 0M9.7 16.3a3.6 3.6 0 0 1 4.6 0M12 19.5h.01", moyen = "M6.7 13a8 8 0 0 1 10.6 0M9.7 16.3a3.6 3.6 0 0 1 4.6 0M12 19.5h.01", faible = "M9.7 16.3a3.6 3.6 0 0 1 4.6 0M12 19.5h.01",
    coupe = "M3.5 9.5a12.5 12.5 0 0 1 17 0M6.7 13a8 8 0 0 1 10.6 0M12 19.5h.01M4 4l16 16", cable = "M8 4v5M16 4v5M6 9h12v3a6 6 0 0 1-12 0zM12 18v3",
    blue = "M7 8l10 8-5 4.5v-17L17 8 7 16", son = "M4 10v4h3.5l4.5 4V6L7.5 10zM15.5 9.5a4 4 0 0 1 0 5M18 7a8 8 0 0 1 0 10", muet = "M4 10v4h3.5l4.5 4V6L7.5 10zM16 9.5l5 5M21 9.5l-5 5",
    soleil = "M12 8a4 4 0 1 0 0 8a4 4 0 0 0 0-8M12 2.5V4M12 20v1.5M2.5 12H4M20 12h1.5M5.3 5.3l1 1M17.7 17.7l1 1M5.3 18.7l1-1M17.7 6.3l1-1", lune = "M19.5 14.5A8 8 0 0 1 9.5 4.5a8 8 0 1 0 10 10z",
    cloche = "M6 16.5V11a6 6 0 0 1 12 0v5.5l1.5 1.5h-15zM10 20.5h4", calme = "M6 16.5V11a6 6 0 0 1 12 0v5.5l1.5 1.5h-15zM10 20.5h4M4 4l16 16", droite = "M9.5 6l6 6-6 6", gauche = "M14.5 6l-6 6 6 6",
    cadenas = "M8 11V8.5a4 4 0 0 1 8 0V11M7 11h10a1.5 1.5 0 0 1 1.5 1.5v5A1.5 1.5 0 0 1 17 19H7a1.5 1.5 0 0 1-1.5-1.5v-5A1.5 1.5 0 0 1 7 11z", ok = "M5 12.5l4.5 4.5L19 7.5", reglages = "M4 7h9M17 7h3M15 5v4M4 17h3M11 17h9M9 15v4",
    casque = "M5 15v-3a7 7 0 0 1 14 0v3M5 14h2.5v5H6a1 1 0 0 1-1-1zM19 14h-2.5v5H18a1 1 0 0 0 1-1z", tele = "M4 5.5h16v10.5H4zM8.5 20h7", micro = "M12 4a2.5 2.5 0 0 0-2.5 2.5V11a2.5 2.5 0 0 0 5 0V6.5A2.5 2.5 0 0 0 12 4zM6.5 11a5.5 5.5 0 0 0 11 0M12 16.5V20", microCoupe = "M12 4a2.5 2.5 0 0 0-2.5 2.5V11a2.5 2.5 0 0 0 5 0V6.5A2.5 2.5 0 0 0 12 4zM6.5 11a5.5 5.5 0 0 0 11 0M12 16.5V20M4 4l16 16",
    cadre = "M5.5 7.5h11a2.5 2.5 0 0 1 2.5 2.5v4a2.5 2.5 0 0 1-2.5 2.5h-11A2.5 2.5 0 0 1 3 14v-4a2.5 2.5 0 0 1 2.5-2.5zM21.5 11v2", eclair = "M13 3L6 13.5h5.5L11 21l7-10.5h-5.5z", feuille = "M5 19c0-9 5-14 14-14c0 9-4 14-11 13M5 19c2-4 5-7 9-9", fusee = "M13 3L6 13.5h5.5L11 21l7-10.5h-5.5z", equilibre = "M4 14a8 8 0 0 1 16 0M12 14l3.5-4M4 18h16";
function batterie(p) { var n = p > 70 ? 3 : p > 40 ? 2 : p > 12 ? 1 : 0, d = cadre; for (var i = 0; i < n; i++) d += "M" + (6.5 + i * 3) + " 11v2"; return d }
function force(s) { return s > 60 ? wifi : s > 30 ? moyen : faible }
function sortie(nom, forme) { var t = (nom + " " + forme).toLowerCase(); return /casque|head|écouteur|earbud|buds|airpod/.test(t) ? casque : /hdmi|displayport|télé|tv/.test(t) ? tele : son }
