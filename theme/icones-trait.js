// Icônes au trait de Bismo : barres latérales, barres d'outils, catégories des Réglages. Grille de 24, trait rond de 2, couleur du texte.
const c=(x,y,r)=>`M${x} ${y-r}a${r} ${r} 0 1 0 0 ${2*r}a${r} ${r} 0 1 0 0 ${-2*r}`;
const r=(x,y,w,h,k)=>`M${x+k} ${y}h${w-2*k}a${k} ${k} 0 0 1 ${k} ${k}v${h-2*k}a${k} ${k} 0 0 1 ${-k} ${k}h${2*k-w}a${k} ${k} 0 0 1 ${-k} ${-k}v${2*k-h}a${k} ${k} 0 0 1 ${k} ${-k}z`;
const pt=(...l)=>l.map(([x,y])=>`M${x} ${y}h.01`).join('');
const roue=(()=>{let d='';const n=8,f=v=>v.toFixed(2);for(let i=0;i<n;i++)for(const [q,R] of [[-.3,6.3],[-.17,8.6],[.17,8.6],[.3,6.3]]){const a=(i+q)*2*Math.PI/n;d+=(d?'L':'M')+f(12+R*Math.sin(a))+' '+f(12-R*Math.cos(a))}return d+'z'})();
const T={
arbre:'M6 4v11.500a2.500 2.500 0 0 0 2.500 2.500H11M6 8.500h5'+r(13,5.5,7,5.500,1.8)+r(13,15,7,5.500,1.8),
maison:'M4 11.200l8-6.700l8 6.700M6.200 9.800V17.500a2.500 2.500 0 0 0 2.500 2.500h6.600a2.500 2.500 0 0 0 2.500-2.500V9.800M12 20v-4.500',
ecran:r(3.5,4.5,17,12,2.5)+'M12 16.500v3.500M8.500 20h7',
dossier:'M4 7.500A2.500 2.500 0 0 1 6.500 5h2.600a2 2 0 0 1 1.500.7l1.600 1.800h5.300A2.500 2.500 0 0 1 20 10v6.500a2.500 2.500 0 0 1-2.500 2.500h-11A2.500 2.500 0 0 1 4 16.500z',
doc:'M7.500 3.500H14L18.500 8v10a2.500 2.500 0 0 1-2.500 2.500H7.500A2.500 2.500 0 0 1 5 18V6a2.500 2.500 0 0 1 2.500-2.500zM9 12.500h6M9 16h4',
image:r(4,4.5,16,15,2.5)+'M4.500 16.500l4.500-4.500l7 7M13.500 16l2.500-2.500l3.500 3.500',
descendre:'M12 4v11M7.500 11l4.500 4.500l4.500-4.500M5 20h14',
musique:c(6.8,17.2,2.7)+c(16.6,15.2,2.7)+'M9.500 17V6.500L19.300 4.500V15',
video:r(3.5,6.5,12,11,2.5)+'M15.500 11.300l5-2.800v7l-5-2.800',
corbeille:'M5 7h14M10 7V4.500h4V7M7 7l.9 11a2.200 2.200 0 0 0 2.200 2h3.800a2.200 2.200 0 0 0 2.200-2L17 7',
horloge:c(12,12,8.5)+'M12 7.500V12.500l3 1.500',
globe:c(12,12,8.5)+'M3.500 12h17M12 3.500c4.700 4.700 4.700 12.300 0 17c-4.700-4.700-4.700-12.300 0-17',
disque:'M4 14.500L6.400 7a2.500 2.500 0 0 1 2.400-1.800h6.400A2.500 2.500 0 0 1 17.600 7L20 14.500'+r(4,13,16,6.5,2.5)+pt([16.3,16.2]),
cle:'M9 3.500h6v5H9zM7.500 8.500h9V18a2.500 2.500 0 0 1-2.500 2.500h-4A2.500 2.500 0 0 1 7.500 18z',
telephone:r(6.5,3,11,18,2.5)+'M11 18h2',
palette:'M12 3.500a8.500 8.500 0 1 0 0 17c1.500 0 2.100-1.100 1.700-2.400c-.5-1.500.4-2.600 1.900-2.600h1.900c1.800 0 3-1.200 3-3c0-5-3.800-9-8.500-9'+pt([8,11.5],[11,7.700],[15.500,8.700]),
goutte:'M12 3.500c3.500 4 6 7 6 10.300a6 6 0 0 1-12 0C6 10.500 8.500 7.500 12 3.500z',
lettres:'M3.500 18L8 6l4.500 12M5.200 14h5.600M20.300 11.500V18'+c(17.4,14.8,2.9),
formes:'M12 3.800l3.700 6.200H8.300z'+r(4,13.5,6.5,6.5,1.8)+c(16.8,16.8,3.300),
grille:r(4,4,6.5,6.5,2)+r(13.5,4,6.5,6.5,2)+r(4,13.5,6.5,6.5,2)+r(13.5,13.5,6.5,6.5,2),
liste:'M9 6.500h11M9 12h11M9 17.500h11'+pt([4.5,6.5],[4.5,12],[4.5,17.5]),
etoile:'M12 4l2.450 5.050l5.550.75l-4.050 3.850l1 5.500L12 16.500l-4.950 2.650l1-5.500L4 9.800l5.550-.75z',
bouclier:'M12 3.500l7 2.500v5.500c0 4.500-3 7.500-7 9c-4-1.500-7-4.500-7-9V6zM9 12l2.200 2.200l3.900-4',
souris:r(7,3.5,10,17,5)+'M12 7.500v3',
pave:r(4,5,16,14,2.5)+'M4 14.500h16M12 14.500V19',
tactile:r(4,5,16,14,2.5)+c(12,12,2.700),
clavier:r(3,6.5,18,11,2.5)+pt([7,10.5],[10.3,10.5],[13.7,10.5],[17,10.5])+'M8.500 14h7',
lecture:c(12,12,8.5)+'M10.300 8.800l4.900 3.200l-4.900 3.200z',
prise:'M9 3.500v4M15 3.500v4M6.500 7.500h11V11a5.500 5.500 0 0 1-11 0zM12 16.500v4',
wifi:'M3.500 10a12.500 12.500 0 0 1 17 0M7 13.700a7.500 7.500 0 0 1 10 0'+pt([12,17.7]),
personne:c(12,8,3.8)+'M4.800 20c.8-3.900 3.600-6 7.200-6s6.400 2.100 7.200 6',
gens:c(9,8.5,3.4)+'M3 19.500c.6-3.500 3-5.300 6-5.300s5.400 1.800 6 5.300M15.500 5.300a3.400 3.400 0 0 1 0 6.400M17.300 14.600c2 .8 3.300 2.500 3.700 4.900',
drapeau:'M6 20.500V4.500M6 5.200c4-2 7.500 2 12 0v8.500c-4.500 2-8-2-12 0',
curseurs:'M4 7.500h8.500M17.500 7.500H20M4 16.500h2.500M11.500 16.500H20'+c(15,7.5,2.500)+c(9,16.5,2.500),
roue:roue+c(12,12,2.600),
loupe:'M10.500 4a6.500 6.500 0 1 0 0 13a6.500 6.500 0 0 0 0-13M15.500 15.500l4.500 4.500',
sortie:'M10 4.500H7A2.500 2.500 0 0 0 4.500 7v10A2.500 2.500 0 0 0 7 19.500h3M9.500 12H20M16 8l4 4l-4 4',
fenetres:r(3.5,8.5,13,11,2.5)+'M8 5h10a2.500 2.500 0 0 1 2.500 2.500V15',
fenetre:r(4,4.5,16,15,2.5)+'M4 9.500h16',
cloche:'M6.500 16.500V11a5.500 5.500 0 0 1 11 0v5.500l1.500 1.500H5zM10.500 21h3',
son:'M4.500 10v4h3l4.500 3.500v-11L7.500 10zM15.500 9.500a4 4 0 0 1 0 5M18 7a7.500 7.500 0 0 1 0 10',
eclair:'M13.500 3.500l-7.500 10h5l-.8 7l7.800-10.500h-5.300z',
bond:'M3.500 19c2-13 6-13 7.500 0c1-6.500 3.500-6.500 4.500 0'+c(17.8,7.2,2.700),
baguette:'M4.500 19.500l9.500-9.500M16 3.500v4.500M13.700 5.700h4.600M19 11.500v3.500M17.200 13.200h3.600M8.500 5v2.500M7.200 6.200h2.600',
pointeur:'M5.500 4.500l13.500 5.800l-5.700 2.200l-2.200 5.700z',
couches:r(4,4,16,16,4.5)+r(9.5,9.5,7,7,2.200),
bascule:r(3.5,7,17,10,5)+c(15.5,12,1.900),
touche:r(4,4,16,16,4)+'M9 13.500l3-3.500l3 3.500',
manette:'M8 7.500h8a5 5 0 0 1 4.900 4l.6 3.700a2.400 2.400 0 0 1-4.300 1.800L15.500 15h-7l-1.700 2a2.400 2.400 0 0 1-4.300-1.800l.6-3.700A5 5 0 0 1 8 7.500zM8.700 9.900v2.800M7.300 11.300h2.800'+pt([15.7,11.3]),
crayon:'M4.500 19.500l1-4.500L16 4.500l3.500 3.500L9 18.500zM13.500 7l3.500 3.500',
acces:c(12,5.2,1.700)+'M5 9.300c4.500 1.300 9.500 1.300 14 0M12 10.300v4M8.800 20.500l3.200-6.200l3.200 6.200',
bulle:'M6.500 4.500h11A2.500 2.500 0 0 1 20 7v6.500a2.500 2.500 0 0 1-2.500 2.500H12l-4.500 3.500V16h-1A2.500 2.500 0 0 1 4 13.500V7a2.500 2.500 0 0 1 2.500-2.500z',
cadenas:r(5,10.5,14,10,2.5)+'M8 10.500V8a4 4 0 0 1 8 0v2.500M12 14.500v2',
nuage:'M7.500 18.500a4 4 0 0 1-.6-7.950a5.500 5.500 0 0 1 10.600.95a3.500 3.500 0 0 1 0 7z',
echange:'M4.500 8.500H19M15.500 5L19 8.500L15.500 12M19.500 15.500H5M8.500 12L5 15.500L8.500 19',
marche:'M12 3.500v7.500M7.200 6.300a7.500 7.500 0 1 0 9.600 0',
lune:'M19.800 14.300A8.200 8.200 0 1 1 9.700 4.200a6.500 6.500 0 0 0 10.100 10.100z',
soleil:c(12,12,3.8)+'M12 3v1.500M12 19.500V21M3 12h1.500M19.500 12H21M5.600 5.600l1.100 1.100M17.300 17.300l1.100 1.100M5.600 18.400l1.100-1.100M17.300 6.700l1.100-1.100',
majour:'M19.500 12a7.500 7.500 0 1 1-2.200-5.300L19.500 9M19.500 4.500V9H15',
verifier:'M4 13.500l3.500-9l3.500 9M5.300 10.500h4.400M11.500 17l3 3l6-7',
boite:'M5.500 9.500V17A2.500 2.500 0 0 0 8 19.500h8a2.500 2.500 0 0 0 2.500-2.500V9.500'+r(4,4.5,16,5,1.8)+'M10 13h4',
info:c(12,12,8.5)+'M12 11.500v4.500'+pt([12,8.100]),
imprimante:'M7.500 8.500v-4h9v4M7.500 16.500h-1A2.500 2.500 0 0 1 4 14v-3a2.500 2.500 0 0 1 2.500-2.500h11A2.500 2.500 0 0 1 20 11v3a2.500 2.500 0 0 1-2.500 2.500h-1M7.500 14h9v6h-9z',
bluetooth:'M7.500 8.500l9 7l-4.500 4v-15l4.500 4l-9 7',
precedent:'M14.500 6l-6 6l6 6',suivant:'M9.500 6l6 6l-6 6',haut:'M6 14.500l6-6l6 6',bas:'M6 9.500l6 6l6-6',menu:'M5 7.500h14M5 12h14M5 16.500h14',croix:'M7 7l10 10M17 7L7 17',plus:'M12 5.500v13M5.500 12h13',ejecter:'M12 5.500l6 7.500H6zM6 18h12',points:pt([5.5,12],[12,12],[18.5,12]),deux:r(4,5,16,14,2.5)+'M12 5v14'};
// nom Bismo -> noms demandés par KDE ; « -symbolic » est ajouté
const N={arbre:'view-list-tree',maison:'user-home go-home',ecran:'user-desktop preferences-desktop-display preferences-desktop-display-randr video-display computer',dossier:'folder inode-directory folder-publicshare folder-public folder-templates folder-open-recent system-file-manager',doc:'folder-documents preferences-desktop-filetype-association',image:'folder-pictures folder-image preferences-desktop-wallpaper',descendre:'folder-downloads folder-download',musique:'folder-music folder-sound emblem-music',video:'folder-videos folder-video',corbeille:'user-trash user-trash-full edit-delete',horloge:'document-open-recent preferences-system-time',globe:'folder-network network-workgroup folder-remote preferences-system-network-connection preferences-system-network-server network-wired',disque:'drive-harddisk drive-harddisk-root drive-harddisk-solidstate preferences-system-disks',cle:'drive-removable-media drive-removable-media-usb drive-removable-media-usb-pendrive media-removable',telephone:'smartphone phone',palette:'preferences-desktop-theme-global preferences-desktop-theme',goutte:'preferences-desktop-color',lettres:'preferences-desktop-font',plus:'preferences-desktop-font-installer list-add',formes:'preferences-desktop-icons',grille:'applications-all preferences-desktop-virtual view-list-icons',liste:'view-list-details view-list-text',deux:' view-split-left-right',etoile:'preferences-desktop-default-applications',bouclier:'preferences-security security-high firewall-config preferences-system-firewall',souris:'preferences-desktop-mouse input-mouse',pave:'preferences-desktop-touchpad input-touchpad',tactile:'preferences-desktop-touchscreen',clavier:'preferences-desktop-keyboard input-keyboard input-keyboard-virtual',lecture:'preferences-desktop-multimedia applications-multimedia',prise:'preferences-desktop-peripherals',wifi:'preferences-system-network network-wireless network-wireless-hotspot',personne:'preferences-desktop-user',gens:'preferences-system-users system-users',drapeau:'preferences-desktop-locale',curseurs:'preferences-desktop',roue:'preferences-system preferences-system-session-services configure',loupe:'preferences-desktop-search preferences-desktop-baloo plasma-search krunner edit-find search preferences-web-browser-shortcuts',sortie:'preferences-system-login system-log-out',fenetres:'preferences-system-windows preferences-system-tabbox',fenetre:'preferences-system-windows-actions preferences-desktop-theme-windowdecorations',cloche:'preferences-desktop-notification-bell preferences-desktop-notification',son:'preferences-desktop-sound',eclair:'preferences-system-power-management thunderbolt preferences-desktop-thunderbolt',bond:'preferences-desktop-animations',baguette:'preferences-desktop-effects',pointeur:'preferences-desktop-cursors',couches:'preferences-desktop-plasma-theme preferences-desktop-activities',bascule:'preferences-desktop-theme-applications',touche:'preferences-desktop-keyboard-shortcut',manette:'preferences-desktop-gaming',crayon:'preferences-desktop-tablet',acces:'preferences-desktop-accessibility',bulle:'preferences-desktop-feedback',cadenas:'preferences-desktop-user-password',nuage:'preferences-online-accounts',echange:'preferences-system-network-proxy',marche:'preferences-system-splash system-run',lune:'redshift-status-on',soleil:'lighttable',majour:'system-software-update view-refresh',verifier:'tools-check-spelling',boite:'xorg',info:'help-about hwinfo start-here documentinfo dialog-information',imprimante:'printer preferences-devices-printer',bluetooth:'preferences-system-bluetooth',precedent:'go-previous',suivant:'go-next',haut:'go-up',bas:'go-down',menu:'application-menu open-menu',ejecter:'media-eject'};
const svg=d=>`<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"><style type="text/css" id="current-color-scheme">.ColorScheme-Text{color:#fff}</style><path class="ColorScheme-Text" d="${d}" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>\n`;
const I={};for(const k in N){if(!T[k])throw Error('dessin absent : '+k);for(const n of N[k].split(' '))I[n+'-symbolic']=svg(T[k])}
// celles des barres d'outils servent aussi sans « -symbolic »
for(const n of ['go-previous','go-next','go-up','go-down','edit-find','search','application-menu','open-menu','view-list-icons','view-list-details','view-list-tree','view-list-text','view-refresh','configure','list-add','media-eject'])I[n]=I[n+'-symbolic'];
for(const n in I){const b=n.replace('-symbolic','');if(/^(preferences-(desktop|system-|web|online|security)|lighttable|redshift)/.test(b)&&!['preferences-system-time','preferences-desktop-notification-bell'].includes(b))I[b]=I[n]}
module.exports={T,N,I};
