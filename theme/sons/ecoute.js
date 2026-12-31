// Page d'écoute des trois directions de sons : node ecoute.js sortie.html
const fs=require('fs'),path=require('path'),{execFileSync}=require('child_process');const {ecart}=require('./synthese.js');
const E=path.join(__dirname,'essais'),sons={};for(const p of ['cristal','pal','duo'])for(const f of fs.readdirSync(path.join(E,p)))sons[p+'/'+f.slice(0,-4)]=execFileSync('ffmpeg',['-v','error','-i',path.join(E,p,f),'-b:a','128k','-f','mp3','-'],{maxBuffer:1e8}).toString('base64');
const po=n=>fs.readFileSync(path.join(__dirname,'../polices/BismoSans-'+n+'.ttf')).toString('base64');
const C=[['#ff7cc2','#f0459f'],['#ffd48a','#ffac49'],['#83f7d8','#36d9ad'],['#7fcbff','#369df5'],['#bd9bff','#8653f0'],['#ff7cc2','#f0459f'],['#ffd48a','#ffac49']];
const couches=C.map(([a,b],i)=>{const w=620*(1-i*.115),x=310-w/2;return `<linearGradient id="g${i}" x2="1" y2="1"><stop stop-color="${a}"/><stop offset="1" stop-color="${b}"/></linearGradient><g class="couche" data-n="${6-i}"><rect x="${x}" y="${x}" width="${w}" height="${w}" rx="${w*.14}" fill="url(#g${i})"/></g>`}).join('');
const visage={dort:['M31 52Q42 63 53 52M77 52Q88 63 99 52','M65 87V88',10,14],calme:['M41 46V53M89 46V53','M49 82Q65 95 81 82',17,10],content:['M31 56Q42 40 53 56M77 56Q88 40 99 56','M45 77H85Q83 102 65 102Q47 102 45 77Z',11,7],souci:['M41 48V55M89 48V55','M50 94Q65 80 80 94',17,10]};
fs.writeFileSync(process.argv[2],`<!DOCTYPE html><html lang="fr"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Les sons de Bismo</title><style>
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
<div><h1>Écoute les trois voix de Bismo</h1><div class="choix">
<button data-p="cristal" aria-pressed="false">A. Cristal<span>Verre et nappe chaude, calme et ample, façon Apple</span></button>
<button data-p="pal" aria-pressed="false">B. Kubi parle<span>Petite voix de synthèse et console rétro, façon PAL</span></button>
<button data-p="duo" aria-pressed="true">C. Les deux<span>Le cristal pour l’accord, Kubi pour le dernier mot</span></button></div>
<h2>Fais-les jouer</h2><div class="jeu"><button class="p" data-j="demarrage">Démarrage</button><button data-j="etape">Étape de l’onboarding</button><button data-j="notification">Notification</button><button data-j="souci">Erreur</button></div><p id="dit" aria-live="polite">Monte un peu le son, puis lance le démarrage.</p></div></main>
<script>const S=${JSON.stringify(sons)},T=${JSON.stringify(ecart)},V=${JSON.stringify(visage)};let p='duo',etape=0,ctx,src,tm=[];const buf={},$=q=>document.querySelector(q),cs=[...document.querySelectorAll('.couche')];
const face=h=>{const [y,b,a,c]=V[h];$('#yeux').setAttribute('d',y);$('#yeux').setAttribute('stroke-width',a);$('#bouche').setAttribute('d',b);$('#bouche').setAttribute('stroke-width',c);$('#bouche').setAttribute('fill',h==='content'?'#2a0f55':'none')};
const montre=(n,tor=0)=>cs.forEach(c=>{const i=+c.dataset.n,la=i<n;c.style.opacity=la?1:0;c.style.transform='rotate('+i*tor+'deg) scale('+(la?1:.55)+')'});const dit=t=>$('#dit').textContent=t;
async function joue(n){ctx=ctx||new AudioContext;await ctx.resume();const k=p+'/'+n;if(!buf[k])buf[k]=await ctx.decodeAudioData(Uint8Array.from(atob(S[k]),c=>c.charCodeAt(0)).buffer);if(src)try{src.stop()}catch{}src=ctx.createBufferSource();src.buffer=buf[k];src.connect(ctx.destination);src.start()}
const apres=(f,s)=>tm.push(setTimeout(f,s*1000));const stop=()=>{tm.forEach(clearTimeout);tm=[]};
async function demarre(){stop();face('dort');montre(0);await joue('demarrage');T.forEach((t,i)=>apres(()=>montre(i+1),t));apres(()=>{montre(7,13);face('content')},1.15);apres(()=>{montre(7,4);face('calme')},3.6)}
document.querySelectorAll('[data-p]').forEach(b=>b.onclick=()=>{p=b.dataset.p;etape=0;document.querySelectorAll('[data-p]').forEach(x=>x.setAttribute('aria-pressed',x===b));dit('');demarre()});
document.querySelectorAll('[data-j]').forEach(b=>b.onclick=async()=>{const j=b.dataset.j;if(j==='demarrage'){etape=0;dit('');return demarre()}stop();
if(j==='etape'){if(etape>=7){etape=0;dit('Les sept notes ensemble : c’est le son de démarrage.');return demarre()}await joue('etape'+ ++etape);montre(etape);face(etape<3?'dort':'calme');dit('Étape '+etape+' sur 7. '+(etape<7?'Clique encore.':'Encore un clic pour la fin.'));return}
etape=0;await joue(j);dit('');montre(7,j==='souci'?-4:4);face(j==='souci'?'souci':'calme');if(j==='notification'){montre(7,9);apres(()=>montre(7,4),.35)}});
face('dort');montre(7)</script></html>`);
