#!/bin/bash
# Dessine les quatre couches de l'amorçage, d'après kubi/Cristal.qml. Chaque image déborde de 5 % autour de la couche.
d="$(cd "$(dirname "$0")" && pwd)"; o="${1:-$d/../paquet/plymouth/bismo}"; mkdir -p "$o"; cp "$d/bismo.plymouth" "$d/bismo.script" "$o/"
c=('#ff7cc2 #f0459f' '#ffd48a #ffac49' '#83f7d8 #36d9ad' '#7fcbff #369df5' '#bd9bff #8653f0' '#ff7cc2 #f0459f' '#ffd48a #ffac49')
for i in 3 4 5 6; do
  node -e '
const [i,a,b]=[+process.argv[1],process.argv[2],process.argv[3]];const w=620*(1-i*.115),m=w*.05,v=192/130,x=m+(w-192)/2;
const face=i===6?`<g transform="translate(${x} ${x}) scale(${v})" fill="none" stroke="#2a0f55" stroke-linecap="round" stroke-linejoin="round"><path stroke-width="10" d="M31 52Q42 63 53 52M77 52Q88 63 99 52"/><path stroke-width="14" d="M65 87V88"/></g>`:"";
console.log(`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${w+2*m} ${w+2*m}"><linearGradient id="g" x2="1" y2="1"><stop stop-color="${a}"/><stop offset="1" stop-color="${b}"/></linearGradient><rect x="${m-4}" y="${m-4}" width="${w+8}" height="${w+8}" rx="${w*.14+4}" fill="#2a0f55" fill-opacity=".12"/><rect x="${m}" y="${m}" width="${w}" height="${w}" rx="${w*.14}" fill="url(#g)"/>${face}</svg>`)' $i ${c[$i]} | rsvg-convert -w $(node -p "Math.round(1188*(1-$i*.115)*1.1)") -o "$o/couche$i.png"
done
ls -la "$o"
