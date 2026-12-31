// Page d'écoute des sons Suno montés, avec les petits sons maison : node ecoute-suno.js sortie.html
const fs=require('fs'),path=require('path'),{execFileSync}=require('child_process');const ecart={demarrage:[.02,.12,.22,.52,.72,.97,1.28],'demarrage-joueur':[.05,.17,.42,.72,.97,1.22,1.55]};
const mp3=(f,q)=>execFileSync('ffmpeg',['-v','error','-i',f,'-c:a','libmp3lame','-b:a',q,'-f','mp3','-'],{maxBuffer:1e8}).toString('base64'),sons={};
for(const n of ['demarrage','demarrage-joueur','fin','extinction','onboarding'])sons[n]=mp3(path.join(__dirname,'monte',n+'.wav'),n==='onboarding'?'96k':'160k');
for(const n of ['etape1','etape2','etape3','etape4','etape5','etape6','etape7','notification','souci'])sons[n]=mp3(path.join(__dirname,'essais/duo',n+'.wav'),'128k');
const po=n=>fs.readFileSync(path.join(__dirname,'../polices/BismoSans-'+n+'.ttf')).toString('base64');
const C=[['#ff7cc2','#f0459f'],['#ffd48a','#ffac49'],['#83f7d8','#36d9ad'],['#7fcbff','#369df5'],['#bd9bff','#8653f0'],['#ff7cc2','#f0459f'],['#ffd48a','#ffac49']];
const couches=C.map(([a,b],i)=>{const w=620*(1-i*.115),x=310-w/2;return `<linearGradient id="g${i}" x2="1" y2="1"><stop stop-color="${a}"/><stop offset="1" stop-color="${b}"/></linearGradient><g class="couche" data-n="${6-i}"><rect x="${x}" y="${x}" width="${w}" height="${w}" rx="${w*.14}" fill="url(#g${i})"/></g>`}).join('');
const visage={dort:['M31 52Q42 63 53 52M77 52Q88 63 99 52','M65 87V88',10,14],calme:['M41 46V53M89 46V53','M49 82Q65 95 81 82',17,10],content:['M31 56Q42 40 53 56M77 56Q88 40 99 56','M45 77H85Q83 102 65 102Q47 102 45 77Z',11,7],souci:['M41 48V55M89 48V55','M50 94Q65 80 80 94',17,10]};
fs.writeFileSync(process.argv[2],`<!DOCTYPE html><html lang="fr"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Les sons de Bismo, version Suno</title><style>
@font-face{font-family:B;font-weight:500;src:url(data:font/ttf;base64,${po('Medium')})}@font-face{font-family:B;font-weight:700;src:url(data:font/ttf;base64,${po('Bold')})}
*{box-sizing:border-box;margin:0}body{min-height:100vh;background:linear-gradient(#1d1836,#141026) fixed;color:#f3f1fb;font:500 17px/1.45 B,sans-serif;display:flex;justify-content:center;padding:32px 24px}
main{width:100%;max-width:1080px;display:grid;grid-template-columns:minmax(0,1fr) minmax(0,1fr);gap:48px;align-items:center}
h1{font-size:40px;line-height:1.1;letter-spacing:-.02em;margin-bottom:24px}h2{font-size:17px;margin:28px 0 10px}
.k{width:100%;max-width:460px;margin:auto;display:block;overflow:visible}.couche{transform-origin:310px 310px;transform:scale(.55);opacity:0;transition:transform .7s cubic-bezier(.3,1.35,.5,1),opacity .2s}
button{font:inherit;font-weight:700;color:inherit;border:0;cursor:pointer;min-height:48px;transition:background .15s}button:focus-visible{outline:3px solid #b7a2ff;outline-offset:3px}
.choix{display:grid;gap:8px}.choix button{text-align:left;border-radius:24px;padding:14px 20px;background:#ffffff14}.choix button:hover{background:#ffffff24}.choix button[aria-pressed=true]{background:#5b32dd}.choix span{display:block;font-weight:500;color:#cbc7e0}.choix [aria-pressed=true] span{color:#ece6ff}
.jeu{display:flex;flex-wrap:wrap;gap:8px}.jeu button{border-radius:24px;padding:0 20px;background:#ffffff1f}.jeu button:hover{background:#ffffff33}.jeu .p{background:#f3f1fb;color:#1d1836}.jeu .p:hover{background:#fff}#dit{min-height:1.5em;margin-top:18px;color:#cbc7e0}
@media(max-width:760px){main{grid-template-columns:minmax(0,1fr);gap:28px}.k{max-width:260px}h1{font-size:32px}}@media(prefers-reduced-motion:reduce){.couche{transition:none;rotate:none!important}}
</style><main><svg class="k" viewBox="0 0 620 620" role="img" aria-label="Kubi">${couches}<g transform="translate(214 214) scale(1.477)" fill="none" stroke="#2a0f55" stroke-linecap="round" stroke-linejoin="round"><path id="yeux"/><path id="bouche"/></g></svg>
<div><h1>Tes sons, montés sur Kubi</h1><div class="choix">
<button data-d="demarrage">1. Démarrage<span>Cloches de verre et grand accord, 4,6 s</span></button>
<button data-d="demarrage-joueur">2. Démarrage joueur<span>Notes de console et petite voix, 4,9 s</span></button></div>
<h2>Le parcours d’installation</h2><div class="jeu"><button id="mus" aria-pressed="false">Lancer la musique</button><button data-j="etape">Étape suivante</button><button data-j="fin">Fin de l’installation</button></div>
<h2>Au quotidien</h2><div class="jeu"><button data-j="notification">Notification</button><button data-j="souci">Erreur</button><button data-j="extinction">Extinction</button></div><p id="dit" aria-live="polite">Monte un peu le son, puis compare le 1 et le 2.</p></div></main>
<script>const S=${JSON.stringify(sons)},T=${JSON.stringify(ecart)},V=${JSON.stringify(visage)};let etape=0,ctx,src,mus,vol,tm=[];const buf={},$=q=>document.querySelector(q),cs=[...document.querySelectorAll('.couche')];
const face=h=>{const [y,b,a,c]=V[h];$('#yeux').setAttribute('d',y);$('#yeux').setAttribute('stroke-width',a);$('#bouche').setAttribute('d',b);$('#bouche').setAttribute('stroke-width',c);$('#bouche').setAttribute('fill',h==='content'?'#2a0f55':'none')};
const montre=(n,tor=0)=>cs.forEach(c=>{const i=+c.dataset.n,la=i<n;c.style.opacity=la?1:0;c.style.transform='rotate('+i*tor+'deg) scale('+(la?1:.55)+')'});const dit=t=>$('#dit').textContent=t;
async function lit(n){ctx=ctx||new AudioContext;await ctx.resume();return buf[n]=buf[n]||await ctx.decodeAudioData(Uint8Array.from(atob(S[n]),c=>c.charCodeAt(0)).buffer)}
async function joue(n){const b=await lit(n);if(src)try{src.stop()}catch{}src=ctx.createBufferSource();src.buffer=b;src.connect(ctx.destination);src.start()}
const coupe=()=>{if(!mus)return;vol.gain.setTargetAtTime(0,ctx.currentTime,.35);mus.stop(ctx.currentTime+2);mus=null;$('#mus').textContent='Lancer la musique'};
const apres=(f,s)=>tm.push(setTimeout(f,s*1000)),stop=()=>{tm.forEach(clearTimeout);tm=[]};
document.querySelectorAll('[data-d]').forEach(b=>b.onclick=async()=>{const d=b.dataset.d;document.querySelectorAll('[data-d]').forEach(x=>x.setAttribute('aria-pressed',x===b));stop();coupe();etape=0;dit('');await joue(d);face('dort');montre(0);T[d].forEach((t,i)=>apres(()=>montre(i+1),t));apres(()=>{montre(7,13);face('content')},T[d][6]+.05);apres(()=>{montre(7,4);face('calme')},3.6)});
$('#mus').onclick=async()=>{if(mus)return coupe();const b=await lit('onboarding');vol=ctx.createGain();vol.gain.value=0;vol.gain.setTargetAtTime(1,ctx.currentTime,.8);mus=ctx.createBufferSource();mus.buffer=b;mus.loop=true;mus.connect(vol).connect(ctx.destination);mus.start();$('#mus').textContent='Couper la musique';stop();etape=0;montre(1);face('dort');dit('Passe les étapes : chaque note ajoute une couche.')};
document.querySelectorAll('[data-j]').forEach(b=>b.onclick=async()=>{const j=b.dataset.j;stop();if(j==='etape'){if(etape>=7)etape=0;await joue('etape'+ ++etape);montre(etape);face(etape<3?'dort':'calme');return dit('Étape '+etape+' sur 7.'+(etape===7?' Lance la fin.':''))}
etape=0;dit('');if(j==='fin'||j==='extinction')coupe();await joue(j);
if(j==='fin'){montre(7,4);face('calme');apres(()=>{montre(7,13);face('content')},3.3)}
else if(j==='extinction'){montre(7);face('dort');for(let i=6;i>=0;i--)apres(()=>montre(i),.5+(6-i)*.38)}
else{montre(7,j==='souci'?-4:9);face(j==='souci'?'souci':'calme');if(j!=='souci')apres(()=>montre(7,4),.35)}});
face('dort');montre(7)</script></html>`);
