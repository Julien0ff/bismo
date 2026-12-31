// Les curseurs de Bismo : une flèche et deux couches de Kubi qui s'ouvrent derrière.
// BismoCurseur (clair : flèche blanche) et BismoCurseurSombre (flèche encre) ; chaque thème global prend le sien.
// Écrit paquet/icons/*/cursors_scalable (vectoriel, pour Plasma) et cursors (images, pour les autres apps). Demande rsvg-convert et magick.
const fs=require('fs'),path=require('path'),{execFileSync:ex}=require('child_process');
const ENCRE='#2a0f55',ROSE='#f0459f',BLEU='#369df5',LAYERS=['#f0459f','#ffb04f','#36d9ad','#369df5','#8653f0'];
const TAILLES=[24,36,48,72],T=32,IMAGES=28,PAUSE=45; // grille de 32 pour une taille nominale de 24, comme Breeze
// ---- tracés
const FLECHE='M5 4.500L11.600 25.500L15.800 16.800L24.800 13Z';
const DOIGTS='M12.500 5.200V17M12.500 13V17.500M16.700 13V17.500M20.900 14V18.500M8 17.500L12 22.500',PAUME='M11.500 16H22V21.500Q22 26.500 17 26.500H15.500Q12.500 26.500 11 24L8 18.500Z';
const OUVERTE='M10.200 9.500V17M14.200 6.800V17M18.200 7.500V17M22.200 10V18.500M6.800 16.500L11 21.500',POING='M10.400 13.500V17M14.200 12.200V17M18 12.200V17M21.800 13.500V18M8 17.500L11 21.500',PAUME2='M9.500 15.500H22.800V20.500Q22.800 26 17 26H15Q12 26 10.200 23.500L7 18.500Z';
const dessins=sombre=>{const PLEIN=sombre?ENCRE:'#fff',BORD=sombre?'#fff':ENCRE;
const p=(d,c,w,plein)=>`<path d="${d}" fill="${plein?c:'none'}" stroke="${c}" stroke-width="${w}" stroke-linejoin="round" stroke-linecap="round"/>`;
const tourne=(a,s,x=16,y=16)=>a?`<g transform="rotate(${a} ${x} ${y})">${s}</g>`:s;
// deux couches décalées vers le bas à droite, le bord, puis la forme. L'angle tourne la forme, jamais les couches
const trait=(d,{w=2.6,a=0,plein=0,x=''}={})=>{const f=(c,e)=>tourne(a,p(d,c,w+e,plein));return`<g transform="translate(2.100 2.100) scale(.868)"><g transform="translate(3 2.400)">${f(BLEU,3)}</g><g transform="translate(1.500 1.200)">${f(ROSE,3)}</g>${f(BORD,3.2)}${f(PLEIN,0)}${x}</g>`};
const main=(doigts,paume,plis,w=4)=>{const f=(c,e)=>p(doigts,c,w+e)+p(paume,c,2+e,1);return`<g transform="translate(2.600 2)">${f(BLEU,2.4)}</g><g transform="translate(1.300 1)">${f(ROSE,2.4)}</g>${f(BORD,2.4)}${f(PLEIN,0)}${p(plis,BORD,1.1)}`};
const eventail=(d=FLECHE,x=4.5,y=4,s=1)=>[[-20*s,BLEU],[-10*s,ROSE]].map(([a,c])=>tourne(a,p(d,c,3.4,1),x,y)).join('')+p(d,BORD,4.2,1)+p(d,PLEIN,1.6,1);
const cristal=(x,y,s,k)=>{const n=LAYERS.length,e=t=>t<=0?0:t>=1?1:t<.5?4*t**3:1-((-2*t+2)**3)/2,an=i=>(n-1-i)*11+90*e((k-i*.07)/.66);const c=(i,w,f)=>`<rect x="${(-w/2).toFixed(2)}" y="${(-w/2).toFixed(2)}" width="${w.toFixed(2)}" height="${w.toFixed(2)}" rx="${(w*.2).toFixed(2)}" fill="${f}" transform="rotate(${an(i).toFixed(2)})"/>`;
return`<g transform="translate(${x} ${y})">${c(0,s+2.6,BORD)}${LAYERS.map((f,i)=>c(i,s*(1-i*.155),f)).join('')}</g>`};
// petite pastille en bas à droite de la flèche
const pastille=(g,c='#6a3fe0')=>`<circle cx="24" cy="24.500" r="6.600" fill="${BORD}"/><circle cx="24" cy="24.500" r="5.500" fill="${c}"/>${p(g,'#fff',1.7)}`;
const F=eventail(),non='M16 6A10 10 0 1 0 16 26A10 10 0 1 0 16 6',DBL='M5 16H27M9.500 11L4.500 16L9.500 21M22.500 11L27.500 16L22.500 21',BUTEE='M5 16H21M15.500 10L21.500 16L15.500 22M27 7V25',COIN='M7 7L20 20M20 11.500V20H11.500M26.500 14V26.500H14',COL='M12.500 6V26M19.500 6V26M8 11.500L3.500 16L8 20.500M24 11.500L28.500 16L24 20.500',DROITE='M5 16H26.500M18 7.500L26.500 16L18 24.500',QUATRE='M16 4.500V27.500M4.500 16H27.500M12.500 8L16 4.500L19.500 8M12.500 24L16 27.500L19.500 24M8 12.500L4.500 16L8 19.500M24 12.500L27.500 16L24 19.500',TEXTE='M12.500 6H19.500M16 6V26M12.500 26H19.500',LOUPE='M13.500 5A8.500 8.500 0 1 0 13.500 22A8.500 8.500 0 1 0 13.500 5',CRAYON='M5 27L7 20L20.500 6.500L25.500 11.500L12 25Z';
const loupe=g=>trait('M20 20L27 27',{w:3.4})+trait(LOUPE,{w:2.6,plein:1,x:p(g,BORD,2)});
const S={ // nom : [dessin, point actif x, y]
default:[F,4,3.4],'context-menu':[F+pastille('M21.500 22.300H26.500M21.500 24.600H26.500M21.500 26.900H26.500'),4,3.4],help:[F+pastille('M22.200 22.900Q22.400 21.200 24 21.200Q25.900 21.200 25.900 22.900Q25.900 24.100 24 24.900M24 27.700V27.750'),4,3.4],copy:[F+pastille('M24 21.500V27.500M21 24.500H27','#0f8f74'),4,3.4],alias:[F+pastille('M21.800 26.700Q21.800 23.400 26 23.400M24.300 21.600L26.200 23.400L24.300 25.200'),4,3.4],
'no-drop':[F+pastille('M22 22.500L26 26.500M26 22.500L22 26.500','#d42a72'),4,3.4],
right_ptr:[`<g transform="translate(32 0) scale(-1 1)">${F}</g>`,28,3.4],
pointer:[main(DOIGTS,PAUME,'M14.600 14V19M18.800 15V19.500'),12.5,3],openhand:[main(OUVERTE,PAUME2,'M12.200 13V17.500M16.200 12V17.500M20.200 13V17.500',3.5),16,16],'dnd-move':[main(POING,PAUME2,'M12.300 14.500V18M16.100 13.500V18M19.900 14.500V18',3.5),16,16],
text:[trait(TEXTE,{w:2}),16,16],'vertical-text':[trait(TEXTE,{w:2,a:90}),16,16],
'not-allowed':[trait(non,{w:2.6,plein:1,x:p(non,'#d42a72',3.2)+p('M9.300 9.300L22.700 22.700','#d42a72',3.2)}),16,16],
crosshair:[trait('M16 4.500V27.500M4.500 16H27.500',{w:1.8}),16,16],cell:[trait('M16 7V25M7 16H25',{w:4.6}),16,16],
size_hor:[trait(DBL),16,16],size_ver:[trait(DBL,{a:90}),16,16],size_fdiag:[trait(DBL,{a:45}),16,16],size_bdiag:[trait(DBL,{a:-45}),16,16],'col-resize':[trait(COL,{w:2.2}),16,16],'row-resize':[trait(COL,{w:2.2,a:90}),16,16],fleur:[trait(QUATRE,{w:2.2}),16,16],'all-scroll':[trait(QUATRE,{w:2.2}),16,16],
right_side:[trait(BUTEE),25.5,16],bottom_side:[trait(BUTEE,{a:90}),16,25.5],left_side:[trait(BUTEE,{a:180}),6.5,16],top_side:[trait(BUTEE,{a:-90}),16,6.5],
bottom_right_corner:[trait(COIN),25,25],bottom_left_corner:[trait(COIN,{a:90}),7,25],top_left_corner:[trait(COIN,{a:180}),7,7],top_right_corner:[trait(COIN,{a:-90}),25,7],
'right-arrow':[trait(DROITE,{w:3.2}),25.5,16],'down-arrow':[trait(DROITE,{w:3.2,a:90}),16,25.5],'left-arrow':[trait(DROITE,{w:3.2,a:180}),6.5,16],'up-arrow':[trait(DROITE,{w:3.2,a:-90}),16,6.5],center_ptr:[trait(DROITE,{w:3.2,a:-90}),16,6.5],
'zoom-in':[loupe('M13.500 9.800V17.200M9.800 13.500H17.200'),14,14],'zoom-out':[loupe('M9.800 13.500H17.200'),14,14],
pencil:[trait(CRAYON,{w:1.6,plein:1,x:p('M17 10L22 15M6.200 23.500L8.600 25.800',BORD,1.6)}),6,26],'color-picker':[trait('M6 26L7 21.500L16.500 12L20 15.500L10.500 25Z',{w:1.6,plein:1})+trait('M20.500 11.500L23.500 8.500',{w:6})+trait('M14.500 10.500L21.500 17.500',{w:2.4}),6.5,25.5],pirate:[trait('M8 8L24 24M24 8L8 24',{w:4}),16,16],
};
S.draft=S.pencil;S['dnd-no-drop']=S['no-drop'];S['x-cursor']=S.pirate;S['wayland-cursor']=S.default;
const film=f=>Array.from({length:IMAGES},(_,i)=>f(i/IMAGES));
S.wait=[film(k=>cristal(16,16,20,k)),16,16];S.progress=[film(k=>F+cristal(24,24.500,9.500,k)),4,3.4];return S};
const ALIAS='00000000000000020006000e7e9ffc3f:progress 00008160000006810000408080010102:size_ver 03b6e0fcb3499374a867c041f52298f0:not-allowed 08e8e1c95fe2fc01f976f1e063a24ccd:progress 1081e37283d90000800003c07f3ef6bf:copy 3085a0e285430894940527032f8b26df:alias 3ecb610c1bf2410f44200f48c40d3599:progress 4498f0e0c1937ffe01fd06f973665830:dnd-move 5c6cd98b3f3ebcb1f9c7f1c204630408:help 6407b0e94181790501fd1e167b474872:copy 640fb0e74195791501fd1ed57b41487f:alias 9081237383d90e509aa00f00170e968f:dnd-move 9d800788f1b08800ae810202380a0822:pointer a2a266d0498c3104214a47bd64ab0fc8:alias arrow:default b66166c04f8c3109214a4fbd64a50fc8:copy circle:not-allowed closedhand:dnd-move cross:crosshair crossed_circle:not-allowed d9ce0ab605698f320427677b458ad60b:help dnd-copy:copy dnd-none:dnd-move e29285e634086352946a0e7090d73106:pointer e-resize:size_hor ew-resize:size_hor fcf21c00b30f7e3f83fe0dfd12e71cff:dnd-move forbidden:no-drop grab:openhand grabbing:dnd-move half-busy:progress hand1:pointer hand2:pointer h_double_arrow:size_hor ibeam:text left_ptr:default left_ptr_help:help left_ptr_watch:progress link:alias move:dnd-move ne-resize:size_bdiag nesw-resize:size_bdiag n-resize:size_ver ns-resize:size_ver nw-resize:size_fdiag nwse-resize:size_fdiag plus:cell pointing_hand:pointer question_arrow:help sb_h_double_arrow:size_hor sb_v_double_arrow:size_ver se-resize:size_fdiag size_all:fleur size-bdiag:size_bdiag size-fdiag:size_fdiag size-hor:size_hor size-ver:size_ver split_h:col-resize split_v:row-resize s-resize:size_ver sw-resize:size_bdiag tcross:crosshair top_left_arrow:default v_double_arrow:size_ver watch:wait whats_this:help w-resize:size_hor xterm:text'.split(' ').map(x=>x.split(':'));
const svg=(s,w=T)=>`<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${w}" viewBox="0 0 ${T} ${T}">${s}</svg>\n`;
// format Xcursor : en-tête, table, puis une image par taille et par pas, en BGRA prémultiplié
function xcursor(images){const tete=Buffer.alloc(16+12*images.length);tete.write('Xcur');tete.writeUInt32LE(16,4);tete.writeUInt32LE(0x10000,8);tete.writeUInt32LE(images.length,12);let o=tete.length;const m=[tete];
images.forEach((im,i)=>{[0xfffd0002,im.nom,o].forEach((v,k)=>tete.writeUInt32LE(v,16+12*i+4*k));const h=Buffer.alloc(36);[36,0xfffd0002,im.nom,1,im.w,im.w,im.x,im.y,im.pause].forEach((v,k)=>h.writeUInt32LE(v,4*k));m.push(h,im.px);o+=36+im.px.length});return Buffer.concat(m)}
if(require.main===module){const tmp=fs.mkdtempSync(path.join(require('os').tmpdir(),'curseurs-'));
for(const [dos,nom,fr,sombre] of [['BismoCurseur','Bismo light','Bismo clair',0],['BismoCurseurSombre','Bismo dark','Bismo sombre',1]]){const S=dessins(sombre),d=path.join(__dirname,'paquet/icons',dos);fs.rmSync(d,{recursive:true,force:true});for(const s of['cursors','cursors_scalable'])fs.mkdirSync(path.join(d,s),{recursive:true});
fs.writeFileSync(d+'/index.theme',`[Icon Theme]\nName=${nom}\nName[fr]=${fr}\nComment=Bismo cursors\nComment[fr]=Les curseurs de Bismo\n`);
// tout sur une planche par taille, découpée ensuite
const L=Object.entries(S).flatMap(([n,[s,x,y]])=>[].concat(s).map((q,i,t)=>({n,q,x,y,i,anime:t.length>1}))),COLS=16,R=Math.ceil(L.length/COLS),lots={};
for(const t of TAILLES){const w=t*T/24,f=`${tmp}/${t}`;fs.writeFileSync(f+'.svg',`<svg xmlns="http://www.w3.org/2000/svg" width="${COLS*w}" height="${R*w}" viewBox="0 0 ${COLS*T} ${R*T}">${L.map((c,i)=>`<svg x="${i%COLS*T}" y="${(i/COLS|0)*T}" width="${T}" height="${T}" viewBox="0 0 ${T} ${T}">${c.q}</svg>`).join('')}</svg>`);
ex('rsvg-convert',['--unlimited',f+'.svg','-o',f+'.png']);const px=ex('magick',[f+'.png','-depth','8','bgra:-'],{maxBuffer:1<<30}),W=COLS*w;if(px.length!==W*R*w*4)throw Error('planche de travers');
L.forEach((c,i)=>{const b=Buffer.alloc(w*w*4);for(let y=0;y<w;y++)for(let x=0;x<w;x++){const s=(((i/COLS|0)*w+y)*W+i%COLS*w+x)*4,k=(y*w+x)*4,a=px[s+3];for(let z=0;z<3;z++)b[k+z]=Math.round(px[s+z]*a/255);b[k+3]=a}(lots[c.n]??=[]).push({nom:t,w,x:Math.round(c.x*w/T),y:Math.round(c.y*w/T),pause:c.anime?PAUSE:0,px:b})})}
for(const n in S){fs.writeFileSync(`${d}/cursors/${n}`,xcursor(lots[n]));const s=[].concat(S[n][0]),e=`${d}/cursors_scalable/${n}`;fs.mkdirSync(e);const m=s.map((q,i)=>{const f=s.length>1?`${n}-${String(i+1).padStart(2,'0')}.svg`:n+'.svg';fs.writeFileSync(`${e}/${f}`,svg(q));return{filename:f,...(s.length>1?{delay:PAUSE}:{}),hotspot_x:S[n][1],hotspot_y:S[n][2],nominal_size:24}});fs.writeFileSync(e+'/metadata.json',JSON.stringify(m,null,1)+'\n')}
for(const [a,b] of ALIAS)if(!S[a]){if(!S[b])throw Error('alias vers rien : '+a);for(const s of['cursors','cursors_scalable'])fs.symlinkSync(b,`${d}/${s}/${a}`)}
console.log(dos,Object.keys(S).length,'formes,',ALIAS.length,'autres noms')}
fs.rmSync(tmp,{recursive:true})}
module.exports={dessins,svg};
