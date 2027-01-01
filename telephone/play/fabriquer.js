#!/usr/bin/env node
// Dessine les images de la fiche du Play Store dans play/images. Usage : node telephone/play/fabriquer.js (demande Chrome et ImageMagick)
const fs=require('fs'),os=require('os'),path=require('path'),{execFileSync:x}=require('child_process'),R=path.join(__dirname,'../..'),O=path.join(__dirname,'images');
const {visage}=require('../../marque/kubi.js'),T=fs.mkdtempSync(path.join(os.tmpdir(),'play-')),F=f=>'file://'+path.join(R,f);
const C=[['#ff7cc2','#f0459f'],['#ffd48a','#ffac49'],['#83f7d8','#36d9ad'],['#7fcbff','#369df5'],['#bd9bff','#8653f0']],ENCRE='#2a0f55';
const base=`<meta charset="utf-8"><style>@font-face{font-family:B;src:url(${F('theme/polices/BismoSans-Bold.ttf')})}*{margin:0;box-sizing:border-box}body{overflow:hidden;font-family:B;color:${ENCRE}}`;
function photo(nom,L,H,h){fs.mkdirSync(path.join(T,path.dirname(nom)),{recursive:true});const p=path.join(T,nom+'.html'),s=path.join(T,nom+'.png');fs.writeFileSync(p,base+h);
  x('google-chrome-stable',['--headless','--disable-gpu','--hide-scrollbars','--allow-file-access-from-files','--force-device-scale-factor=1',`--window-size=${L},${H+120}`,'--virtual-time-budget=2000','--screenshot='+s,'file://'+p],{stdio:'ignore'});
  const o=path.join(O,nom+'.png');fs.mkdirSync(path.dirname(o),{recursive:true});x('magick',[s,'-crop',`${L}x${H}+0+0`,'+repage',...(nom==='icone'?['-define','png:color-type=6']:['-alpha','off','-define','png:color-type=2']),o])}
// icône : Google arrondit les coins lui-même
photo('icone',512,512,`body{background:#e6e4f8}img{position:absolute;left:66px;top:66px;width:380px}</style><img src="${F('marque/logo/bismo.svg')}">`);
// bannière : les couches de l'app, et Kubi qui dépasse
const bande=(i,y,a)=>`<path transform="rotate(${a} 512 ${y})" d="M-300 ${y}H1400V1100H-300Z" fill="url(#c${i})"/><path transform="rotate(${a} 512 ${y})" d="M-300 ${y-3}H1400" stroke="${ENCRE}" stroke-opacity=".13" stroke-width="6"/>`;
photo('banniere',1024,500,`body{background:#e6e2f6}svg{position:absolute;inset:0}h1{position:absolute;left:64px;top:52px;font-size:92px;line-height:1;letter-spacing:-.02em}</style>
<svg width="1024" height="500" viewBox="0 0 1024 500"><defs>${C.map((c,i)=>`<linearGradient id="c${i}" x1="0" y1="0" x2="1" y2=".6"><stop stop-color="${c[0]}"/><stop offset="1" stop-color="${c[1]}"/></linearGradient>`).join('')}</defs>
${bande(0,206,-3)}${bande(1,268,2)}${bande(2,328,-2.2)}${bande(3,388,1.6)}${bande(4,444,-1.6)}
<rect x="655" y="157" width="306" height="460" rx="46" fill="${ENCRE}" fill-opacity=".14"/><rect x="662" y="164" width="292" height="460" rx="40" fill="url(#c1)"/><g transform="translate(690 190) scale(1.82)">${visage('content')}</g></svg><h1>Bismo Connect</h1>`);
// écrans : une phrase, et l'app telle qu'elle est
const E={fr:[['accueil','Ton téléphone et ton PC, reliés','#cfc8f0'],['1','Tes photos arrivent toutes seules',C[2][0]],['4','Réponds à tes messages depuis le PC',C[1][0]],['3','Une télécommande dans ta poche',C[4][0]],['5','Copié sur l’un, collé sur l’autre',C[0][0]]],
en:[['accueil','Your phone and your PC, connected','#cfc8f0'],['1','Your photos copy themselves',C[2][0]],['4','Reply to messages from your PC',C[1][0]],['3','A remote in your pocket',C[4][0]]]};
for(const l in E)E[l].forEach(([f,t,c],i)=>photo(`${l}/${i+1}`,1080,1920,`body{background:${c}}h1{position:absolute;left:90px;right:90px;top:0;height:330px;display:grid;place-items:center;text-align:center;font-size:80px;line-height:1.06;letter-spacing:-.02em;text-wrap:balance}img{position:absolute;left:170px;top:330px;width:740px;border-radius:64px;box-shadow:0 0 0 12px ${ENCRE}}</style><h1>${t}</h1><img src="${F(`telephone/play/ecrans/${l}-${f}.webp`)}">`));
fs.rmSync(T,{recursive:true});
