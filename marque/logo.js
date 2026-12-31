// Le logo de Bismo : Kubi, calme, avec quatre couches. Usage : node logo.js (écrit logo/*.svg)
// Grille de 100. Deux dessins : le complet, et le petit (moins de 32 px) à deux couches et aux traits plus épais.
const fs=require('fs'),path=require('path');
const ENCRE='#2a0f55',NUIT='#f3f1fb',JOUR='#17161f';
const C={menthe:['#83f7d8','#36d9ad'],violet:['#8a5cf5','#5b32dd'],rose:['#ff7cc2','#f0459f'],coeur:['#ffe0a6','#ffb95c']};
// [côté, rotation, arrondi, couleur], de l'extérieur vers le cœur
const PLEIN=[[80,27,20,'menthe'],[73,18,18,'violet'],[65,9,16,'rose'],[54,0,14,'coeur']],PETIT=[[84,19,24,'rose'],[66,0,17,'coeur']];
const f=v=>+v.toFixed(2);
// carré arrondi tourné, en un seul tracé
function carre(w,a,r,cx=50,cy=50){const t=a*Math.PI/180,h=w/2,p=(x,y)=>f(cx+x*Math.cos(t)-y*Math.sin(t))+' '+f(cy+x*Math.sin(t)+y*Math.cos(t)),A=`A${r} ${r} 0 0 1 `;
return`M${p(-h+r,-h)}L${p(h-r,-h)}${A}${p(h,-h+r)}L${p(h,h-r)}${A}${p(h-r,h)}L${p(-h+r,h)}${A}${p(-h,h-r)}L${p(-h,-h+r)}${A}${p(-h+r,-h)}Z`}
const visage=(w,petit,c)=>{const s=w/130*(petit?1.12:1),t=f(50-65*s);return`<g transform="translate(${t} ${t}) scale(${f(s*100)/100})" fill="none" stroke="${c}" stroke-linecap="round" stroke-linejoin="round"><path d="M41 44V53M89 44V53" stroke-width="${petit?21:18}"/><path d="M48 81Q65 96 82 81" stroke-width="${petit?14:11}"/></g>`};
let n=0;
function cristal(petit){const L=petit?PETIT:PLEIN,id='k'+(n++);let d='',s='';
L.forEach(([w,a,r,c],i)=>{const [x,y]=C[c];
d+=`<linearGradient id="${id}${i}" gradientUnits="userSpaceOnUse" gradientTransform="rotate(${a} 50 50)" x1="${50-w/2}" y1="${50-w/2}" x2="${50+w/2}" y2="${50+w/2}"><stop offset="0" stop-color="${x}"/><stop offset="1" stop-color="${y}"/></linearGradient>`;
if(i&&!petit)s+=`<path d="${carre(w+2,a,r+1)}" fill="${ENCRE}" opacity=".13"/>`;s+=`<path d="${carre(w,a,r)}" fill="url(#${id}${i})"/>`});
return`<defs>${d}</defs>${s}${visage(L[L.length-1][0],petit,ENCRE)}`}
// une seule couleur : le cœur est un vrai trou, le visage reste
const mono=c=>`<path fill-rule="evenodd" fill="${c}" d="${carre(80,19,20)}${carre(59,0,15)}"/>${visage(59,true,c)}`;
const svg=(w,h,s)=>`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${f(w)} ${f(h)}" width="${f(w)}" height="${f(h)}">${s}</svg>\n`;
const NOM=JSON.parse(fs.readFileSync(path.join(__dirname,'nom.json'))),[x0,,x1]=NOM.bornes;
const X=112,signature=(k,c)=>svg(X+x1-x0+3,100,`${k}<path transform="translate(${f(X-x0)} ${50+NOM.capitale/2})" d="${NOM.d}" fill="${c}"/>`);
const TOUT={'bismo':svg(100,100,cristal()),'bismo-petit':svg(100,100,cristal(true)),'bismo-noir':svg(100,100,mono(JOUR)),'bismo-blanc':svg(100,100,mono('#fff')),
'bismo-nom-clair':signature(cristal(),JOUR),'bismo-nom-sombre':signature(cristal(),NUIT),'bismo-nom-noir':signature(mono(JOUR),JOUR),'bismo-nom-blanc':signature(mono('#fff'),'#fff')};
module.exports={TOUT,carre,cristal,mono,PLEIN,PETIT,C,ENCRE};
if(require.main===module){const o=path.join(__dirname,'logo');fs.mkdirSync(o,{recursive:true});for(const k in TOUT)fs.writeFileSync(path.join(o,k+'.svg'),TOUT[k]);console.log(Object.keys(TOUT).length+' fichiers')}
