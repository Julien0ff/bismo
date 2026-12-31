// Lit un WAV 48 kHz stéréo : attaques, notes dominantes et tonalité. node analyse.js fichier.wav [secondes max]
const fs=require('fs');const b=fs.readFileSync(process.argv[2]);let o=12;while(b.toString('latin1',o,o+4)!=='data')o+=8+b.readUInt32LE(o+4);const n0=Math.min(b.readUInt32LE(o+4),b.length-o-8);const d=new Int16Array(b.buffer.slice(b.byteOffset+o+8,b.byteOffset+o+8+n0-n0%4));
const R=48000,N=Math.min(d.length/2,(+process.argv[3]||1e9)*R)|0,x=new Float32Array(N);for(let i=0;i<N;i++)x[i]=(d[2*i]+d[2*i+1])/65536;
const nom=['do','do#','ré','ré#','mi','fa','fa#','sol','sol#','la','la#','si'];const H=2400,W=9600,M=[];for(let m=36;m<=100;m++)M.push(m);
const T=[];for(let t=0;t+W<=N;t+=H){const v=M.map(m=>{const w=2*Math.PI*440*2**((m-69)/12)/R,c=2*Math.cos(w);let a=0,q=0;for(let i=0;i<W;i++){const s=x[t+i]*(.5-.5*Math.cos(2*Math.PI*i/W))+c*a-q;q=a;a=s}return Math.sqrt(Math.max(0,a*a+q*q-c*a*q))/W});T.push(v)}
// une note arrive quand sa hauteur monte nettement
const max=Math.max(...T.flat()),dep=[];for(let j=0;j<T.length;j++)for(let k=1;k<M.length-1;k++){const v=T[j][k],p=j>1?T[j-2][k]:0;if(v>max*.07&&v>p*2.2&&v>T[j][k-1]&&v>T[j][k+1]&&!dep.some(e=>e.k===k&&j-e.j<6))dep.push({j,k,v})}
console.log('attaques :',dep.slice(0,60).map(e=>((e.j*H+W/2)/R).toFixed(2)+' '+nom[M[e.k]%12]+(Math.floor(M[e.k]/12)-1)).join(', '));
const c=Array(12).fill(0);T.forEach(v=>v.forEach((a,k)=>c[M[k]%12]+=a));const s=Math.max(...c);console.log('notes :',c.map((v,i)=>[nom[i],v/s]).sort((a,b)=>b[1]-a[1]).map(([a,v])=>a+' '+v.toFixed(2)).join(' '));
const maj=[6.35,2.23,3.48,2.33,4.38,4.09,2.52,5.19,2.39,3.66,2.29,2.88],min=[6.33,2.68,3.52,5.38,2.6,3.53,2.54,4.75,3.98,2.69,3.34,3.17];const cor=(a,b)=>{const m=q=>q.reduce((x,y)=>x+y)/12,A=m(a),B=m(b);let s=0,p=0,q=0;for(let i=0;i<12;i++){s+=(a[i]-A)*(b[i]-B);p+=(a[i]-A)**2;q+=(b[i]-B)**2}return s/Math.sqrt(p*q)};
const l=[];for(let i=0;i<12;i++){const r=c.map((_,j)=>c[(j+i)%12]);l.push([nom[i]+' majeur',cor(r,maj)],[nom[i]+' mineur',cor(r,min)])}console.log('tonalité :',l.sort((a,b)=>b[1]-a[1]).slice(0,3).map(([a,v])=>a+' '+v.toFixed(2)).join(', '));
const en=[];for(let t=0;t<N;t+=R/4){let e=0,z=Math.min(N,t+R/4);for(let i=t;i<z;i++)e+=x[i]*x[i];en.push(Math.round(10*Math.log10(e/(z-t)+1e-9)))}console.log('niveau par 0,25 s :',en.slice(0,80).join(' '));
