// Les photos de profil proposées par Bismo : Kubi sous plusieurs humeurs, puis des cristaux sans visage. Usage : node avatars.js (demande rsvg-convert)
// Affichées en rond : tout ce qui compte tient dans le cercle inscrit. Grille de 512, visage sur une grille de 130 comme partout.
const fs=require('fs'),path=require('path'),{execFileSync}=require('child_process');
const ENCRE='#2a0f55',P={rose:['#ff8fcb','#f0459f'],orange:['#ffd48a','#ffac49'],menthe:['#83f7d8','#36d9ad'],bleu:['#8fd2ff','#369df5'],violet:['#bd9bff','#8653f0']};
// le cœur est plus clair que les couches, pour que le visage se lise même en tout petit
const COEUR={rose:['#ffc2e2','#ff8cc8'],orange:['#ffe0a6','#ffb95c'],menthe:['#b4fce8','#5fe9c3'],bleu:['#c4e8ff','#7cc8ff'],violet:['#e0d1ff','#b797ff']};
const T='fill="none" stroke="'+ENCRE+'" stroke-linecap="round" stroke-linejoin="round"',t=(d,w=10)=>`<path d="${d}" ${T} stroke-width="${w}"/>`,pl=(d,c=ENCRE)=>`<path d="${d}" fill="${c}"/>`;
const YEUX=t('M41 46V53M89 46V53',17),SOURIRE=t('M49 82Q65 95 81 82'),RIRE=`<path d="M45 77H85Q83 102 65 102Q47 102 45 77Z" fill="${ENCRE}" stroke="${ENCRE}" stroke-width="7" stroke-linejoin="round"/>`;
const coeur=(x,y)=>pl(`M${x} ${y+15}C${x-24} ${y} ${x-16} ${y-16} ${x-7} ${y-14}Q${x-2} ${y-13} ${x} ${y-7}Q${x+2} ${y-13} ${x+7} ${y-14}C${x+16} ${y-16} ${x+24} ${y} ${x} ${y+15}Z`,'#d81e74');
const etoile=(x,y,r)=>pl(`M${x} ${y-r}Q${x+r*.2} ${y-r*.2} ${x+r} ${y}Q${x+r*.2} ${y+r*.2} ${x} ${y+r}Q${x-r*.2} ${y+r*.2} ${x-r} ${y}Q${x-r*.2} ${y-r*.2} ${x} ${y-r}Z`,'#fff');
// [fichier, couleurs du cœur vers l'extérieur, rotation, visage, derrière le cœur, par-dessus]
const L=[
['01 Kubi',['orange','rose','violet','bleu','menthe'],8,YEUX+SOURIRE],
['02 Kubi content',['rose','violet','bleu','menthe','orange'],-9,t('M31 56Q42 40 53 56M77 56Q88 40 99 56',11)+RIRE],
['03 Kubi malin',['menthe','bleu','violet','rose','orange'],10,t('M41 46V53',17)+t('M77 52Q88 42 99 52',10)+t('M49 80Q66 97 83 78')],
['04 Kubi endormi',['violet','bleu','menthe','orange','rose'],-7,t('M31 52Q42 63 53 52M77 52Q88 63 99 52')+t('M65 87V88',14)],
['05 Kubi lunettes de soleil',['bleu','violet','rose','orange','menthe'],9,t('M20 45H110',8)+pl('M23 42H61V54Q61 70 43 70Q24 70 23 52ZM69 42H107V52Q106 70 87 70Q69 70 69 54Z')+t('M32 50L38 50M78 50L84 50',5).replace(ENCRE,'#fff')+t('M52 90Q68 97 80 86')],
['06 Kubi casque',['orange','menthe','bleu','violet','rose'],-10,t('M31 53Q42 42 53 53M77 53Q88 42 99 53')+SOURIRE,`<path d="M-3 62V52A68 68 0 0 1 133 52V62" fill="none" stroke="${ENCRE}" stroke-width="11" stroke-linecap="round"/>`,`<rect x="-15" y="42" width="24" height="48" rx="12" fill="#5b32dd"/><rect x="121" y="42" width="24" height="48" rx="12" fill="#5b32dd"/>`],
['07 Kubi amoureux',['rose','orange','menthe','bleu','violet'],8,coeur(41,50)+coeur(89,50)+SOURIRE],
['08 Kubi surpris',['menthe','orange','rose','violet','bleu'],-8,t('M41 44V51M89 44V51',19)+t('M65 86V90',22)],
['09 Kubi lunettes rondes',['violet','rose','orange','menthe','bleu'],10,`<g ${T} stroke-width="7"><circle cx="40" cy="51" r="20" fill="#fff" fill-opacity=".55"/><circle cx="90" cy="51" r="20" fill="#fff" fill-opacity=".55"/><path d="M60 50Q65 46 70 50"/></g>`+t('M40 49V53M90 49V53',12)+t('M52 89Q65 97 78 89',9)],
['10 Kubi langue',['bleu','menthe','orange','rose','violet'],-9,t('M31 44L49 52L31 60M99 44L81 52L99 60')+`<path d="M56 85H78V95A11 11 0 0 1 56 95Z" fill="#ff5fa8"/>`+t('M46 84H84')],
['11 Kubi couronne',['rose','bleu','menthe','orange','violet'],7,YEUX+SOURIRE,'',`<path d="M31 8L25 -23L48 -9L65 -32L82 -9L105 -23L99 8Z" fill="#ffc54d" stroke="${ENCRE}" stroke-width="6" stroke-linejoin="round"/>`],
['12 Kubi chat',['orange','violet','bleu','rose','menthe'],-8,t('M41 46V53M89 46V53',15)+pl('M58 74H72L65 82Z')+t('M65 82Q59 94 48 88M65 82Q71 94 82 88',7)+t('M8 70L24 73M8 86L24 84M122 70L106 73M122 86L106 84',5),`<path d="M10 30L15 -20L54 6Z M120 30L115 -20L76 6Z" fill="#ffb95c" stroke="#ffb95c" stroke-width="12" stroke-linejoin="round"/><path d="M20 10L22 -7L37 4Z M110 10L108 -7L93 4Z" fill="#f0459f"/>`],
['13 Cristal',['orange','rose','violet','bleu','menthe'],18],
['14 Cristal marin',['bleu','menthe','bleu','violet','bleu'],-20],
['15 Cristal braise',['orange','rose','orange','rose','violet'],45],
['16 Cristal polaire',['violet','bleu','violet','rose','violet'],12,null,'',etoile(65,65,42)],
];
function dessin([,cs,rot,face,der='',dev='']){let d='',s='';const N=cs.length,nu=!face,c0=nu?200:300;
const gr=(i,[a,b])=>`<linearGradient id="g${i}" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="${a}"/><stop offset="1" stop-color="${b}"/></linearGradient>`;
for(let i=N-1;i>=0;i--){d+=gr(i,i||nu?P[cs[i]]:COEUR[cs[i]]);const w=i===N-1?1100:c0+i*(nu?92:80),r=w*.2,a=i?rot*(nu?1:.55+i*.45):(nu?rot:0),q=(w,r,f,p='')=>`<rect x="${256-w/2}" y="${256-w/2}" width="${w}" height="${w}" rx="${r}" fill="${f}" ${p}/>`;
const g=`<g transform="rotate(${a.toFixed(1)} 256 256)">${i<N-1?q(w+12,r+6,ENCRE,'opacity=".13"'):''}${q(w,r,`url(#g${i})`)}</g>`;
s+=i?g:`<g transform="translate(${256-c0/2} ${256-c0/2}) scale(${c0/130})">${der}</g>${g}`}
// une couronne ou des oreilles montent : tout descend un peu pour rester centré
const dy=/couronne/.test(arguments[0][0])?26:/chat/.test(arguments[0][0])?16:0;
s+=`<g transform="translate(${256-c0/2} ${256-c0/2}) scale(${c0/130})">${face||''}${dev}</g>`;
return`<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512"><defs>${d}</defs><g transform="translate(0 ${dy})">${s}</g></svg>`}
const O=path.join(__dirname,'paquet/avatars'),SRC=path.join(__dirname,'paquet/source/avatars');for(const o of [O,SRC]){fs.rmSync(o,{recursive:true,force:true});fs.mkdirSync(o,{recursive:true})}
for(const a of L){const f=path.join(SRC,a[0]+'.svg');fs.writeFileSync(f,dessin(a));execFileSync('rsvg-convert',['-w','512','-h','512',f,'-o',path.join(O,a[0]+'.png')])}
console.log(L.length+' photos de profil');
