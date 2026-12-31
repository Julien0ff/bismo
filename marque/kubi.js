// Kubi en entier, comme dans le système (theme/kubi/Cristal.qml) : sept couches et un visage toujours droit.
const {ENCRE}=require('./logo.js');
const CO=[['#ff7cc2','#f0459f'],['#ffd48a','#ffac49'],['#83f7d8','#36d9ad'],['#7fcbff','#369df5'],['#bd9bff','#8653f0'],['#ff7cc2','#f0459f'],['#ffd48a','#ffac49']];
const YEUX={calme:['M41 46V53M89 46V53',17],content:['M31 56Q42 40 53 56M77 56Q88 40 99 56',11],cache:['M31 50L51 57L31 64M99 50L79 57L99 64',10],regarde:['M31 50L51 57L31 64',10],souci:['M41 48V55M89 48V55',17],dort:['M31 52Q42 63 53 52M77 52Q88 63 99 52',10]};
const BOUCHE={calme:['M49 82Q65 95 81 82',10],content:['M45 77H85Q83 102 65 102Q47 102 45 77Z',7,1],cache:['M55 87H75',10],regarde:['M55 87H75',10],souci:['M50 94Q65 80 80 94',10],dort:['M65 87V88',14]};
// le visage seul, sur une grille de 130
const trait=([q,e,plein],c=ENCRE)=>`<path d="${q}" stroke-width="${e}" fill="${plein?c:'none'}"/>`;
const visage=h=>`<g stroke="${ENCRE}" fill="none" stroke-linecap="round" stroke-linejoin="round"><g class="yeux">${trait(YEUX[h])}${h==='regarde'?trait(['M89 52V59',17]):''}</g>${trait(BOUCHE[h])}</g>`;
let n=0;
function kubi(h,torsion=6){const id='q'+(n++);let d='',s='';CO.forEach(([a,b],i)=>{const w=620*(1-i*.115),o=(620-w)/2,r=w*.14,an=i===6?(h==='souci'?-6:0):(6-i)*torsion;
d+=`<linearGradient id="${id}${i}" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="${a}"/><stop offset="1" stop-color="${b}"/></linearGradient>`;
s+=`<g transform="rotate(${an} 310 310)">${i?`<rect x="${o-4}" y="${o-4}" width="${w+8}" height="${w+8}" rx="${r+4}" fill="${ENCRE}" opacity=".12"/>`:''}<rect x="${o}" y="${o}" width="${w}" height="${w}" rx="${r}" fill="url(#${id}${i})"/></g>`});
return`<svg viewBox="-95 -95 810 810" role="img" aria-label="Kubi"><defs>${d}</defs>${s}<g transform="rotate(${h==='souci'?-6:0} 310 310) translate(214 214) scale(1.477)">${visage(h)}</g></svg>`}
module.exports={kubi,visage,CO,YEUX,BOUCHE};
