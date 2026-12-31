// Bureau de Bismo : une barre flottante, centrée, à la taille de son contenu
for (const d of desktops()) { d.wallpaperPlugin = "org.kde.image"; d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"]; d.writeConfig("Image", "file:///usr/share/wallpapers/Bismo/#day-night"); d.writeConfig("DynamicMode", 1); d.currentConfigGroup = ["General"]; d.writeConfig("alignment", 1); /* icônes à droite, l’horloge est à gauche */ const e = screenGeometry(d.screen), u = e.height / 900; if (d.screen === 0) d.addWidget("org.bismo.horloge", 96 * u, 56 * u, 860 * u, 246 * u); }
const p = new Panel; p.location = "bottom"; p.height = 76; p.floating = true; p.alignment = "center"; p.lengthMode = "fit"; p.hiding = "none";
p.addWidget("org.bismo.menu");
p.addWidget("org.bismo.separateur");
const t = p.addWidget("org.bismo.taches"); t.currentConfigGroup = ["General"];
t.writeConfig("launchers", ["applications:org.kde.dolphin.desktop","applications:explore.desktop","applications:org.kde.elisa.desktop","applications:org.kde.gwenview.desktop","applications:org.kde.konsole.desktop","applications:org.kde.discover.desktop","applications:systemsettings.desktop"]); t.writeConfig("iconSpacing", 0);
p.addWidget("org.bismo.separateur");
p.addWidget("org.bismo.capsule");
const z = p.addWidget("org.bismo.etat"); // la musique est déjà dans la capsule
z.currentConfigGroup = ["General"]; z.writeConfig("hiddenItems", ["org.kde.plasma.mediacontroller", "org.kde.plasma.brightness", "org.kde.plasma.clipboard", "org.kde.plasma.networkmanagement", "org.kde.plasma.volume", "org.kde.plasma.battery", "org.kde.plasma.bluetooth"]);
p.addWidget("org.bismo.controle");
p.addWidget("org.bismo.heure");
