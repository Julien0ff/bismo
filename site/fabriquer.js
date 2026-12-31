#!/usr/bin/env node
// Fabrique le site dans site/sortie. Usage : node site/fabriquer.js
// Le guide, la partie développeurs et les nouveautés viennent de docs/ : un seul texte à tenir à jour.
const fs=require('fs'),path=require('path'),R=path.join(__dirname,'..'),O=path.join(__dirname,'sortie'),lis=f=>fs.readFileSync(path.join(R,f),'utf8');
const {TOUT}=require('../marque/logo.js'),{kubi,visage,CO}=require('../marque/kubi.js'),V=JSON.parse(lis('cle/version.json')).version;
const GH='https://github.com/Julien0ff/bismo',DL=GH+'/releases/latest',SITE='https://bismo.thefoxy.me/',POIDS='2,1 Go';
const e=s=>s.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;'),ancre=s=>s.normalize('NFD').replace(/[\u0300-\u036f]/g,'').toLowerCase().replace(/[^a-z0-9]+/g,'-').replace(/^-|-$/g,'');
// ---- un Markdown réduit à ce que nos textes utilisent
const LOCAL={'docs/installer.md':'installer.html','docs/architecture.md':'developpeurs.html','CONTRIBUTING.md':'developpeurs.html'};
const lien=u=>/^(https?:|#|[a-z]+\.html|images\/)/.test(u)?(Object.entries(LOCAL).find(([k])=>u.endsWith('/blob/main/'+k))||[,u])[1]:LOCAL[u]||`${GH}/blob/main/${u}`;
function ligne(s){const c=[];s=s.replace(/`([^`]+)`/g,(_,x)=>{c.push(`<code>${e(x)}</code>`);return`\u0001${c.length-1}\u0001`});
s=e(s).replace(/!\[([^\]]*)\]\(([^)]+)\)/g,'<img src="$2" alt="$1" loading="lazy">').replace(/\[([^\]]+)\]\(([^)]+)\)/g,(_,t,u)=>`<a href="${lien(u)}">${t}</a>`).replace(/\*\*([^*]+)\*\*/g,'<strong>$1</strong>').replace(/ ([:;?!»])/g,'\u202f$1').replace(/« /g,'«\u202f').replace(/'/g,'’');
return s.replace(/\u0001(\d+)\u0001/g,(_,i)=>c[i])}
function md(t){const L=t.split('\n');let h='',i=0,p=[];const vide=()=>{if(p.length){h+=`<p>${ligne(p.join(' '))}</p>\n`;p=[]}};
while(i<L.length){const l=L[i];let m;
if(m=l.match(/^```/)){vide();const b=[];while(!/^```/.test(L[++i]))b.push(L[i].replace(/ {2,}# /,' # '));h+=`<pre tabindex="0"><code>${e(b.join('\n'))}</code></pre>\n`}
else if(m=l.match(/^(#{2,3}) (.+)/)){vide();const n=m[1].length;h+=`<h${n} id="${ancre(m[2])}">${ligne(m[2])}</h${n}>\n`}
else if(/^\|/.test(l)){vide();const r=[];while(/^\|/.test(L[i]||''))r.push(L[i++].replace(/^\||\|\s*$/g,'').split('|').map(c=>ligne(c.trim())));i--;h+=`<table><thead><tr>${r[0].map(c=>`<th>${c}</th>`).join('')}</tr></thead><tbody>${r.slice(2).map(x=>`<tr>${x.map(c=>`<td>${c}</td>`).join('')}</tr>`).join('')}</tbody></table>\n`}
else if(m=l.match(/^(- |\d+\. )/)){vide();const o=/\d/.test(m[1]),re=o?/^\d+\. /:/^- /;h+=o?'<ol>':'<ul>';while(re.test(L[i]||''))h+=`<li>${ligne(L[i++].replace(re,''))}</li>`;i--;h+=o?'</ol>\n':'</ul>\n'}
else if(/^<\/?details/.test(l)){vide();h+=l.replace(/<summary>(.*)<\/summary>/,(_,s)=>`<summary>${ligne(s)}</summary>`)+'\n'}
else if(!l.trim())vide();else p.push(l);i++}vide();return h}
// ---- gabarit
const MENU=[['installer','Installer'],['telephone','Téléphone'],['aide','Aide'],['developpeurs','Développeurs']];
const page=(nom,titre,desc,corps,suite='')=>`<!DOCTYPE html>
<html lang="fr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>${titre}</title><meta name="description" content="${desc}">
<link rel="canonical" href="${SITE}${nom==='index'?'':nom+'.html'}"><link rel="icon" href="logo/bismo-petit.svg" type="image/svg+xml"><link rel="apple-touch-icon" href="images/icone.png"><meta name="theme-color" content="#e6e2f6">
<meta property="og:type" content="website"><meta property="og:title" content="${titre}"><meta property="og:description" content="${desc}"><meta property="og:image" content="${SITE}images/partage.png"><meta property="og:url" content="${SITE}${nom==='index'?'':nom+'.html'}"><meta name="twitter:card" content="summary_large_image">
<link rel="preload" href="polices/BismoSans-Bold.woff2" as="font" type="font/woff2" crossorigin><link rel="stylesheet" href="style.css"></head><body>
<a class="saut" href="#contenu">Aller au contenu</a>
<nav class="barre" aria-label="Menu"><a class="marque" href="./" ${nom==='index'?'aria-current="page"':''}><img src="logo/bismo.svg" alt="" width="42" height="42">Bismo</a>${MENU.map(([f,t])=>`<a href="${f}.html"${f===nom?' aria-current="page"':''}>${t}</a>`).join('')}<a class="tel" href="${DL}">Télécharger</a><details><summary aria-label="Ouvrir le menu"><svg width="22" height="22" viewBox="0 0 22 22" fill="none" stroke="#fff" stroke-width="2.6" stroke-linecap="round" aria-hidden="true"><path d="M3 7H19M3 15H19"/></svg></summary><div>${MENU.map(([f,t])=>`<a href="${f}.html">${t}</a>`).join('')}</div></details></nav>
${corps}
<footer><div><div><img src="logo/bismo-nom-sombre.svg" alt="Bismo" width="150" height="46"><p>Bismo n’est affilié ni à Arch Linux ni à KDE. Le code est libre, sous licence GPL-3.0.</p></div>
<div><a href="${DL}">Télécharger</a><a href="installer.html">Installer</a><a href="telephone.html">Relier un téléphone</a></div><div><a href="aide.html">Aide</a><a href="nouveautes.html">Nouveautés</a><a href="confidentialite.html">Confidentialité</a></div><div><a href="developpeurs.html">Développeurs</a><a href="charte.html">Charte graphique</a><a href="${GH}">Code sur GitHub</a></div></div></footer>${suite}</body></html>
`;
const simple=(nom,titre,sous,[a,b],texte,plan=true)=>{const h=md(texte),s=[...h.matchAll(/<h2 id="([^"]+)">(.+?)<\/h2>/g)];
return page(nom,titre+' - Bismo',sous,`<main id="contenu"><div class="tete" style="--a:${a};--b:${b}"><div><h1>${titre}</h1><p>${sous}</p></div></div><div class="feuille"><div class="page${plan?'':' seule'}">${plan?`<nav class="sommaire" aria-label="Sur cette page">${s.map(([,i,t])=>`<a href="#${i}">${t}</a>`).join('')}</nav>`:''}<article>${h}</article></div></div></main>`)};
// ---- l'accueil
const ico=(f,t)=>`<div><img src="icones/${f}.svg" alt="" width="100" height="100">${t}</div>`;
const IC=[['system-file-manager','Explorer'],['explore','Explore'],['org.kde.elisa','Musique'],['org.kde.gwenview','Photos'],['accessories-text-editor','Notes'],['plasmadiscover','Boutique'],['office-calendar','Calendrier'],['internet-mail','Courrier'],['org.kde.kweather','Météo'],['org.kde.kclock','Horloge'],['utilities-terminal','Terminal'],['systemsettings','Réglages']];
const mini=h=>kubi(h).replace(/viewBox="[^"]+"/,'viewBox="-60 -60 740 740"').replace('role="img" aria-label="Kubi"','aria-hidden="true"');
const S=[
['installation','Sept questions, et c’est installé',`<p>À côté de Windows, sur tout le disque, ou juste pour essayer depuis la clé. Kubi gagne une couche à chaque réponse.</p><a class="lien" href="installer.html">Lire le guide</a>`,`<img class="ecran" src="images/accueil.webp" width="1920" height="1080" alt="L’accueil de Bismo : Kubi demande ta langue">`],
['bureau','Tout est dessiné ensemble',`<p>Icônes, fonds, sons, animations : chaque morceau vient du même cristal. Le bureau est clair le jour et sombre la nuit.</p>`,`<img class="ecran" src="images/menu.webp" width="1920" height="1080" alt="Le bureau de Bismo, avec le menu ouvert">`],
['relier','Ton téléphone, sans compte',`<p>Tu scannes un code, une seule fois. Photos, fichiers, notifications et télécommande passent par ton Wi-Fi, chiffrés.</p><a class="lien" href="telephone.html">Tout ce que ça fait</a>`,`<div class="duo"><img class="fen" src="images/telephone.webp" width="1000" height="704" alt="L’app Téléphone sur le PC"><img class="app" src="images/connect.webp" width="720" height="1600" alt="L’app Bismo Connect sur Android"></div>`],
['mises-a-jour','Une mise à jour ratée s’annule toute seule',`<p>Bismo copie le système avant d’y toucher. Tu choisis quand installer, et tes fichiers ne bougent jamais.</p>`,`<ol class="retour"><li>${mini('dort')}<div><b>Il se copie</b><span>Le système d’avant reste à l’abri.</span></div></li><li>${mini('souci')}<div><b>La nouvelle version ne démarre pas</b><span>Il réessaie une fois.</span></div></li><li>${mini('content')}<div><b>Il revient comme avant</b><span>Tu retrouves ton PC, sans rien faire.</span></div></li></ol>`],
['apps','Ajoute ce que tu veux',`<p>Les apps viennent de Flathub, et le navigateur est Explore. Dessous, c’est Arch Linux et KDE Plasma : tout s’ouvre et tout se change.</p><a class="lien" href="developpeurs.html">Voir comment c’est fait</a>`,`<div class="icones">${IC.map(a=>ico(...a)).join('')}</div>`],
['avant','Avant de te lancer',`<p>Bismo est jeune. Il a surtout tourné dans des PC simulés : sauvegarde tes fichiers, ou essaie-le d’abord depuis la clé.</p><a class="lien" href="aide.html">Les questions fréquentes</a>`,`<ul class="besoin"><li><b>Un PC 64 bits, en UEFI</b>Avec 4 Go de mémoire ou plus.</li><li><b>Secure Boot désactivé</b>Le guide montre où le trouver.</li><li><b>Une clé USB de 4 Go</b>Tout ce qu’elle contient sera effacé.</li><li><b>Android 10 ou plus récent</b>Seulement pour relier ton téléphone.</li></ul>`],
['telecharger','On y va ?',`<p>Bismo ${V}, gratuit et libre. L’image fait ${POIDS}.</p><a class="bouton encre" href="${DL}">Télécharger Bismo</a><div class="petits"><a class="lien" href="installer.html">Préparer la clé</a><a class="lien" href="nouveautes.html">Ce qu’il y a dedans</a></div>`,`<svg class="coeur-visage" viewBox="0 0 130 130" aria-hidden="true">${visage('content')}</svg>`]];
const accueil=page('index','Bismo, un PC simple, coloré et à toi','Un système gratuit et libre pour ton PC. Il s’installe en sept questions, se relie à ton téléphone sans compte et sait revenir en arrière.',`<main id="contenu"><div class="scene"><header class="debut"><h1>Un PC simple,<br>coloré et à toi</h1><p><a class="bouton" href="${DL}">Télécharger Bismo</a></p><p class="info">Version ${V}, gratuite et libre. ${POIDS}.</p>${kubi('calme')}</header>
${S.map(([id,t,p,v],i)=>`<div class="bord" aria-hidden="true"></div><section class="couche" id="${id}" style="--a:${CO[i][0]};--b:${i===4?'#a47bf7':CO[i][1]}"><div class="dedans"><div><h2>${t}</h2>${p}</div>${v}</div></section>`).join('\n')}
<svg class="visage-flottant" viewBox="0 0 130 130" aria-hidden="true"><g class="calme">${visage('calme')}</g><g class="fin">${visage('content')}</g></svg></div></main>`,'<script src="accueil.js"></script>');
// ---- écriture
fs.rmSync(O,{recursive:true,force:true});for(const d of['polices','logo','images','icones'])fs.mkdirSync(path.join(O,d),{recursive:true});
const pose=(f,c)=>fs.writeFileSync(path.join(O,f),f.endsWith('.html')?c.replace(/(<body>)([\s\S]*)/,(_,a,b)=>a+b.replace(/Wi-Fi/g,'<span class="nb">Wi-Fi</span>')):c),copie=(a,b)=>fs.copyFileSync(path.join(R,a),path.join(O,b));
pose('index.html',accueil);for(const f of['style.css','accueil.js'])copie('site/'+f,f);
pose('installer.html',simple('installer','Installer Bismo','Compte une clé USB, un peu de patience et sept questions.',['#ff8fcb','#f0459f'],lis('docs/installer.md').replace(/^# .+\n/,'').replace(/## Si ça coince[\s\S]*/,'## Si ça coince\nRegarde les [questions fréquentes](aide.html).\n').replace('la page des versions',`[la page des versions](${DL})`)));
pose('telephone.html',simple('telephone','Relie ton téléphone','Un code à scanner, et ton PC et ton téléphone se connaissent.',['#83f7d8','#36d9ad'],lis('site/pages/telephone.md').replace('la page des versions',`[la page des versions](${DL})`)));
pose('aide.html',simple('aide','Besoin d’aide ?','Les réponses aux questions qui reviennent le plus.',['#ffd48a','#ffac49'],lis('site/pages/aide.md')));
pose('developpeurs.html',simple('developpeurs','Pour les développeurs','Où se trouve chaque morceau, comment le fabriquer et comment aider.',['#7fcbff','#369df5'],lis('docs/architecture.md').replace(/^# .+\n/,'## Où se trouve quoi\n')+'\n'+lis('CONTRIBUTING.md').replace(/^# .+\n/,'').replace(/^\nMerci[^\n]*\n/,'').replace('## Essayer sans risque',`## Le code\nTout est sur [GitHub](${GH}).\n\n## Essayer sans risque`)));
const vs=fs.readdirSync(path.join(R,'docs/versions')).filter(f=>f.endsWith('.md')).map(f=>f.slice(0,-3)).sort((a,b)=>b.localeCompare(a,'fr',{numeric:true}));
pose('nouveautes.html',simple('nouveautes','Les nouveautés','Ce qui change, version par version.',['#c9abff','#9c70f5'],vs.map(v=>`## Bismo ${v}\n${lis(`docs/versions/${v}.md`)}`).join('\n'),false));
pose('confidentialite.html',simple('confidentialite','Confidentialité','Ce que Bismo envoie, et à qui.',['#ff8fcb','#f0459f'],lis('site/pages/confidentialite.md'),false));
pose('charte.html',lis('marque/charte.html').replace('aria-label="Parties">','aria-label="Parties"><a href="./" style="background:#5b32dd">Retour au site</a>'));
for(const f of fs.readdirSync(path.join(R,'marque/polices')))copie('marque/polices/'+f,'polices/'+f);for(const f in TOUT)copie(`marque/logo/${f}.svg`,`logo/${f}.svg`);
for(const [f] of IC)copie(`theme/paquet/icons/Bismo/apps/scalable/${f}.svg`,`icones/${f}.svg`);for(const f of['accueil','menu','telephone','connect','app'])copie(`docs/images/${f}.webp`,`images/${f}.webp`);
for(const f of['partage.png','icone.png'])if(fs.existsSync(path.join(__dirname,f)))copie('site/'+f,'images/'+f);
const P=fs.readdirSync(O).filter(f=>f.endsWith('.html'));pose('sitemap.xml',`<?xml version="1.0" encoding="UTF-8"?><urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">${P.map(f=>`<url><loc>${SITE}${f==='index.html'?'':f}</loc></url>`).join('')}</urlset>`);pose('robots.txt',`User-agent: *\nAllow: /\nSitemap: ${SITE}sitemap.xml\n`);
// aucun lien interne cassé
let faux=0;for(const f of P){const h=fs.readFileSync(path.join(O,f),'utf8');for(const [,u] of h.matchAll(/(?:href|src)="([^"]+)"/g)){if(/^(https?:|data:|\.\/$)/.test(u))continue;const [a,b]=u.split('#'),c=a?path.join(O,a):path.join(O,f);if(!fs.existsSync(c)||(b&&!fs.readFileSync(c,'utf8').includes(`id="${b}"`))){console.error(f,'→',u);faux++}}}
console.log(P.length+' pages');process.exit(faux?1:0);
