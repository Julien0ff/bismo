// Monte les sons Suno : coupes, boucle, volumes. node monter.js  (suno/*.m4a -> monte/*.wav)
const fs=require('fs'),path=require('path'),{execFileSync}=require('child_process');const R=48000,D=__dirname;fs.mkdirSync(D+'/monte',{recursive:true});
const lire=f=>{const b=execFileSync('ffmpeg',['-v','error','-i',`${D}/suno/${f}.m4a`,'-f','f32le','-ac','2','-ar','48000','-'],{maxBuffer:1e9});return new Float32Array(b.buffer.slice(b.byteOffset,b.byteOffset+b.length))};
const ecrire=(f,x)=>execFileSync('ffmpeg',['-v','error','-y','-f','f32le','-ac','2','-ar','48000','-i','-','-c:a','pcm_s16le',`${D}/monte/${f}.wav`],{input:Buffer.from(x.buffer,x.byteOffset,x.byteLength),maxBuffer:1e9});
const L=x=>x<=0?0:x>=1?1:x*x*(3-2*x),bout=(x,a,b)=>x.slice(Math.round(a*R)*2,Math.round(b*R)*2);
const fondu=(x,e,s)=>{const n=x.length/2;for(let i=0;i<n;i++){const g=L(i/R/e)*L((n-i)/R/s);x[2*i]*=g;x[2*i+1]*=g}return x};
// colle b après a, avec un croisement à puissance constante de c secondes
const coller=(a,b,c)=>{const k=Math.round(c*R),n=a.length/2,m=b.length/2,x=new Float32Array((n+m-k)*2);x.set(a.subarray(0,(n-k)*2));for(let i=0;i<k;i++)for(const v of [0,1])x[(n-k+i)*2+v]=a[(n-k+i)*2+v]*Math.cos(i/k*Math.PI/2)+b[i*2+v]*Math.sin(i/k*Math.PI/2);x.set(b.subarray(k*2),n*2);return x};
const fort=x=>{const w=.3*R|0,n=x.length/2,e=new Float64Array(n+1);let a=0,b=0,m=0;for(let i=0;i<n;i++){a+=(x[2*i]-a)*.02;b+=(x[2*i+1]-b)*.02;e[i+1]=e[i]+(x[2*i]-a)**2+(x[2*i+1]-b)**2}for(let i=w;i<=n;i+=480)m=Math.max(m,(e[i]-e[i-w])/w);return 10*Math.log10(m)};
const regler=(x,c)=>{let p=0;for(const v of x)p=Math.max(p,Math.abs(v));const k=Math.min(10**((c-fort(x))/20),.79/p);return x.map(v=>v*k)};
// l'instant exact où un accord éclate, près de t
const eclat=(x,t)=>{let m=0,o=t;const e=u=>{let s=0;const i0=Math.round(u*R);for(let i=i0;i<i0+960;i++)s+=x[2*i]**2+x[2*i+1]**2;return s};for(let u=t-.25;u<t+.25;u+=.005){const r=(e(u+.02)+e(u+.04))/(e(u-.02)+e(u-.04)+1e-3);if(r>m){m=r;o=u}}return o};
{const x=lire('demarrage'),c=eclat(x,4.15);console.log('demarrage : accord à',c.toFixed(3));ecrire('demarrage',regler(fondu(coller(bout(x,.08,1.3),bout(x,c-.06,c+3.4),.07),.01,1.9),-16))}
{const x=lire('demarrage-joueur'),c=eclat(x,5.45);console.log('joueur : accord à',c.toFixed(3));ecrire('demarrage-joueur',regler(fondu(coller(bout(x,.4,1.93),bout(x,c-.06,c+3.4),.07),.01,1.7),-16))}
ecrire('fin',regler(fondu(bout(lire('fin'),.3,9.3),.05,1.5),-17));
ecrire('extinction',regler(fondu(bout(lire('extinction'),1.05,4.7),.12,1.9),-19));
{ // boucle : on cherche deux passages qui se ressemblent, puis la fin glisse dans ce qui précède le début
const x=lire('onboarding'),h=2400,n=x.length/2/h|0,F=[];const M=[50,52,54,55,57,59,61,62,64,66,67,69,71,74,76,78];for(let j=0;j<n;j++){F.push(M.map(m=>{const w=2*Math.PI*440*2**((m-69)/12)/R,c=2*Math.cos(w);let a=0,q=0;for(let i=0;i<4800&&(j*h+i)*2<x.length;i++){const s=x[(j*h+i)*2]+c*a-q;q=a;a=s}return Math.sqrt(Math.max(0,a*a+q*q-c*a*q))}))}
const T=120;let best=[-1];for(let a=500;a<1100;a+=2)for(let b=2500;b<n-T-160;b+=1){let s=0,p=0,q=0;for(let k=-T;k<0;k+=4)for(let m=0;m<M.length;m++){const u=F[a+k][m],v=F[b+k][m];s+=u*v;p+=u*u;q+=v*v}const r=s/Math.sqrt(p*q);if(r>best[0])best=[r,a,b]}
const [r,a,b]=best;console.log(`boucle : ${(a*.05).toFixed(2)} à ${(b*.05).toFixed(2)} s, ressemblance ${r.toFixed(3)}`);const f=4*R,A=a*h,B=b*h,y=x.slice(A*2,B*2),N=B-A;for(let i=0;i<f;i++)for(const v of [0,1])y[(N-f+i)*2+v]=x[(B-f+i)*2+v]*Math.cos(i/f*Math.PI/2)+x[(A-f+i)*2+v]*Math.sin(i/f*Math.PI/2);ecrire('onboarding',regler(y,-24))}
// petits sons découpés dans les séries Suno : nom -> [fichier, début cherché, fin, fondu de fin]. Ceux qui n'y sont pas restent en synthèse (synthese.js)
{const {J}=require('./synthese.js'),P={'message-new-instant':['messages',.4,1.17,.25],'message-new-email':['messages',1.2,2.57,.5],'message-sent-instant':['messages',2.6,3.22,.25],'message-contact-in':['messages',3.27,4.37,.4],'message-contact-out':['messages',4.42,5.03,.25],'message-attention':['messages',5.05,6.02,.3],'completion-success':['systeme',.1,2,1.1],'device-removed':['appareils',1.05,2,.35],'device-added':['appareils',2.05,3.1,.5],'phone-incoming-call':['appel',.1,10.3,1.2]};
fs.mkdirSync(D+'/monte/jour',{recursive:true});for(const k in P){const [f,a,b,s]=P[k];ecrire('jour/'+k,regler(fondu(bout(lire(f),Math.max(0,a-.02),b),.008,s),J[k][0]))}console.log(Object.keys(P).length+' petits sons montés')}
