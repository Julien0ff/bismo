// Page d'écoute de tous les sons installés (ceux du paquet, pas des essais) : node ecoute-tout.js sortie.html
const fs=require('fs'),path=require('path'),{execFileSync}=require('child_process');const ecart=[.02,.12,.22,.52,.72,.97,1.28];
const G=[['Tous les jours',[['desktop-login','Démarrage'],['service-logout','Verrouiller'],['service-login','Déverrouiller'],['desktop-logout','Extinction'],['audio-volume-change','Volume'],['screen-capture','Capture d’écran'],['trash-empty','Vider la corbeille']]],
['Messages',[['message-new-instant','Message'],['message-new-email','Courriel'],['message-sent-instant','Envoyé'],['message-attention','Urgent'],['phone-incoming-call','Appel'],['alarm-clock-elapsed','Alarme'],['message-contact-in','Ami connecté'],['message-contact-out','Ami parti']]],
['Le système te parle',[['completion-success','Terminé'],['outcome-failure','Échec'],['dialog-information','Info'],['dialog-question','Question'],['dialog-warning','Attention'],['dialog-warning-auth','Mot de passe demandé'],['dialog-error','Erreur'],['dialog-error-serious','Erreur sérieuse'],['dialog-error-critical','Erreur grave'],['bell-window-system','Action impossible']]],
['Appareils et batterie',[['device-added','Clé USB branchée'],['device-removed','Clé USB retirée'],['power-plug','Secteur branché'],['power-unplug','Secteur débranché'],['battery-full','Batterie pleine'],['battery-low','Batterie critique'],['battery-caution','Batterie faible']]]];
const sons={};for(const [,l] of G)for(const [n] of l)sons[n]=execFileSync('ffmpeg',['-v','error','-i',path.join(__dirname,'../paquet/sounds/bismo/stereo',n+'.oga'),'-c:a','libmp3lame','-b:a','128k','-f','mp3','-'],{maxBuffer:1e8}).toString('base64');
const po=n=>fs.readFileSync(path.join(__dirname,'../polices/BismoSans-'+n+'.ttf')).toString('base64');
const C=[['#ff7cc2','#f0459f'],['#ffd48a','#ffac49'],['#83f7d8','#36d9ad'],['#7fcbff','#369df5'],['#bd9bff','#8653f0'],['#ff7cc2','#f0459f'],['#ffd48a','#ffac49']];
const couches=C.map(([a,b],i)=>{const w=620*(1-i*.115),x=310-w/2;return `<linearGradient id="g${i}" x2="1" y2="1"><stop stop-color="${a}"/><stop offset="1" stop-color="${b}"/></linearGradient><g class="couche" data-n="${6-i}"><rect x="${x}" y="${x}" width="${w}" height="${w}" rx="${w*.14}" fill="url(#g${i})"/></g>`}).join('');
const visage={dort:['M31 52Q42 63 53 52M77 52Q88 63 99 52','M65 87V88',10,14],calme:['M41 46V53M89 46V53','M49 82Q65 95 81 82',17,10],content:['M31 56Q42 40 53 56M77 56Q88 40 99 56','M45 77H85Q83 102 65 102Q47 102 45 77Z',11,7],souci:['M41 48V55M89 48V55','M50 94Q65 80 80 94',17,10]};
fs.writeFileSync(process.argv[2],`<!DOCTYPE html><html lang="fr"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Tous les sons de Bismo</title><style>
@font-face{font-family:B;font-weight:500;src:url(data:font/ttf;base64,${po('Medium')})}@font-face{font-family:B;font-weight:700;src:url(data:font/ttf;base64,${po('Bold')})}
*{box-sizing:border-box;margin:0}body{min-height:100vh;background:linear-gradient(#1d1836,#141026) fixed;color:#f3f1fb;font:500 17px/1.45 B,sans-serif;display:flex;justify-content:center;padding:32px 24px}
main{width:100%;max-width:1080px;display:grid;grid-template-columns:minmax(0,1fr) minmax(0,1fr);gap:48px;align-items:start}
h1{font-size:40px;line-height:1.1;letter-spacing:-.02em;margin-bottom:24px}h2{font-size:17px;margin:24px 0 10px}
.k{width:100%;max-width:420px;margin:auto;display:block;overflow:visible;padding:24px}.g{position:sticky;top:32px}.couche{transform-origin:310px 310px;transform:scale(.55);opacity:0;transition:transform .7s cubic-bezier(.3,1.35,.5,1),opacity .2s}
button{font:inherit;font-weight:700;color:inherit;border:0;cursor:pointer;min-height:48px;transition:background .15s}button:focus-visible{outline:3px solid #b7a2ff;outline-offset:3px}
.choix{display:grid;gap:8px}.choix button{text-align:left;border-radius:24px;padding:14px 20px;background:#ffffff14}.choix button:hover{background:#ffffff24}.choix button[aria-pressed=true]{background:#5b32dd}.choix span{display:block;font-weight:500;color:#cbc7e0}.choix [aria-pressed=true] span{color:#ece6ff}
.jeu{display:flex;flex-wrap:wrap;gap:8px}.jeu button{border-radius:24px;padding:0 20px;background:#ffffff1f}.jeu button:hover{background:#ffffff33}.jeu [aria-current]{background:#5b32dd!important}.jeu .p{background:#f3f1fb;color:#1d1836}.jeu .p:hover{background:#fff}#dit{min-height:1.5em;margin-top:18px;text-align:center;color:#cbc7e0}
@media(max-width:760px){main{grid-template-columns:minmax(0,1fr);gap:28px}.k{max-width:190px;padding:12px}.g{top:0;z-index:1;background:#1d1836;margin:-32px -24px 0;padding:12px 24px 8px;text-align:center}#dit{margin-top:4px!important}h1{font-size:32px}}@media(prefers-reduced-motion:reduce){.couche{transition:none;rotate:none!important}}
</style><main><div class="g"><svg class="k" viewBox="0 0 620 620" role="img" aria-label="Kubi">${couches}<g transform="translate(214 214) scale(1.477)" fill="none" stroke="#2a0f55" stroke-linecap="round" stroke-linejoin="round"><path id="yeux"/><path id="bouche"/></g></svg><p id="dit" aria-live="polite">Monte un peu le son.</p></div>
<div><h1>Tous les sons de Bismo</h1><div class="jeu"><button class="p" id="jour">Écouter une journée</button></div>${G.map(([t,l])=>`<h2>${t}</h2><div class="jeu">${l.map(([n,x])=>`<button data-s="${n}">${x}</button>`).join('')}</div>`).join('')}</div></main>
<script>const S=${JSON.stringify(sons)},T=${JSON.stringify(ecart)},V=${JSON.stringify(visage)};let ctx,src,tm=[];const buf={},$=q=>document.querySelector(q),cs=[...document.querySelectorAll('.couche')];
const face=h=>{const [y,b,a,c]=V[h];$('#yeux').setAttribute('d',y);$('#yeux').setAttribute('stroke-width',a);$('#bouche').setAttribute('d',b);$('#bouche').setAttribute('stroke-width',c);$('#bouche').setAttribute('fill',h==='content'?'#2a0f55':'none')};
const montre=(n,tor=0)=>cs.forEach(c=>{const i=+c.dataset.n,la=i<n;c.style.opacity=la?1:0;c.style.transform='rotate('+i*tor+'deg) scale('+(la?1:.55)+')'});const dit=t=>$('#dit').textContent=t;
async function lit(n){ctx=ctx||new AudioContext;await ctx.resume();return buf[n]=buf[n]||await ctx.decodeAudioData(Uint8Array.from(atob(S[n]),c=>c.charCodeAt(0)).buffer)}
async function joue(n){const b=await lit(n);if(src)try{src.stop()}catch{}src=ctx.createBufferSource();src.buffer=b;src.connect(ctx.destination);src.start()}
const apres=(f,s)=>tm.push(setTimeout(f,s*1000)),stop=()=>{tm.forEach(clearTimeout);tm=[]};

const bouton=n=>document.querySelector('[data-s="'+n+'"]'),marque=n=>{document.querySelectorAll('[aria-current]').forEach(b=>b.removeAttribute('aria-current'));if(n){bouton(n).setAttribute('aria-current','true');dit(bouton(n).textContent)}};
const mauvais=/error|failure|warning|battery-(low|caution)|attention/,part=/removed|unplug|contact-out|bell/;
async function passe(n){stop();await joue(n);marque(n);const d=buf[n].duration;apres(()=>marque(),d);
if(n==='desktop-login'){face('dort');montre(0);T.forEach((t,i)=>apres(()=>montre(i+1),t));apres(()=>{montre(7,13);face('content')},T[6]+.05);apres(()=>{montre(7,4);face('calme')},3.6)}
else if(n==='desktop-logout'){montre(7);face('dort');for(let i=6;i>=0;i--)apres(()=>montre(i),.4+(6-i)*.32)}
else if(n==='service-logout'){montre(7);face('dort')}
else if(n==='service-login'||n==='completion-success'||n==='battery-full'){montre(7,13);face('content');apres(()=>{montre(7,4);face('calme')},1.2)}
else if(mauvais.test(n)){montre(7,-5);face('souci');apres(()=>montre(7,-2),.3)}
else{montre(7,part.test(n)?-4:9);face('calme');apres(()=>montre(7,4),.35)}return d}
document.querySelectorAll('[data-s]').forEach(b=>b.onclick=()=>{suite=0;passe(b.dataset.s)});
let suite=0;$('#jour').onclick=async()=>{const moi=suite=Date.now();for(const n of ['desktop-login','message-new-instant','message-sent-instant','device-added','completion-success','dialog-question','screen-capture','message-new-email','battery-caution','power-plug','trash-empty','service-logout','service-login','desktop-logout']){if(suite!==moi)return;const d=await passe(n);await new Promise(r=>setTimeout(r,Math.max(1100,d*800)))}};
face('dort');montre(7)</script></html>`);
