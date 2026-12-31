// La charte graphique en une page. Usage : node charte.js (écrit charte.html ; demande rsvg-convert et magick)
const fs=require('fs'),path=require('path'),os=require('os'),{execFileSync:x}=require('child_process'),{TOUT,cristal,ENCRE}=require('./logo.js');
const T=path.join(__dirname,'../theme'),lis=f=>fs.readFileSync(f),uri=(b,t)=>`data:${t};base64,${Buffer.from(b).toString('base64')}`,svgUri=s=>uri(s,'image/svg+xml');
const img=(k,a='',alt='')=>`<img src="${svgUri(TOUT[k])}" alt="${alt}" ${a}>`;
// ---- Kubi en entier, sept couches, comme dans le système (theme/kubi/Cristal.qml)
const CO=[['#ff7cc2','#f0459f'],['#ffd48a','#ffac49'],['#83f7d8','#36d9ad'],['#7fcbff','#369df5'],['#bd9bff','#8653f0'],['#ff7cc2','#f0459f'],['#ffd48a','#ffac49']];
const YEUX={calme:['M41 46V53M89 46V53',17],content:['M31 56Q42 40 53 56M77 56Q88 40 99 56',11],cache:['M31 50L51 57L31 64M99 50L79 57L99 64',10],regarde:['M31 50L51 57L31 64',10],souci:['M41 48V55M89 48V55',17],dort:['M31 52Q42 63 53 52M77 52Q88 63 99 52',10]};
const BOUCHE={calme:['M49 82Q65 95 81 82',10],content:['M45 77H85Q83 102 65 102Q47 102 45 77Z',7,1],cache:['M55 87H75',10],regarde:['M55 87H75',10],souci:['M50 94Q65 80 80 94',10],dort:['M65 87V88',14]};
let n=0;
function kubi(h,torsion=6){const id='q'+(n++);let d='',s='';CO.forEach(([a,b],i)=>{const w=620*(1-i*.115),o=(620-w)/2,r=w*.14,an=i===6?(h==='souci'?-6:0):(6-i)*torsion;
d+=`<linearGradient id="${id}${i}" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="${a}"/><stop offset="1" stop-color="${b}"/></linearGradient>`;
s+=`<g transform="rotate(${an} 310 310)">${i?`<rect x="${o-4}" y="${o-4}" width="${w+8}" height="${w+8}" rx="${r+4}" fill="${ENCRE}" opacity=".12"/>`:''}<rect x="${o}" y="${o}" width="${w}" height="${w}" rx="${r}" fill="url(#${id}${i})"/></g>`});
const p=([q,e,plein],c=ENCRE)=>`<path d="${q}" stroke-width="${e}" fill="${plein?c:'none'}"/>`;
return`<svg viewBox="-95 -95 810 810" role="img" aria-label="Kubi"><defs>${d}</defs>${s}<g transform="rotate(${h==='souci'?-6:0} 310 310) translate(214 214) scale(1.477)" stroke="${ENCRE}" stroke-linecap="round" stroke-linejoin="round">${p(YEUX[h])}${h==='regarde'?p(['M89 52V59',17]):''}${p(BOUCHE[h])}</g></svg>`}
// ---- contrastes calculés
const lum=h=>{const [r,g,b]=[1,3,5].map(i=>parseInt(h.slice(i,i+2),16)/255).map(v=>v<=.03928?v/12.92:((v+.055)/1.055)**2.4);return .2126*r+.7152*g+.0722*b},ct=(a,b)=>{const [x,y]=[lum(a),lum(b)].sort((p,q)=>q-p);return((x+.05)/(y+.05)).toFixed(1).replace('.',',')};
const sw=(nom,hex,role,fg)=>{const f=fg||(+ct(hex,'#ffffff').replace(',','.')>=4.5?'#ffffff':ENCRE);return`<button class="sw" data-h="${hex}" style="background:${hex};color:${f}"><b>${nom}</b><span>${hex}</span><span>${role}</span></button>`};
// ---- fonds et icônes, pris dans le thème
const tmp=fs.mkdtempSync(path.join(os.tmpdir(),'charte-')),F=require('../theme/fonds.js');
const fond=(id,q)=>{const s=path.join(tmp,id+q+'.svg'),p=s+'.png',w=s+'.webp';fs.writeFileSync(s,F[id].dessin(q));x('rsvg-convert',['-w','720',s,'-o',p]);x('magick',[p,'-quality','84',w]);return uri(lis(w),'image/webp')};
const IC=[['system-file-manager','Explorer'],['org.kde.elisa','Musique'],['org.kde.gwenview','Photos'],['utilities-terminal','Terminal'],['plasmadiscover','Boutique'],['systemsettings','Réglages'],['bismo-telephone','Téléphone'],['accessories-text-editor','Notes'],['org.kde.kclock','Horloge'],['office-calendar','Calendrier'],['internet-mail','Courrier'],['org.kde.kweather','Météo']];
const ic=f=>svgUri(lis(path.join(T,'paquet/icons/Bismo/apps/scalable',f+'.svg')));
const sans=(k,a,t)=>`<figure><div class="faux">${k}</div><figcaption>${t}</figcaption></figure>`;
const police=g=>`@font-face{font-family:"Bismo Sans";font-weight:${g==='Bold'?700:500};src:url(${uri(lis(path.join(__dirname,'polices/BismoSans-'+g+'.woff2')),'font/woff2')}) format("woff2")}`;
const HUM=[['calme','Calme','Tout va bien. C’est aussi le visage du logo.'],['content','Content','C’est fini, c’est réussi.'],['cache','Yeux fermés','Tu tapes ton mot de passe.'],['regarde','Il triche','Tu as choisi d’afficher le mot de passe.'],['souci','Un souci','Mot de passe faux, rien trouvé, installation bloquée.'],['dort','Endormi','Écran verrouillé, démarrage, fond de nuit.']];
const TON=[['Ton PC revient comme avant. Tes fichiers n’ont pas bougé.','Échec de la mise à jour. Restauration du snapshot en cours.'],['Kubi n’a rien trouvé. Essaie avec un autre mot.','Aucun résultat ne correspond à votre recherche.'],['Tout effacer sur ce disque ?','Voulez-vous vraiment formater /dev/nvme0n1 ?']];
const html=`<!DOCTYPE html><html lang="fr"><head><meta charset="utf-8"><title>La charte de Bismo</title>
<meta name="claude:search" content="Charte graphique de Bismo, un système pour PC. On y trouve le logo et ses règles, le personnage Kubi et ses humeurs, les couleurs à copier d'un clic, la police, les icônes, les fonds d'écran et le ton des textes. La page est faite de grandes couches colorées aux coins ronds.">
<meta name="viewport" content="width=device-width,initial-scale=1"><style>
${police('Medium')}${police('Bold')}
*{box-sizing:border-box;min-width:0;margin:0}html{scroll-behavior:smooth}
body{color-scheme:light;background:#e6e2f6;color:#17161f;font:500 17px/1.55 "Bismo Sans",system-ui,sans-serif;overflow-x:clip}
h1,h2{font-weight:700;line-height:1.05;letter-spacing:-.02em;text-wrap:balance}h1{font-size:clamp(40px,6vw,76px)}h2{font-size:clamp(34px,4.4vw,56px);margin-bottom:18px}h3{font-size:22px;line-height:1.25;margin-bottom:6px}
.l{max-width:1180px;margin:auto;padding:0 28px}.intro{max-width:36em;margin-bottom:44px}
header{overflow:hidden}header .l{display:grid;grid-template-columns:1fr 1.05fr;align-items:center;gap:24px;min-height:min(720px,92vh);padding-bottom:90px}header p{font-size:20px;max-width:27em;margin:22px 0 28px}
header svg{width:128%;margin:-6% -20% -6% 0;display:block}nav{display:flex;flex-wrap:wrap;gap:8px}nav a{background:#17161f;color:#fff;text-decoration:none;border-radius:22px;height:44px;padding:0 18px;display:grid;place-items:center}nav a:hover{background:#5b32dd}
/* chaque partie est une couche posée sur la précédente */
section{border-radius:72px 72px 0 0;margin-top:-72px;padding:88px 0 160px;position:relative}
section:last-of-type{padding-bottom:88px}
#logo{background:#fff}#kubi{background:#5b32dd;color:#fff}#couleurs{background:#1d1836;color:#f3f1fb}#police{background:#ff8fcb;color:${ENCRE}}#icones{background:#7df0d2;color:${ENCRE}}#fonds{background:#86ccff;color:${ENCRE}}#ton{background:#ffc874;color:${ENCRE}}
.g2{display:grid;grid-template-columns:1fr 1fr;gap:20px}.p{border-radius:28px;display:grid;place-items:center;height:250px}.p img{height:96px;max-width:82%}.clair{background:#eceaf7}.sombre{background:#1d1836}.rose{background:#f0459f}
.marge{display:grid;grid-template-columns:1.1fr 1fr;gap:56px;align-items:center;margin:64px 0}.marge svg{width:100%;display:block;background:#eceaf7;border-radius:28px}
.tailles{display:flex;align-items:end;gap:28px;margin-top:22px;flex-wrap:wrap}.tailles div{text-align:center;font-size:15px}.tailles img{display:block;margin:0 auto 8px}
.non{display:grid;grid-template-columns:repeat(4,1fr);gap:20px}figure{margin:0}.faux{background:#eceaf7;border-radius:28px;height:190px;display:grid;place-items:center;overflow:hidden}.faux>*{width:104px;height:104px}figcaption{margin-top:12px;line-height:1.4}
.hum{display:grid;grid-template-columns:repeat(3,1fr);gap:36px 28px}.hum svg{width:100%;max-width:250px;display:block;margin:0 0 4px -20px}
.cs{display:grid;grid-template-columns:repeat(5,1fr);gap:14px;margin-bottom:14px}.cs.q{grid-template-columns:repeat(4,1fr)}
.sw{font:inherit;text-align:left;border:0;border-radius:28px;min-height:170px;padding:20px;display:flex;flex-direction:column;justify-content:end;line-height:1.35;cursor:pointer;transition:transform .18s}.sw b{font-size:20px}.sw:hover{transform:translateY(-4px)}.sw span{font-size:15px}
:focus-visible{outline:3px solid #fff;outline-offset:3px;box-shadow:0 0 0 7px #5b32dd}#couleurs h3{margin:40px 0 14px}
.geant{font-weight:700;font-size:clamp(90px,21vw,270px);line-height:.95;letter-spacing:-.04em;margin:0 0 30px -.04em}
.ech{display:grid;gap:10px}.ech div{display:grid;grid-template-columns:200px 1fr;align-items:baseline;gap:20px}
.ics{display:grid;grid-template-columns:repeat(6,1fr);gap:34px 20px;text-align:center;margin-bottom:56px}.ics img{width:88px;height:88px;display:block;margin:0 auto 10px}
ul{padding-left:1.1em;max-width:44em}li{margin:8px 0}
.fs{display:grid;grid-template-columns:repeat(3,1fr);gap:22px}.fs .f{border-radius:28px;overflow:hidden;aspect-ratio:16/9;display:grid;grid-template-columns:1fr 1fr}.fs .f i{background-size:200% 100%}.fs .f i+i{background-position:right}
.ton{display:grid;gap:16px}.ton div{display:grid;grid-template-columns:1.2fr 1fr;gap:32px;align-items:center;background:#fff;border-radius:28px;padding:26px 30px}.ton b{font-size:22px;line-height:1.3}.ton s{color:#55516a}
footer{background:#ffc874;color:${ENCRE};padding:0 0 70px}footer .l{display:grid;grid-template-columns:repeat(4,1fr);gap:28px}
#dit{position:fixed;left:50%;bottom:26px;transform:translate(-50%,90px);background:#17161f;color:#fff;border-radius:26px;padding:13px 24px;transition:transform .25s;z-index:9}#dit.v{transform:translate(-50%,0)}
@media(max-width:820px){header .l,.marge,.g2{grid-template-columns:1fr}header .l{padding-top:40px}header svg{width:120%;margin:0 -10%}section{border-radius:44px 44px 0 0;margin-top:-44px;padding:64px 0 116px}.non,.hum,.fs,.cs,.cs.q,footer .l{grid-template-columns:1fr 1fr}.ics{grid-template-columns:repeat(3,1fr)}.ton div,.ech div{grid-template-columns:1fr;gap:8px}.p{height:180px}.cs:not(.q) .sw:last-child{grid-column:span 2}.marge{gap:28px}}
@media(prefers-reduced-motion:reduce){*{transition:none!important;scroll-behavior:auto!important}}
</style></head><body>
<header><div class="l"><div><h1>La charte de Bismo</h1><p>Un PC simple, coloré et à toi. Tout part d’un cristal à sept couches, et cette page aussi.</p><nav aria-label="Parties">${[['logo','Logo'],['kubi','Kubi'],['couleurs','Couleurs'],['police','Police'],['icones','Icônes'],['fonds','Fonds'],['ton','Ton']].map(([a,b])=>`<a href="#${a}">${b}</a>`).join('')}</nav></div>${kubi('content')}</div></header>
<section id="logo"><div class="l"><h2>Le logo</h2><p class="intro">Kubi, calme, avec quatre couches. Il ne change jamais d’humeur : pour ça, il y a le personnage.</p>
<div class="g2"><div class="p clair">${img('bismo-nom-clair','','Bismo')}</div><div class="p sombre">${img('bismo-nom-sombre','','Bismo sur fond sombre')}</div><div class="p clair">${img('bismo-nom-noir','','Bismo en noir')}</div><div class="p rose">${img('bismo-nom-blanc','','Bismo en blanc')}</div></div>
<p style="margin-top:18px;max-width:44em">En couleur dès que c’est possible. En noir ou en blanc pour l’impression, la gravure, ou sur un fond déjà très coloré.</p>
<div class="marge"><svg viewBox="-34 -34 400 168" role="img" aria-label="Marge autour du logo"><rect x="-22" y="-22" width="${(112+210.15+3+44).toFixed(0)}" height="144" rx="14" fill="none" stroke="#5b32dd" stroke-width="1.5" stroke-dasharray="5 5"/>${TOUT['bismo-nom-clair'].replace(/^<svg[^>]*>|<\/svg>\s*$/g,'').replace(/k\d+(?=\d)/g,'marge')}<g fill="#5b32dd" font-size="9" font-weight="700" text-anchor="middle"><path d="M50 -22V3M46 -22H54M46 3H54" stroke="#5b32dd" stroke-width="1.5"/><text x="62" y="-6" text-anchor="start">un quart</text></g></svg>
<div><h3>De l’air autour</h3><p>Garde libre un quart de la hauteur du cristal, de chaque côté.</p><h3 style="margin-top:28px">Jamais trop petit</h3><p>Sous 32 pixels, prends la version à deux couches. Le nom disparaît sous 24 pixels de haut.</p>
<div class="tailles">${[[64,'bismo'],[32,'bismo'],[24,'bismo-petit'],[16,'bismo-petit']].map(([t,k])=>`<div>${img(k,`width="${t}" height="${t}"`)}${t} px</div>`).join('')}</div></div></div>
<h3 style="margin-bottom:18px">Ce qu’on ne fait pas</h3><div class="non">
${sans(img('bismo','style="width:min(170px,88%);height:80px;object-fit:fill"').replace(/data:[^"]+/,svgUri(TOUT.bismo.replace('<svg ','<svg preserveAspectRatio="none" '))),'','L’étirer')}
${sans(img('bismo','style="filter:hue-rotate(110deg)"'),'','Changer ses couleurs')}
${sans(img('bismo','style="transform:rotate(-24deg)"'),'','Pencher son visage')}
${sans(`<div style="background:#5fe9c3;width:100%;height:100%;display:grid;place-items:center">${img('bismo','width="104"')}</div>`,'','Le poser en couleur sur une de ses couches')}</div></div></section>
<section id="kubi"><div class="l"><h2>Kubi</h2><p class="intro">Le personnage du système. Il se montre quand il a quelque chose à dire et n’interrompt jamais ton travail. Son visage reste droit, seules les couches tournent. Il n’a pas de voix.</p>
<div class="hum">${HUM.map(([h,t,d])=>`<div>${kubi(h)}<h3>${t}</h3><p>${d}</p></div>`).join('')}</div></div></section>
<section id="couleurs"><div class="l"><h2>Les couleurs</h2><p class="intro">Cinq couleurs pour le cristal, une seule pour les boutons. Touche une couleur pour la copier.</p>
<div class="cs">${sw('Rose','#f0459f','couche',ENCRE)}${sw('Or','#ffac49','couche et cœur')}${sw('Menthe','#36d9ad','couche')}${sw('Ciel','#369df5','couche',ENCRE)}${sw('Lilas','#8653f0','couche')}</div>
<div class="cs q">${sw('Violet','#5b32dd','boutons, choix en cours')}${sw('Encre','#2a0f55','visage de Kubi')}${sw('Violet de nuit','#cbb8ff','liens sur fond sombre')}${sw('Rouge','#b3193c','erreurs sur fond clair')}</div>
<h3>Le jour</h3><div class="cs q">${sw('Fenêtre','#ffffff','fond')}${sw('Panneau','#f3f2f9','colonne de côté')}${sw('Texte','#17161f',ct('#17161f','#ffffff')+' pour 1 sur la fenêtre')}${sw('Texte discret','#55516a',ct('#55516a','#ffffff')+' pour 1')}</div>
<h3>La nuit</h3><div class="cs q">${sw('Fenêtre','#231f38','fond')}${sw('Panneau','#2f2a48','colonne de côté')}${sw('Texte','#f3f1fb',ct('#f3f1fb','#231f38')+' pour 1 sur la fenêtre')}${sw('Texte discret','#c3bedb',ct('#c3bedb','#231f38')+' pour 1')}</div>
<p style="margin-top:26px;max-width:44em">Un texte se lit toujours à 4,5 pour 1 au moins. Un texte sur une couche du cristal est en encre, sauf sur les deux violets, où il est en blanc.</p></div></section>
<section id="police"><div class="l"><h2>La police</h2><div class="geant" aria-hidden="true">Bismo</div><p class="intro">Bismo Sans, la plus ronde possible. C’est Google Sans Flex figée avec tous ses arrondis, libre sous licence OFL.</p>
<div class="ech"><div><span>Grand titre, gras</span><b style="font-size:clamp(34px,5vw,56px);line-height:1.1;letter-spacing:-.02em">seize heures trente</b></div><div><span>Titre, gras</span><b style="font-size:28px">Relie ton téléphone</b></div><div><span>Texte, moyen, 17</span><span>Montre le code à ton téléphone, c’est tout.</span></div><div><span>Le plus petit, 13</span><span style="font-size:13px">Dernière copie il y a deux minutes</span></div></div>
<p style="margin-top:32px;max-width:44em">Une majuscule au début, jamais des mots entiers en capitales. Pas d’italique.</p></div></section>
<section id="icones"><div class="l"><h2>Les icônes</h2><p class="intro">Des objets, chacun avec sa forme et sa couleur. On les reconnaît sans lire leur nom.</p>
<div class="ics">${IC.map(([f,t])=>`<div><img src="${ic(f)}" alt="">${t}</div>`).join('')}</div>
<ul><li>La lumière vient du haut, avec une ombre légère entre les couches.</li><li>Pas de carré arrondi avec un symbole blanc dessus.</li><li>Lisible à 20, 28 et 40 pixels, sur clair et sur sombre.</li><li>Les icônes des autres apps restent telles quelles : une marque qui existe ne se redessine pas.</li></ul></div></section>
<section id="fonds"><div class="l"><h2>Les fonds et les formes</h2><p class="intro">Sept fonds, chacun de jour et de nuit. Ils suivent l’heure. Le septième, Brume, est ton sur ton, pour le calme.</p>
<div class="fs">${Object.keys(F).slice(0,6).map(id=>`<figure><div class="f"><i style="background-image:url(${fond(id,0)})"></i><i style="background-image:url(${fond(id,1)})"></i></div><figcaption>${F[id].nom}</figcaption></figure>`).join('')}</div>
<ul style="margin-top:44px"><li>Tout est rond : 28 pixels pour une fenêtre, 32 pour la barre, 12 pour un champ, et les boutons sont des capsules.</li><li>Une fenêtre naît d’un cristal et se referme en cristal. Le reste bouge peu.</li><li>Les sons sont des cloches, en ré majeur. Monter veut dire que ça arrive, descendre que ça part.</li></ul></div></section>
<section id="ton"><div class="l"><h2>Le ton</h2><p class="intro">On tutoie. On dit ce qui se passe et quoi faire, avec des mots de tous les jours.</p>
<div class="ton">${TON.map(([o,no])=>`<div><b>${o}</b><s>${no}</s></div>`).join('')}</div></div></section>
<footer><div class="l">${[['Bismo','Le système. Avec une majuscule dans un texte.'],['Kubi','Le personnage, jamais le système.'],['Bismo Connect','L’app Android. Sur le PC, elle s’appelle Téléphone.'],['Explorer et Explore','Explorer range tes fichiers, Explore va sur le web.']].map(([a,b])=>`<div><h3>${a}</h3><p>${b}</p></div>`).join('')}</div></footer>
<div id="dit" role="status"></div>
<script>{const d=document.getElementById('dit');let t;document.addEventListener('click',async e=>{const b=e.target.closest('.sw');if(!b)return;let m=b.dataset.h+' copié';try{await navigator.clipboard.writeText(b.dataset.h)}catch{m=b.dataset.h}d.textContent=m;d.className='v';clearTimeout(t);t=setTimeout(()=>d.className='',1600)})}</script></body></html>`;
fs.writeFileSync(path.join(__dirname,'charte.html'),html);console.log('charte.html',(html.length/1024|0)+' Ko');
