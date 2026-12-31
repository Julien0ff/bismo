// La traversée du cristal : on fait défiler, la couche du dessus de Kubi s'ouvre et devient la page.
// Sans JavaScript, avec les animations réduites ou sur un écran trop bas, les couches restent simplement empilées.
{
const racine=document.documentElement,main=document.querySelector('main'),debut=document.querySelector('.debut');
const C=[...document.querySelectorAll('.couche')],B=[...document.querySelectorAll('.bord')],D=C.map(c=>c.querySelector('.dedans')),V=document.querySelector('.visage-flottant'),N=C.length;
const calme=matchMedia('(prefers-reduced-motion: reduce)'),PAS=1.15,OUVRE=.62; // PAS : hauteurs d'écran par couche ; OUVRE : part du pas passée à s'ouvrir
let W=0,H=0,bas=0,actif=false,prevu=false;
const borne=(v,a=0,b=1)=>Math.min(b,Math.max(a,v)),mele=(a,b,t)=>a+(b-a)*t,doux=t=>t<.5?4*t**3:1-((-2*t+2)**3)/2;
// rectangle arrondi tourné, en tracé pour clip-path
function trace(x,y,w,h,r,a){const c=Math.cos(a),s=Math.sin(a),p=(u,v)=>(x+u*c-v*s).toFixed(1)+' '+(y+u*s+v*c).toFixed(1),X=w/2,Y=h/2,A=`A${r.toFixed(1)} ${r.toFixed(1)} 0 0 1 `;
return`path("M${p(-X+r,-Y)}L${p(X-r,-Y)}${A}${p(X,-Y+r)}L${p(X,Y-r)}${A}${p(X-r,Y)}L${p(-X+r,Y)}${A}${p(-X,Y-r)}L${p(-X,-Y+r)}${A}${p(-X+r,-Y)}Z")`}
function dessine(){prevu=false;if(!actif)return;const p=scrollY/(H*PAS),petit=W<861,etroit=petit?4:13;
const ouv=C.map((_,i)=>doux(borne((p-i-(1-OUVRE)*.35)/OUVRE)));
// Kubi : grand au début, puis petit compagnon dans le coin
const t=ouv[0],K0=Math.min(petit?W*1.02:W*.5,(H-bas)/(petit?.94:.76)),K1=petit?100:Math.min(180,H*.21);
const k=mele(K0,K1,t),kx=mele(W/2,W-(petit?66:126),t),ky=mele(bas+K0*.63,H-(petit?66:116),t);
C.forEach((c,i)=>{const u=ouv[i],w0=k*(1-i*.115),g=i*etroit,w=mele(w0,W-2*g,u),h=mele(w0,H-2*g,u),x=mele(kx,W/2,u),y=mele(ky,H/2,u),a=mele(((N-1-i)*6+p*5*(N-1-i)/N)*Math.PI/180,0,u),r=mele(w0*.14,i?petit?30:52:0,u);
c.style.visibility=B[i].style.visibility="visible";
c.style.clipPath=trace(x,y,w,h,r,a);const m=Math.max(w,h)*(Math.cos(a)+Math.abs(Math.sin(a)));c.style.backgroundSize=`${m}px ${m}px`;c.style.backgroundPosition=`${x-m/2}px ${y-m/2}px`;const e=Math.max(3,k*.0065);B[i].style.clipPath=trace(x,y,w+2*e,h+2*e,r+e,a);
const suivant=i<N-1?ouv[i+1]:0,o=borne((u-.72)/.28)*borne(1-suivant*2.2);D[i].style.opacity=o;D[i].style.pointerEvents=o>.5?'':'none';D[i].style.transform=`translateY(${(1-borne((u-.6)/.4))*36}px)`});
// le visage suit le cœur, puis prend sa grande taille sur la dernière couche
const u=ouv[N-1],cible=D[N-1].querySelector('.coeur-visage').getBoundingClientRect(),v0=k*.31,v=mele(v0,cible.width,u),vx=mele(kx,cible.left+cible.width/2,u),vy=mele(ky,cible.top+cible.height/2,u);
V.style.transform=`translate(${vx-v/2}px,${vy-v/2}px) scale(${v/130})`;
V.classList.toggle('content',u>.5);debut.style.opacity=borne(1-ouv[0]*2.5)}
const demande=()=>{if(!prevu){prevu=true;requestAnimationFrame(dessine)}};
function regle(){const avant=actif?scrollY/(H*PAS):null;W=racine.clientWidth;H=document.querySelector('.scene').clientHeight||innerHeight;
racine.classList.add('voyage');H=document.querySelector('.scene').clientHeight;
const tient=D.every(d=>{const o=d.getBoundingClientRect().top,r=[...d.children].map(e=>e.getBoundingClientRect());return Math.min(...r.map(b=>b.top))-o>=88&&Math.max(...r.map(b=>b.bottom))-o<=H-(W<861?84:24)});
actif=!calme.matches&&tient&&H>520;racine.classList.toggle('voyage',actif);
if(actif){main.style.height=(N*PAS+1)*H+'px';bas=debut.querySelector('.info').offsetTop+debut.querySelector('.info').offsetHeight+18;if(avant!==null)scrollTo(0,avant*H*PAS);dessine()}
else{main.style.height='';for(const e of[...C,...B,...D,debut])for(const q of['clip-path','background-size','background-position','visibility','opacity','transform','pointer-events'])e.style.removeProperty(q)}}
const arret=i=>(i+1)*H*PAS+1;
function va(id,saute){const i=C.findIndex(c=>c.id===id);if(i<0||!actif)return false;scrollTo({top:arret(i),behavior:saute?'instant':'smooth'});return true}
addEventListener('scroll',demande,{passive:true});let l;addEventListener('resize',()=>{if(actif&&racine.clientWidth===W&&W<861)return;clearTimeout(l);l=setTimeout(regle,120)});calme.addEventListener('change',regle);
document.addEventListener('click',e=>{const a=e.target.closest('a[href^="#"]');if(a&&va(a.hash.slice(1))){e.preventDefault();history.pushState(null,'',a.hash)}});
addEventListener('popstate',()=>{if(location.hash)va(location.hash.slice(1),true)});
// au clavier, la couche qui contient le lien atteint s'ouvre
D.forEach((d,i)=>d.addEventListener('focusin',()=>{if(actif&&d.style.opacity<.9)scrollTo({top:arret(i),behavior:'instant'})}));
// Kubi regarde le pointeur
addEventListener('pointermove',e=>{if(e.pointerType==='touch'||!actif)return;const b=V.getBoundingClientRect(),x=e.clientX-b.left-b.width/2,y=e.clientY-b.top-b.height/2,d=Math.hypot(x,y)||1,q=Math.min(1,d/300);V.style.translate=`${x/d*q*b.width*.06}px ${y/d*q*b.width*.06}px`},{passive:true});
document.fonts.ready.then(()=>{regle();if(location.hash)va(location.hash.slice(1),true)});
}
