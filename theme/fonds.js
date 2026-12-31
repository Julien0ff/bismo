// Les fonds d'écran de Bismo, tous faits du même cristal. Chacun existe de jour et de nuit. Rendus en PNG par fonds.sh.
const C=[['#ff7cc2','#f0459f'],['#ffd48a','#ffac49'],['#83f7d8','#36d9ad'],['#7fcbff','#369df5'],['#bd9bff','#8653f0'],['#ff7cc2','#f0459f'],['#ffd48a','#ffac49']];
const JOUR=['#eceaf9','#d9dcf5'],NUIT=['#1d1836','#141026'];
let n=0;const f=x=>+x.toFixed(1);
const degrade=(a,b,o='x1="0" y1="0" x2="1" y2="1"')=>{const i='g'+n++;return[`url(#${i})`,`<linearGradient id="${i}" ${o}><stop offset="0" stop-color="${a}"/><stop offset="1" stop-color="${b}"/></linearGradient>`]};
const carre=(x,y,w,r,fill,plus='')=>`<rect x="${f(x-w/2)}" y="${f(y-w/2)}" width="${f(w)}" height="${f(w)}" rx="${f(r)}" fill="${fill}" ${plus}/>`;
// cristal vu de face : couches emboîtées, `vrille` tourne chaque couche un peu plus que la précédente
function cristal(x,y,t,rot,{vrille=0,couches=C,pas=.137,decale=0}={}){let s='',d='';couches.forEach((_,i)=>{const [a,b]=couches[(i+decale)%couches.length],w=t*(1-i*pas),[g,def]=degrade(a,b);d+=def;
s+=`<g transform="rotate(${f(rot+i*vrille)} ${x} ${y})">${i?carre(x,y,w+t*.012,w*.14+t*.006,'#2a0f55','opacity=".09"'):''}${carre(x,y,w,w*.14,g)}</g>`});return`<defs>${d}</defs>${s}`}
const page=(nuit,dedans,fd)=>{const [a,b]=fd||(nuit?NUIT:JOUR),[g,d]=degrade(a,b,'x1=".3" y1="0" x2=".7" y2="1"');return`<svg xmlns="http://www.w3.org/2000/svg" width="3840" height="2160" viewBox="0 0 1440 810"><defs>${d}</defs><rect width="1440" height="810" fill="${g}"/>${dedans}${nuit?'<rect width="1440" height="810" fill="#141026" opacity=".1"/>':''}</svg>`};
const visage=(x,y,w,dort)=>`<g transform="translate(${f(x-w/2)} ${f(y-w/2)}) scale(${w/130})" fill="none" stroke="#2a0f55" stroke-linecap="round" stroke-linejoin="round">${dort?'<path d="M31 53Q41 63 51 53M79 53Q89 63 99 53" stroke-width="9"/><path d="M57 90Q65 96 73 90" stroke-width="9"/>':'<path d="M41 48V55M89 48V55" stroke-width="17"/><path d="M50 94Q65 80 80 94" stroke-width="10" transform="rotate(180 65 87)"/>'}</g>`;
// hasard reproductible
const hasard=g=>()=>((g=Math.imul(g^g>>>15,g|1),g^=g+Math.imul(g^g>>>7,g|61),(g^g>>>14)>>>0)/4294967296);

// cristal en volume, posé au sol : des marches carrées vues de trois quarts
function temple(x,y,t,nuit){let s='',d='',h=0;const e=t*.075,N=7;for(let i=0;i<N;i++){const w=t*(1-i*.137),[a,b]=C[i],r=w*.13,c=w/2;
const iso=z=>`matrix(.866 .5 -.866 .5 ${f(x)} ${f(y-z)})`,[g,df]=degrade(a,b);d+=df;
// flancs : l'empilement serré du même carré arrondi donne des côtés pleins et des coins ronds
if(i)s+=`<g transform="${iso(h)}">${carre(0,0,w+t*.03,r+t*.015,'#2a0f55','opacity=".13"')}</g>`;
const [fl,dfl]=degrade(b,melange(b,'#2a0f55',.34),'x1="0" y1="1" x2="1" y2="0"');d+=dfl;for(let k=0;k<=e;k+=1)s+=`<g transform="${iso(h+k)}">${carre(0,0,w,r,fl)}</g>`;
h+=e;s+=`<g transform="${iso(h)}">${carre(0,0,w,r,g)}</g>`}return`<defs>${d}</defs>${s}`}
const melange=(a,b,k)=>'#'+[1,3,5].map(i=>Math.round(parseInt(a.slice(i,i+2),16)*(1-k)+parseInt(b.slice(i,i+2),16)*k).toString(16).padStart(2,'0')).join('');

module.exports={
Bismo:{nom:'Cristaux',en:'Crystals',dessin:q=>page(q,cristal(1410,770,520,18)+cristal(120,745,820,-24))},
BismoVallee:{nom:'Vallée',en:'Valley',dessin:q=>page(q,cristal(1130,190,q?118:138,q?20:8)+cristal(330,905,560,45,{decale:3})+cristal(1290,930,700,45,{decale:4})+cristal(800,985,760,45))},
// on regarde depuis l'intérieur : les couches suivent les bords de l'écran, le centre reste libre
BismoGeode:{nom:'Géode',en:'Geode',dessin:q=>{let s='',d='';const cadre=(i,g,plus,e=0)=>{const l=1760-i*106,h=1130-i*106,r=150-i*6;return`<rect x="${f(720-l/2-e)}" y="${f(405-h/2-e)}" width="${f(l+2*e)}" height="${f(h+2*e)}" rx="${r+e}" fill="${g}" transform="rotate(${f(-15+i*2.6)} 720 405)" ${plus||''}/>`};
s=`<rect width="1440" height="810" fill="${C[4][1]}"/>`;for(let i=0;i<7;i++){const [a,b]=i<6?C[(i+5)%6===5?0:i]:(q?NUIT:JOUR),[g,df]=degrade(a,b);d+=df;s+=cadre(i,'#2a0f55','opacity=".1"',8)+cadre(i,g)}return page(q,`<defs>${d}</defs>${s}`)}},
BismoTemple:{nom:'Marches',en:'Steps',dessin:q=>page(q,temple(1000,560,560,q)+temple(300,730,250,q)+temple(1330,760,200,q))},
BismoPluie:{nom:'Éclats',en:'Shards',dessin:q=>{const h=hasard(77),p=[];let s='';for(let essai=0;essai<4000&&p.length<46;essai++){const x=h()*1500-30,y=h()*870-30,k=(x/1440*.55+y/810*.75),t=k<.42?0:14+Math.pow(Math.max(0,k-.35),1.7)*210*(.45+h()*.75);if(!t||p.some(([a,b,c])=>Math.hypot(a-x,b-y)<(c+t)*.74))continue;p.push([x,y,t]);s+=cristal(f(x),f(y),t,h()*90,{decale:Math.floor(h()*5)})}return page(q,s)}},
BismoKubi:{nom:'Kubi',en:'Kubi',dessin:q=>page(q,cristal(1010,560,1180,-30,{vrille:5})+visage(1010,560,1180*(1-6*.137),q))},
BismoBrume:{nom:'Brume',en:'Mist',dessin:q=>{const t=q?['#2a2350','#332b60','#3d3472','#483d85','#544799','#6153ad','#7062c4']:['#dcd8f6','#d0caf3','#c3bbf0','#b6acec','#a99de8','#9c8ee4','#8f7fe0'];const k=t.map((a,i)=>[melange(a,'#ffffff',q?.04:.2),a]);return page(q,cristal(1130,650,900,-16,{couches:k})+cristal(150,700,330,22,{couches:k}))}},
};
