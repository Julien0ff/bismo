// Icônes d'état de Bismo (réseau, son, batterie…), au trait rond de 2,2. Elles prennent la couleur du texte.
const T='fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"';
const enveloppe=(c,vb=26)=>`<svg xmlns="http://www.w3.org/2000/svg" width="22" height="22" viewBox="0 0 ${vb} ${vb}"><style type="text/css" id="current-color-scheme">.ColorScheme-Text{color:#fff}.ColorScheme-NegativeText{color:#ff9cb0}.ColorScheme-NeutralText{color:#ffc46b}.ColorScheme-PositiveText{color:#5ff0c8}</style>${c}</svg>\n`;
const g=(d,o=1,k='Text')=>d?`<path class="ColorScheme-${k}" d="${d}" ${T}${o<1?` opacity="${o}"`:''}/>`:'';
const d24=c=>enveloppe(`<g transform="translate(1 1)">${c}</g>`);
const barre=g('M4.5 4.5l15 15');
const point=k=>`<circle class="ColorScheme-${k}" cx="20.5" cy="19.5" r="3" fill="currentColor"/>`;
const wifi=(n,plus='')=>d24(['M12 18h.01','M7 13.7a7.5 7.5 0 0 1 10 0','M3.5 10a12.5 12.5 0 0 1 17 0'].map((d,i)=>g(d,i<n?1:.35)).join('')+plus);
const PORT='M5.5 6h13A1.5 1.5 0 0 1 20 7.5V16h-3.5v3h-9v-3H4V7.5A1.5 1.5 0 0 1 5.5 6zM9 10v2M12 10v2M15 10v2';
const cable=(on,plus='')=>d24(g(PORT,on?1:.4)+plus);
const HP='M4.5 10v4h3l4.5 3.5v-11L7.5 10z',O1='M15.5 9.5a4 4 0 0 1 0 5',O2='M18 7a7.5 7.5 0 0 1 0 10';
const son=(a,b)=>d24(g(HP)+g(O1,a?1:.35)+g(O2,b?1:.35));
const pile=(n,ch)=>{const k=!ch&&n<=20?'NegativeText':'Text',l=n?Math.max(2.5,15*n/100):0;return enveloppe(`<g transform="translate(1 7)"><rect class="ColorScheme-Text" x="1" y="1" width="23" height="14" rx="5" fill="none" stroke="currentColor" stroke-width="2.3"/><path class="ColorScheme-Text" d="M27 6v4" ${T}/>${l?`<rect class="ColorScheme-${k}" x="5" y="4.6" width="${l.toFixed(1)}" height="6.8" rx="${Math.min(2.5,l/2).toFixed(2)}" fill="currentColor"${ch?' opacity=".45"':''}/>`:''}${ch?`<path class="ColorScheme-PositiveText" d="M13.8 2.8L9.2 8.6h3l-1 4.6 4.8-6h-3.1z" fill="currentColor" stroke="currentColor" stroke-width="1" stroke-linejoin="round"/>`:''}</g>`,30)};
const CLOCHE='M6.5 16.5V11a5.5 5.5 0 0 1 11 0v5.5l1.5 1H5zM10.5 20.5h3';
const BT='M7.5 8.5l9 7-4.5 4v-15l4.5 4-9 7',CLE='M9 3.5h6v5H9zM7.5 8.5h9V18a2.5 2.5 0 0 1-2.5 2.5h-4A2.5 2.5 0 0 1 7.5 18z';
const PRESSE='M9 5H7a2 2 0 0 0-2 2v11a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2h-2M9.5 3.5h5v3h-5z',SOLEIL='M12 8a4 4 0 1 0 0 8a4 4 0 0 0 0-8M12 2.5v1.5M12 20v1.5M2.5 12h1.5M20 12h1.5M5.3 5.3l1 1M17.7 17.7l1 1M5.3 18.7l1-1M17.7 6.3l1-1';
const MICRO='M12 3.5a3 3 0 0 0-3 3v5a3 3 0 0 0 6 0v-5a3 3 0 0 0-3-3zM5.5 11.5a6.5 6.5 0 0 0 13 0M12 18v2.5';
const FLECHE='M12 4.5v10M7.5 10.5l4.5 4.5 4.5-4.5M5 19.5h14',CAM='M5 7.5h8a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2zM15 11l5.5-3v8L15 13';
const CLAVIER='M5 6.5h14a2 2 0 0 1 2 2v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-7a2 2 0 0 1 2-2zM7 10h.01M12 10h.01M17 10h.01M8.5 14h7';
const I={};const met=(noms,s)=>{for(const n of noms){I[n]=s;I[n+'-symbolic']=s}};
for(const [v,n] of [[0,1],[20,1],[40,2],[60,2],[80,3],[100,3]]){met([`network-wireless-${v}`,`network-wireless-${v}-locked`,`network-wireless-connected-${v}`],wifi(n));met([`network-wireless-${v}-limited`],wifi(n,point('NeutralText')))}
met(['network-wireless-connected-00','network-wireless-signal-none'],wifi(1));met(['network-wireless-connected-25','network-wireless-signal-weak'],wifi(1));met(['network-wireless-connected-50','network-wireless-signal-ok'],wifi(2));
met(['network-wireless-connected-75','network-wireless-signal-good','network-wireless-signal-excellent','network-wireless','network-wireless-on'],wifi(3));
met(['network-wireless-available','network-wireless-acquiring'],wifi(0));met(['network-wireless-disconnected','network-wireless-off','network-offline','network-unavailable','network-flightmode-on'],wifi(0,barre));
met(['network-wired','network-wired-activated','network-wired-activated-locked'],cable(1));met(['network-wired-activated-limited'],cable(1,point('NeutralText')));met(['network-wired-available'],cable(0));met(['network-wired-disconnected','network-wired-unavailable'],cable(0,barre));
met(['audio-volume-high','audio-volume-high-warning','audio-volume-high-danger','audio-on'],son(1,1));met(['audio-volume-medium'],son(1,0));met(['audio-volume-low'],son(0,0));met(['audio-volume-muted','audio-off'],d24(g(HP)+g('M16 9.7l4.6 4.6M20.6 9.7L16 14.3')));
for(let n=0;n<=100;n+=10){const k=String(n).padStart(3,'0');for(const p of ['','-profile-balanced','-profile-performance','-profile-powersave']){met([`battery-${k}${p}`],pile(n));met([`battery-${k}-charging${p}`],pile(n,1))}}
for(const [k,n] of Object.entries({full:100,good:60,low:20,caution:10,empty:0})){met([`battery-${k}`],pile(n));met([`battery-${k}-charging`],pile(n,1))}
met(['battery-missing'],pile(0));
met(['notification-inactive','notifications','preferences-desktop-notification-bell'],d24(g(CLOCHE)));met(['notification-active'],d24(g(CLOCHE)+`<circle class="ColorScheme-Text" cx="18.5" cy="6" r="3.4" fill="currentColor"/>`));met(['notification-disabled','notifications-disabled'],d24(g(CLOCHE,.4)+barre));
met(['network-bluetooth','network-bluetooth-activated','network-wireless-bluetooth'],d24(g(BT)));met(['network-bluetooth-inactive'],d24(g(BT,.4)+barre));
met(['device-notifier','media-removable','media-floppy','media-optical','drive-removable-media','drive-removable-media-usb','drive-removable-media-usb-pendrive','drive-optical','media-flash-sd-mmc'],d24(g(CLE)));met(['klipper'],d24(g(PRESSE)));met(['video-display-brightness','brightness-high','high-brightness'],d24(g(SOLEIL)));
met(['mic-on','mic-ready','microphone-sensitivity-high','microphone-sensitivity-medium','microphone-sensitivity-low'],d24(g(MICRO)));met(['mic-off','microphone-sensitivity-muted'],d24(g(MICRO,.4)+barre));
met(['update-none','update-low','update-medium','update-high','update-busy'],d24(g(FLECHE)));met(['camera-on','camera-ready'],d24(g(CAM)));met(['camera-off'],d24(g(CAM,.4)+barre));met(['input-keyboard-virtual-on','input-caps-on'],d24(g(CLAVIER)));met(['input-keyboard-virtual-off'],d24(g(CLAVIER,.4)+barre));
module.exports=I;
