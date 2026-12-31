// Fabrique les sons de Bismo, entièrement synthétisés (aucun échantillon). Usage : node synthese.js [dossier]
// Idée : une couche de Kubi = une note. Les sept notes empilées forment le son de démarrage.
const fs=require('fs'),path=require('path');const R=48000,TAU=2*Math.PI;
const midi=n=>440*2**((n-69)/12);
const NOTES=[50,57,62,66,69,73,76]; // ré la ré fa# la do# mi : un accord de ré majeur 9
let graine=7;const hasard=()=>(graine=(graine*16807)%2147483647)/2147483647;
const son=d=>({g:new Float32Array(d*R|0),d:new Float32Array(d*R|0)});
const pose=(s,t,x,v,pan=0)=>{const o=t*R|0,a=v*Math.cos((pan+1)*Math.PI/4),b=v*Math.sin((pan+1)*Math.PI/4);for(let i=0;i<x.length&&o+i<s.g.length;i++){s.g[o+i]+=x[i]*a;s.d[o+i]+=x[i]*b}};
const lisse=x=>x<=0?0:x>=1?1:x*x*(3-2*x);
// verre frappé : partiels inharmoniques, les aigus meurent les premiers
const verre=(f,d=2.2)=>{const x=new Float32Array(d*R|0);for(const [r,a,k] of [[1,1,1],[1.003,.5,1.1],[2.01,.35,2],[2.76,.22,3.4],[5.4,.1,7],[8.93,.04,12]]){if(f*r>15000)continue;const p=hasard()*TAU;for(let i=0;i<x.length;i++){const t=i/R;x[i]+=a*Math.sin(TAU*f*r*t+p)*Math.exp(-t*k*2.1)}}for(let i=0;i<x.length;i++)x[i]*=lisse(i/R/.004)*lisse((x.length-i)/R/.1)*.5;return x};
// nappe chaude : trois voix à peine désaccordées, qui s'ouvrent doucement
const nappe=(f,d,att=.5,rel=1.4)=>{const x=new Float32Array(d*R|0);for(const c of [-.0035,0,.0035]){const p=hasard()*TAU;for(let h=1;h<=9;h++){if(f*h>9000)break;for(let i=0;i<x.length;i++){const t=i/R,ouv=.25+.75*lisse(t/(att*2));x[i]+=Math.sin(TAU*f*(1+c)*h*t+p*h)/h*Math.exp(-(h-1)*(1.15-ouv*.75))}}}for(let i=0;i<x.length;i++){const t=i/R;x[i]*=lisse(t/att)*lisse((d-t)/rel)*.3}return x};
// la voix de Kubi : une petite voix de synthèse, avec de vraies voyelles
const V={ou:[320,800,2300],o:[450,900,2500],a:[750,1250,2600],e:[480,1900,2600],i:[300,2300,3100],m:[250,900,2100]};
const voix=(pts,d)=>{const x=new Float32Array(d*R|0),ph=new Float64Array(40);const en=t=>{let i=0;while(i<pts.length-2&&t>pts[i+1][0])i++;const [ta,na,va]=pts[i],[tb,nb,vb]=pts[i+1],k=lisse((t-ta)/(tb-ta));return [na+(nb-na)*k,V[va].map((q,j)=>q+(V[vb][j]-q)*k)]};
let n,F,A=[];for(let i=0;i<x.length;i++){const t=i/R;if(i%48===0){[n,F]=en(t);const f=midi(n);A=[];for(let h=1;h<40;h++){const q=f*h;if(q>6500)break;A.push((.05+[1,.55,.25].reduce((s,g,j)=>s+g/(1+((q-F[j])/(70+j*50))**2),0))/h**.35)}}
const f=midi(n+.12*Math.sin(TAU*5.6*t)*lisse(t/.25));for(let h=1;h<=A.length;h++){ph[h]+=TAU*f*h/R;x[i]+=A[h-1]*Math.sin(ph[h])}x[i]*=lisse(t/.03)*lisse((d-t)/.09)*.28}return x};
// synthé rétro : une onde carrée adoucie, comme une vieille console propre
const puce=(f,d=.5,g=0)=>{const x=new Float32Array(d*R|0);let p=0;for(let i=0;i<x.length;i++){const t=i/R;p+=TAU*f*2**(g*Math.max(0,1-t/.07)/12)/R;let y=0;for(let h=1;h<=9;h+=2)y+=Math.sin(p*h)/h*Math.exp(-(h-1)*(.12+t*1.2));x[i]=y*lisse(t/.005)*Math.exp(-t*5/d)*lisse((d-t)/.04)*.5}return x};
const grave=(f,d=1.6)=>{const x=new Float32Array(d*R|0);let p=0;for(let i=0;i<x.length;i++){const t=i/R;p+=TAU*f*(1+.6*Math.exp(-t*22))/R;x[i]=Math.sin(p)*lisse(t/.008)*Math.exp(-t*2.6)*lisse((d-t)/.1)}return x};
// réverbération : huit lignes à retard qui se mélangent
const salle=(s,mel,duree)=>{const L=[1433,1601,1867,2053,2251,2399,2617,2903],B=L.map(l=>new Float32Array(l)),bas=new Float32Array(8),K=L.map(l=>10**(-3*l/R/duree));const n=s.g.length;for(let i=0;i<n;i++){const o=B.map((b,j)=>b[i%L[j]]);let m=0;for(const v of o)m+=v;m*=.25;let g=0,d=0;for(let j=0;j<8;j++){bas[j]+=(o[j]-m-bas[j])*.45;B[j][i%L[j]]=bas[j]*K[j]+(j%2?s.d[i]:s.g[i])*.35;if(j%2)d+=o[j];else g+=o[j]}s.g[i]+=g*mel;s.d[i]+=d*mel}return s};
// même force perçue partout : on règle sur le passage le plus fort (300 ms), sans les graves que l'oreille entend peu, et jamais au-dessus de -2 dB
const fini=(s,cible)=>{const n=s.g.length,q=Math.min(.25,n/R/4);let m=0,fort=0;for(const c of [s.g,s.d])for(let i=0;i<n;i++){c[i]*=lisse((n-i)/R/q);m=Math.max(m,Math.abs(c[i]))}
const w=Math.min(.3*R|0,n);const e=new Float64Array(n+1);let a=0,b=0;for(let i=0;i<n;i++){a+=(s.g[i]-a)*.02;b+=(s.d[i]-b)*.02;e[i+1]=e[i]+(s.g[i]-a)**2+(s.d[i]-b)**2}for(let i=w;i<=n;i+=480)fort=Math.max(fort,(e[i]-e[i-w])/w);
const k=Math.min(10**(cible/20)/Math.sqrt(fort),.79/m);for(const c of [s.g,s.d])for(let i=0;i<n;i++)c[i]*=k;return s};
const wav=(f,s)=>{if(!(Math.max(...[0,1].map(j=>(j?s.d:s.g).reduce((m,v)=>Math.max(m,Math.abs(v)),0)))>.003)||s.g.some(Number.isNaN))throw Error('son vide : '+f);const n=s.g.length,b=Buffer.alloc(44+n*4);b.write('RIFF');b.writeUInt32LE(36+n*4,4);b.write('WAVEfmt ',8);b.writeUInt32LE(16,16);b.writeUInt16LE(1,20);b.writeUInt16LE(2,22);b.writeUInt32LE(R,24);b.writeUInt32LE(R*4,28);b.writeUInt16LE(4,32);b.writeUInt16LE(16,34);b.write('data',36);b.writeUInt32LE(n*4,40);for(let i=0;i<n;i++){b.writeInt16LE(Math.round(s.g[i]*32767),44+i*4);b.writeInt16LE(Math.round(s.d[i]*32767),46+i*4)}fs.writeFileSync(f,b)};
const pan=i=>(i-3)*.16;
const ecart=[0,.13,.26,.39,.52,.65,.8]; // arrivée des sept couches, reprise par l'animation
const P={
 cristal:{
  demarrage(){const s=son(5);pose(s,.8,grave(midi(38)),.5);NOTES.forEach((n,i)=>pose(s,ecart[i],verre(midi(n+12),2.8),.32,pan(i)));for(const n of [50,57,62,66,69,76])pose(s,.75,nappe(midi(n),3.6,.35,2.6),.2);return salle(s,.4,2.6)},
  etape(i){const s=son(2);pose(s,0,verre(midi(NOTES[i]+12),1.8),.5,pan(i));if(i)pose(s,.07,verre(midi(NOTES[i-1]+12),1.4),.16,-pan(i));return salle(s,.3,1.5)},
  notification(){const s=son(1.8);pose(s,0,verre(midi(81),1.4),.4,-.2);pose(s,.11,verre(midi(88),1.4),.45,.2);return salle(s,.28,1.2)},
  souci(){const s=son(1.6);pose(s,0,verre(midi(69),.9),.45);pose(s,.14,verre(midi(65),1.2),.45);return salle(s,.22,1)}},
 pal:{
  demarrage(){const s=son(3.6);NOTES.forEach((n,i)=>pose(s,ecart[i],puce(midi(n+12),.34,-5),.34,pan(i)));for(const [n,p] of [[62,-.4],[66,.4],[69,-.2],[74,.2]])pose(s,.95,puce(midi(n),1.5),.2,p);pose(s,.95,grave(midi(38),1.2),.45);pose(s,1.15,voix([[0,66,'ou'],[.16,69,'a'],[.34,74,'a'],[.5,78,'i'],[.9,76,'i']],.92),.6);return salle(s,.16,.9)},
  etape(i){const s=son(1.1);const n=NOTES[i];pose(s,0,puce(midi(n+12),.3,-7),.4,pan(i));pose(s,.08,voix([[0,n+(n<62?12:0)-3,'ou'],[.09,n+(n<62?12:0),i%2?'o':'a'],[.24,n+(n<62?12:0)+1,i%2?'i':'e']],.25),.42);return salle(s,.12,.7)},
  notification(){const s=son(1.1);pose(s,0,voix([[0,69,'ou'],[.12,74,'ou'],[.2,81,'i'],[.36,80,'i']],.38),.55);pose(s,.16,puce(midi(86),.35),.2,.3);return salle(s,.14,.7)},
  souci(){const s=son(1.3);pose(s,0,voix([[0,69,'o'],[.18,68,'o'],[.3,63,'ou'],[.6,60,'m']],.62),.6);pose(s,.05,puce(midi(56),.5),.18);return salle(s,.14,.8)}},
 duo:{
  demarrage(){const s=son(5);pose(s,.8,grave(midi(38)),.5);NOTES.forEach((n,i)=>{pose(s,ecart[i],verre(midi(n+12),2.4),.27,pan(i));pose(s,ecart[i],puce(midi(n+12),.2,-4),.08,pan(i))});for(const n of [50,57,62,66,69,76])pose(s,.75,nappe(midi(n),3.5,.35,2.5),.19);return salle(s,.34,2.2)},
  etape(i){const s=son(1.8),n=NOTES[i];pose(s,0,verre(midi(n+12),1.6),.46,pan(i));pose(s,0,puce(midi(n+12),.18,-5),.12,pan(i));return salle(s,.26,1.3)},
  notification(){const s=son(1.6);pose(s,0,verre(midi(81),1.2),.4,-.2);pose(s,.11,verre(midi(88),1.2),.42,.2);pose(s,.11,puce(midi(88),.14),.08,.2);return salle(s,.24,1.1)},
  souci(){const s=son(1.6);pose(s,0,verre(midi(69),.8),.35);pose(s,.12,verre(midi(65),1),.35);return salle(s,.2,1)}}};
// ---- les sons de tous les jours. Monter = arrive, descendre = part. Aucune voix : Foxy n'aime pas ça.
const suite=(d,l,o={})=>{const s=son(d);for(const [t,n,v=.4,q=1.1] of l)pose(s,t,verre(midi(n),q),v,((n-78)/14)*.5);if(o.puce)for(const [t,n,v=.08] of o.puce)pose(s,t,puce(midi(n),.14),v);if(o.grave)for(const [t,n,v=.4,q=.5] of o.grave)pose(s,t,grave(midi(n),q),v);if(o.nappe)for(const [t,n,q,v=.15] of o.nappe)pose(s,t,nappe(midi(n),q,.12,q*.6),v);return salle(s,o.mel??.2,o.salle??1)};
const tic=(f,d,v)=>{const x=new Float32Array(d*R|0);let y=0;for(let i=0;i<x.length;i++){const t=i/R;y+=((hasard()*2-1)-y)*Math.min(1,f/8000);x[i]=(y*.6+Math.sin(TAU*f*t)*.5)*Math.exp(-t*9/d)*lisse(t/.001)*lisse((d-t)/.01)*v}return x};
const eclats=()=>{const s=son(1.5);for(let i=0;i<16;i++){const t=.02+i*.032+hasard()*.02;pose(s,t,verre(midi([93,90,88,86,81,78,76,74][i>>1]+(hasard()<.3?12:0)),.35),.22*(1-i/22),hasard()*1.2-.6)}pose(s,.5,grave(midi(45),.4),.35);return salle(s,.18,.8)};
// nom: [force en dB, fabrique]. Pour KDE, battery-caution annonce une batterie faible et battery-low une batterie critique
const J={
 'message-new-instant':[-20,()=>suite(1.6,[[0,81,.4],[.11,88,.42]],{puce:[[.11,88]]})],
 'message-new-email':[-20,()=>suite(1.8,[[0,74,.38],[.1,81,.36],[.2,78,.4]])],
 'message-attention':[-18,()=>suite(1.8,[[0,81,.36],[.1,85,.36],[.2,88,.4]])],
 'message-sent-instant':[-23,()=>suite(1,[[0,78,.25,.5],[.05,83,.28,.6],[.1,90,.3,.7]],{mel:.14})],
 'message-contact-in':[-22,()=>suite(1.3,[[0,74],[.09,78]])],
 'message-contact-out':[-23,()=>suite(1.3,[[0,78],[.09,74]])],
 'dialog-information':[-22,()=>suite(1.4,[[0,81,.45]])],
 'dialog-question':[-21,()=>suite(1.5,[[0,78,.35],[.12,83,.4]])],
 'dialog-warning':[-20,()=>suite(1.5,[[0,78,.42,.6],[.16,78,.42,1]],{grave:[[0,54,.25],[.16,54,.25]]})],
 'dialog-warning-auth':[-21,()=>suite(1.5,[[0,69,.4,.7],[.13,76,.4,1]],{grave:[[0,50,.3]]})],
 'dialog-error':[-20,()=>suite(1.6,[[0,69,.35,.8],[.12,65,.35,1]])],
 'dialog-error-serious':[-18,()=>suite(1.8,[[0,69,.35,.7],[.13,65,.35,.8],[.26,62,.4,1.2]],{grave:[[.26,38,.5,.9]]})],
 'dialog-error-critical':[-16,()=>suite(2.2,[[0,69,.4,.5],[.16,69,.4,.5],[.32,63,.45,1.4]],{grave:[[0,45,.4],[.16,45,.4],[.32,39,.6,1.1]]})],
 'completion-success':[-20,()=>suite(1.9,[[0,74,.34],[.08,78,.34],[.16,81,.34],[.26,86,.42,1.5]])],
 'completion-partial':[-22,()=>suite(1.5,[[0,74],[.1,79]])],
 'completion-rotation':[-27,()=>suite(.7,[[0,81,.3,.3]],{mel:.08})],
 'device-added':[-20,()=>suite(1.4,[[.03,74,.36,.7],[.12,81,.42,1]],{grave:[[0,50,.45,.25]]})],
 'device-removed':[-21,()=>suite(1.4,[[0,81,.36,.7],[.1,74,.4,.9]],{grave:[[.12,43,.35,.3]]})],
 'power-plug':[-20,()=>suite(1.8,[[.05,69,.3],[.14,76,.3],[.23,81,.36,1.3]],{nappe:[[0,62,1.3],[0,69,1.3]],grave:[[0,50,.4,.3]]})],
 'power-unplug':[-22,()=>suite(1.6,[[0,81,.3,.7],[.12,69,.36,1.1]],{nappe:[[0,57,.9]]})],
 'battery-full':[-21,()=>suite(1.9,[[0,81,.32],[.09,85,.32],[.18,88,.32],[.27,93,.32,1.3]])],
 'battery-caution':[-19,()=>suite(1.9,[[0,74,.36,.7],[.2,69,.36,1]])],
 'battery-low':[-17,()=>suite(2.1,[[0,74,.4,.5],[.15,69,.4,.5],[.3,62,.45,1.2]],{grave:[[.3,38,.5,.8]]})],
 'trash-empty':[-21,eclats],
 'audio-volume-change':[-26,()=>suite(.5,[[0,81,.35,.22]],{mel:.05,puce:[[0,81,.05]]})],
 'bell-window-system':[-25,()=>suite(.7,[[0,69,.4,.3]],{mel:.1,grave:[[0,57,.3,.12]]})],
 'button-pressed':[-30,()=>{const s=son(.12);pose(s,0,tic(1900,.05,.6),1);return s}],
 'button-pressed-modifier':[-30,()=>{const s=son(.12);pose(s,0,tic(1300,.06,.6),1);return s}],
 'screen-capture':[-21,()=>{const s=son(1.1);pose(s,0,tic(2600,.05,.7),1,-.2);pose(s,.075,tic(1500,.07,.8),1,.2);pose(s,.09,verre(midi(93),.7),.22);return salle(s,.14,.7)}],
 'service-login':[-20,()=>suite(1.8,[[0,69,.32],[.07,74,.32],[.14,78,.32],[.21,85,.38,1.4]],{nappe:[[.1,62,1.3,.12]]})],
 'service-logout':[-22,()=>suite(1.7,[[0,78,.32,.8],[.09,74,.32,.8],[.18,69,.38,1.2]],{grave:[[.18,38,.3,.5]]})],
 'alarm-clock-elapsed':[-17,()=>{const l=[];for(let k=0;k<2;k++)[[0,74],[.18,78],[.36,81],[.54,85],[.9,81],[1.08,85],[1.26,88]].forEach(([t,n])=>l.push([k*2+t,n,.38,1]));return suite(4.4,l,{salle:1.3})}],
 'phone-incoming-call':[-17,()=>{const l=[];for(let k=0;k<2;k++)[[0,81],[.13,86],[.26,90],[.52,88],[.65,86],[.91,81],[1.04,83],[1.17,86]].forEach(([t,n])=>l.push([k*2+t,n,.36,.9]));return suite(4.4,l,{puce:l.map(([t,n])=>[t,n,.09]),grave:[[0,50,.35,.5],[1,45,.35,.5],[2,50,.35,.5],[3,45,.35,.5]],salle:1.1})}],
 'outcome-failure':[-20,()=>suite(1.6,[[0,74,.36,.7],[.12,70,.36,.8],[.24,67,.4,1.1]])],
};
// noms voisins : même son
const ALIAS={'theme-demo':'completion-success','message':'message-new-instant','message-highlight':'message-attention','bell':'bell-window-system','camera-shutter':'screen-capture','outcome-success':'completion-success','complete-media-burn':'completion-success','game-over-winner':'completion-success','completion-fail':'outcome-failure','complete-media-error':'outcome-failure','game-over-loser':'outcome-failure','media-insert-request':'dialog-question','complete':'completion-success','complete-download':'completion-success','window-attention':'message-new-instant','device-added-audio':'device-added','screen-unlock':'service-login','screen-lock':'service-logout'};
module.exports={J,ALIAS,ecart};
if(require.main===module){const O=process.argv[2]||path.join(__dirname,'essais');for(const p in P){fs.mkdirSync(path.join(O,p),{recursive:true});for(const k in P[p]){if(k==='etape')for(let i=0;i<7;i++)wav(path.join(O,p,`etape${i+1}.wav`),fini(P[p].etape(i),-18));else wav(path.join(O,p,k+'.wav'),fini(P[p][k](),k==='demarrage'?-16:-20))}}fs.mkdirSync(path.join(O,'jour'),{recursive:true});for(const k in J)wav(path.join(O,'jour',k+'.wav'),fini(J[k][1](),J[k][0]));console.log('sons prêts')}
