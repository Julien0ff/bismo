// Tout est une fonction du temps : draw(t) dessine l'image exacte de l'instant t.
const $=s=>document.querySelector(s),$$=s=>[...document.querySelectorAll(s)];
const cl=(v,a=0,b=1)=>Math.min(b,Math.max(a,v)),mx=(a,b,t)=>a+(b-a)*t,pr=(t,a,d)=>cl((t-a)/d);
const out=t=>1-(1-t)**4,io=t=>t<.5?8*t**4:1-((-2*t+2)**4)/2,back=t=>t<=0?0:t>=1?1:1+2.4*(t-1)**3+1.4*(t-1)**2;
const el=t=>t<=0?0:t>=1?1:1-Math.exp(-6.5*t)*Math.cos(t*13);
const bi=t=>{let i=0;while(i<B.length-1&&B[i+1]<=t+.001)i++;return i},near=t=>B.reduce((a,b)=>Math.abs(b-t)<Math.abs(a-t)?b:a),nb=(t,n)=>B[cl(B.indexOf(near(t))+n,0,B.length-1)];
const beat=t=>{const d=t-B[bi(t)];return d<0?0:Math.exp(-9*d)};
let R=1;const rnd=s=>{const x=Math.sin(s*127.1+3.7)*43758.5453;return x-Math.floor(x)};
const st=(e,o)=>{for(const k in o)e.style[k]=o[k]};
const X1=16.286,TR=near(20.466),C2=40.886;
const O=[TR,near(25.57),near(30.67),near(35.78),near(40.89),near(46.33),near(50.78)],ZO=near(56.9),FI=near(61.14),END=66.87;
/* ---------- fenêtres grises ---------- */
const W=[];const add=(t,x,y,w,txt,btn=['OK'],o={})=>W.push({t,x,y,w,txt,btn,...o});
add(B[3],150,110,470,'Redémarrage dans 5 minutes',['Plus tard','Plus tard aussi'],{fin:7.4});
add(B[6],1240,150,500,'Créez un compte pour continuer',['Continuer'],{fin:7.4});
add(B[9],150,760,520,'Votre mot de passe doit contenir un hiéroglyphe',['OK'],{fin:7.4});
const G4=near(11.18),g=B.indexOf(G4);
const T4=['Redémarrage dans 4 minutes','Essai gratuit terminé','Vos fichiers ont été déplacés','Votre avis nous intéresse','Voulez-vous vraiment fermer ?','Vraiment vraiment ?','Imprimante introuvable','Une erreur est survenue : Erreur','Mise à jour 4 sur 214','Abonnez-vous pour cliquer sur OK','Activez les notifications','Kubi a rencontré un problème','Mise à jour 5 sur 214','Votre essai de l’essai est terminé','Redémarrage dans 3 minutes','Nouveau : encore des pubs'];
const P4=[[120,90],[1330,120],[170,730],[1290,720],[720,60],[830,130],[90,410],[1390,430],[620,790],[420,250],[1120,560],[330,600],[1010,240],[520,460],[960,700],[700,330]];
for(let i=0;i<8;i++)add(B[g+i],...P4[i],430,T4[i],[['OK','Annuler'],['OK'],['Non','Non']][i%3]);
{let k=8;for(let i=8;i<13&&k<16;i++){for(const h of[0,.5]){if(k<16)add(mx(B[g+i],B[g+i+1],h),...P4[k],430,T4[k],['OK']);k++}}
for(let j=0;j<18;j++)add(mx(B[g+11],B[g+13]+.1,j/18),mx(-60,1480,rnd(j+2)),mx(-40,860,rnd(j+40)),430,T4[j%16],['OK']);
add(B[g+13]+.12,610,360,700,'Kubi ne répond pas',['Attendre','Attendre encore'],{gros:1})}
const win=(w,i)=>`<div class="w${w.gros?' gros':''}" id="w${i}" style="left:${w.x}px;top:${w.y}px;width:${w.w}px"><i><u></u></i><p>${w.txt}</p><div>${w.btn.map(b=>`<b>${b}</b>`).join('')}</div></div>`;
/* ---------- contenus des couches ---------- */
const mots=(s,c='')=>`<h1 class="${c}">${s.split('|').map(l=>`<span class="l">${l.split(' ').map(m=>`<span class="m">${m}</span>`).join(' ')}</span>`).join('')}</h1>`;
const Q=['Ta langue','Ton Wi-Fi','Où l’installer','Ton prénom','Ton mot de passe','Tes goûts','Le nom du PC'];
const IC=['system-file-manager','org.kde.elisa','plasmadiscover','org.kde.gwenview','systemsettings','org.kde.kclock','internet-mail','accessories-text-editor','utilities-terminal','explore','org.kde.kweather','office-calendar','org.kde.marble','camera-web','accessories-calculator','spectacle','ark','bismo-telephone','org.kde.haruna','internet-chat','org.kde.krecorder','system-help','utilities-system-monitor','bismo-maj'];
const F=['jour','cVallee','cGeode','cTemple','cPluie','cKubi','cBrume'],FN=['fKubi','fPluie','fTemple','fGeode','fVallee','nuit'];
const crist=(id,face)=>`<div class="cr" id="${id}">${CO.map((_,i)=>`<i class="k"></i>`).join('')}${face?`<svg viewBox="0 0 130 130">${FACE[face]}</svg>`:''}</div>`;
const D=[
`${mots('Sept questions,|et c’est|chez toi.')}<div class="ec" id="acc"><img src="${IMG.accueil}"></div><div id="qs">${Q.map((q,i)=>`<div style="background:linear-gradient(100deg,${CO[(i+1)%7][0]},${CO[(i+1)%7][1]})">${q}</div>`).join('')}</div>`,
`${mots('Tu cherches,|c’est là.')}<p class="s">Une app, un fichier, un réglage,<br>un calcul.</p><div id="menu"><div class="a"></div><div class="b"></div><div class="c"></div><div class="d"></div><div class="e"></div></div>`,
`${mots('Ton téléphone,|sans compte.')}<p class="s">Tu scannes un code, c’est relié.</p><img id="pc" src="${IMG.telephone}"><div id="tel"><img src="${IMG.connect}"></div><div id="photo"><img src="${IMG.cKubi}"></div>`,
`${mots('Mise à jour|1 sur 1.')}<p class="s" id="s3a">Quand tu veux, jamais de force.</p><p class="s" id="s3b">Ça casse ? Il revient en arrière,<br>tout seul.</p>${crist('copie','content')}${crist('neuf','calme')}`,
`<div id="ic">${Array.from({length:48},(_,i)=>`<img src="${ICO(IC[(i*7+(i/8|0)*3)%24])}">`).join('')}</div>${mots('Chaque app|a sa bouille.')}<p class="s">Et celles de Flathub sont là aussi.</p>`,
`<div class="ec" id="fo">${[...F,...FN].map(f=>`<img src="${IMG[f]}">`).join('')}</div>${mots('À ton goût.')}<p class="s" id="s5">Sept fonds,<br>le jour et la nuit.</p>`,
`<h1 class="geant" id="g0">Gratuit.</h1><h1 class="geant" id="g1">Libre.</h1><h1 class="geant" id="g2">À toi.</h1>`];
$('#scene').innerHTML=`<div id="gris"></div><div id="lueur"></div><div id="rose"></div><div id="lav"></div><div id="ondes">${CO.map(([a,b])=>`<i style="border-color:${a}"></i>`).join('')}</div>
<div id="maj"><div id="pts">${Array.from({length:8},()=>'<i></i>').join('')}</div><p id="pct"></p><p id="maj2"></p></div>
${CO.map((c,i)=>`<div class="co" id="co${i}" style="background:linear-gradient(135deg,${c[0]},${c[1]})"></div><div class="d" id="d${i}">${D[i]}</div>`).join('')}
<svg id="face" viewBox="0 0 130 130">${Object.keys(FACE).map(h=>`<g id="f-${h}">${FACE[h]}</g>`).join('')}</svg>
<div id="titre">${mots('Voici Kubi.')}${mots('Il habite|dans Bismo.')}</div>
<div class="w gros" id="cookie"><i><u></u></i><p>Nous et nos 1 247 partenaires respectons votre vie privée.</p><div><b id="oui">Tout accepter</b></div></div><b id="non" class="bt">Refuser</b>
${W.map(win).join('')}
<div class="w" id="retour" style="width:470px"><i><u></u></i><p>Votre avis nous intéresse</p><div><b>Donner mon avis</b></div></div>
<svg id="cur" viewBox="0 0 24 30"><path d="M2 2V23L7.5 18L11.5 27L15.5 25.2L11.6 16.6H19Z" fill="#fff" stroke="#222" stroke-width="1.6" stroke-linejoin="round"/></svg>
<div id="fin"><img src="${IMG.logo}"><p>bismo.thefoxy.me</p></div>`;
document.querySelectorAll('.cr').forEach(c=>[...c.querySelectorAll('.k')].forEach((k,i)=>k.style.background=`linear-gradient(135deg,${CO[i][0]},${CO[i][1]})`));
const WE=W.map((_,i)=>$('#w'+i)),COE=CO.map((_,i)=>$('#co'+i)),DE=CO.map((_,i)=>$('#d'+i));
/* ---------- mots qui tombent sur les temps ---------- */
function tape(root,t,t0,pas=1){const i0=B.indexOf(near(t0));root.querySelectorAll('.m').forEach((m,i)=>{const s=B[cl(i0+i*pas,0,B.length-1)]-.03,u=pr(t,s,.34);st(m,{opacity:u>0?1:0,transform:`translateY(${(1-back(u))*46}px) scale(${mx(.72,1,back(u))}) rotate(${(1-out(u))*(i%2?5:-5)}deg)`})})}
const fade=(e,t,a,d=.3,y=24)=>{const u=out(pr(t,a,d));st(e,{opacity:u,transform:`translateY(${(1-u)*y}px)`})};
function cristal(e,t,n,tw,k,face){[...e.querySelectorAll('.k')].forEach((c,i)=>{const w=k*(1-i*.115),v=i===6?1:back(cl(n-(5-i)));st(c,{width:w+'px',height:w+'px',left:-w/2+'px',top:-w/2+'px',borderRadius:w*.14+'px',transform:`rotate(${(6-i)*tw}deg) scale(${mx(.3,1,v)})`,opacity:v>0?1:0,boxShadow:`0 0 0 ${k*.0065}px #2a0f551f`})});const s=e.querySelector('svg');if(s)st(s,{width:k*.31+'px',left:-k*.155+'px',top:-k*.155+'px'})}
/* ---------- l'image ---------- */
function draw(t){R=t;
const bt=beat(t),libre=t>=X1,G=t<X1;
// ===== acte 1
const maj=t>=near(7.4)&&t<G4;
st($('#gris'),{display:G?'':'none'});if(!G)for(const q of['#cur','#non','#cookie'])$(q).style.display='none';$('#maj').style.display=maj?'':'none';
let kx=960,ky=540,k=840,mood='calme',eye=[0,0],rot=0,fs=1;const n=[0,0,0,0,0,0,1];let tw=0;
if(G){
 if(t<B[3])mood=t<.5?'dort':'content';else if(t<near(3.9))mood=t<B[4]?'souci':t<B[6]?'calme':'souci';
 // le cookie
 const c0=near(3.9),c1=near(7.4);const cu=pr(t,c0,.2),on=t>=c0&&t<c1;st($('#cookie'),{display:on?'':'none',left:'800px',top:'330px',width:'820px',transform:`scale(${mx(.8,1,back(cu))})`});
 const J=[[1390,628],[1120,250],[1500,860],[860,900]],jt=[c0,nb(c0,4),nb(c0,6),nb(c0,8)];let a=0;while(a<3&&t>=jt[a+1])a++;const ju=a?out(pr(t,jt[a],.16)):1,p0=J[Math.max(0,a-1)],nx=mx(p0[0],J[a][0],ju),ny=mx(p0[1],J[a][1],ju)-Math.sin(ju*Math.PI)*60*(a>0);
 st($('#non'),{display:on?'':'none',left:nx+'px',top:ny+'px',transform:`scale(${back(cu)})`});
 // la souris le poursuit
 const S=[[0,980,900],[B[3]-.2,980,900],[c0,1000,840],[jt[1]-.06,1440,650],[jt[2]-.06,1170,272],[jt[3]-.06,1550,882],[c1-.5,960,930],[c1,1180,650]];let q=0;while(q<S.length-2&&t>=S[q+1][0])q++;const qu=io(pr(t,S[q][0],S[q+1][0]-S[q][0]));const mxx=mx(S[q][1],S[q+1][1],qu),myy=mx(S[q][2],S[q+1][2],qu);
 st($('#cur'),{display:t<c1?'':'none',left:mxx+'px',top:myy+'px'});
 if(on){kx=mx(960,480,out(pr(t,c0-.1,.3)));mood=a===0?'calme':a===3?'souci':'regarde';eye=[14,(myy-540)*.03]}else if(t<c0)eye=[(mxx-960)*.05,(myy-540)*.02];
 if(maj){const m=B.indexOf(c1),i=bi(t)-m,L=[96,97,98,99,99,99,99,99,99,2,2,2,2];mood=i>=9?'souci':'dort';ky=430;fs=.92;
  $('#pct').textContent=`Mise à jour 3 sur 214`;$('#maj2').textContent=i>=9?'Presque. On recommence. 2 %':`Ne pas éteindre l’ordinateur. ${L[Math.max(0,i)]} %`;
  $$('#pts i').forEach((e,j)=>{const an=j/8*6.283+t*1.9;st(e,{left:960+Math.cos(an)*250-13+'px',top:430+Math.sin(an)*250-13+'px',opacity:.25+.75*((j+t*7)%8)/8})})}
 else if(t>=G4){mood='souci';const f=pr(t,G4,4);kx+=Math.sin(t*46)*mx(0,9,f);rot=Math.sin(t*31)*mx(0,3,f);eye=[Math.sin(t*9)*8,0]}
}
W.forEach((w,i)=>{const e=WE[i],vis=t>=w.t&&(w.fin?t<w.fin:1)&&t<X1+1.5;e.style.display=vis?'':'none';if(!vis)return;const cx=w.x+w.w/2-960,cy=w.y+90-540,u=pr(t,w.t,.13);
 if(t<X1){const s=pr(t,X1-.75,.7),jx=Math.sin(t*90+i*2)*7*s,jy=Math.cos(t*83+i*5)*7*s;st(e,{transform:`translate(${jx}px,${jy}px) scale(${mx(.8,1,back(u))}) rotate(${jx*.25}deg)`,opacity:1})}
 else{const d=t-X1,l=Math.hypot(cx,cy)+60,ux=(cx||rnd(i)*80-40)/l,uy=(cy||-30)/l,v=(1900+rnd(i+9)*1500),z=out(cl(d/1.1));const r=(rnd(i+5)-.5)*900*d;st(e,{transform:`translate(${ux*(v*z+1500*d)}px,${uy*(v*z+1500*d)}px) rotate(${r}deg) scale(${1+z*1.1*rnd(i+70)})`,opacity:1})}});
st($('#lueur'),{opacity:G?pr(t,X1-1.1,1.05)**2:0,transform:`rotate(${t*60}deg)`});
// ===== explosion
const e0=t-X1;st($('#rose'),{display:libre&&t<ZO+1?'':'none'});
$$('#ondes i').forEach((o,i)=>{const u=pr(t,X1+i*.055,.95),s=out(u)*2700;st(o,{display:libre&&u<1?'':'none',width:s+'px',height:s+'px',left:960-s/2+'px',top:540-s/2+'px',borderRadius:s*.14+'px',borderWidth:Math.min(s/2,mx(130,10,u))+'px',transform:`rotate(${(i*9+u*50)}deg)`})});
const dehors=near(56.9);
if(libre){mood='content';for(let i=0;i<6;i++)n[i]=el(pr(t,X1+(5-i)*.055,.75));tw=6+3*Math.sin(t*1.7)+7*Math.exp(-2.2*e0)*Math.cos(e0*9);k=mx(700,860,el(pr(t,X1,.8)))*(1+.022*bt);
 const c=io(pr(t,nb(X1,3)-.1,.55));kx=mx(960,1400,c);k*=mx(1,.9,c);
 if(t<nb(X1,4)&&e0<.9)rot=Math.sin(e0*16)*9*(1-e0/.9)}
// titre
st($('#titre'),{display:libre&&t<TR+.35?'':'none',opacity:1-pr(t,TR-.02,.18)});const H=$$('#titre h1');tape(H[0],t,nb(X1,4));tape(H[1],t,nb(X1,7));
// ===== traversée
const ou=O.map((o,i)=>{const a=io(pr(t,o-.22,.56));return a}),fer=io(pr(t,ZO-.16,.7));
const v0=ou[0];const mini=v0*(1-fer);
if(libre&&t<ZO+.6){k=mx(k,232*(1+.05*bt),mini);kx=mx(kx,1742,mini);ky=mx(540,910,mini);rot*=1-v0}
if(t>=ZO-.2){const c=io(pr(t,FI-.15,.6));kx=mx(1742,960,fer);ky=mx(910,540,fer);kx=mx(kx,1430,c);k=mx(232,850,fer)*(1+.02*bt*(t<END-.2));tw=7+4*Math.sin(t*1.5)+(1-fer)*20}
// la fenêtre qui revient
const rT=near(58.2),rK=near(59.8);{const e=$('#retour'),vis=t>=rT-.2&&t<rK+1;e.style.display=vis?'':'none';if(vis){const u=out(pr(t,rT-.15,.5)),d=Math.max(0,t-rK-.05);st(e,{left:mx(-520,130,u)+'px',top:'430px',transform:`translate(${-1900*d}px,${-1500*d+1500*d*d}px) rotate(${-720*d}deg)`});if(t<rK){if(t>rT){mood='regarde';eye=[-16,0]}}
 const h=t-rK;if(h>-.22&&h<.5){kx+=h<0?70*io(pr(h,-.22,.2)):mx(70,-(190*Math.exp(-h*9)*Math.cos(h*12)-70*Math.exp(-h*14)),io(pr(h,0,.1)));rot=h<0?8*pr(h,-.22,.2):mx(8,-20*Math.exp(-h*7)*Math.cos(h*14),io(pr(h,0,.1)))}}}
if(t>=FI-.1&&t>END+.55&&t<END+1.05)mood='clin';
$('#lav').style.display=t>=ZO-.2?'':'none';
// couches
const wk=k*.31;COE.forEach((c,i)=>{const u=ou[i]*(1-fer),w0=mx(wk,k*(1-i*.115),i===6?1:n[i]),gp=i*13;const w=mx(w0,1920-2*gp,u),h=mx(w0,1080-2*gp,u);
 st(c,{display:libre||i===6?'':'none',width:w+'px',height:h+'px',left:mx(kx,960,u)-w/2+'px',top:mx(ky,540,u)-h/2+'px',borderRadius:mx(w0*.14,i?52:0,u)+'px',transform:`rotate(${((6-i)*tw+(i===6?rot:rot))*(1-u)}deg)`,boxShadow:`0 0 0 ${Math.max(3,k*.0065)}px #2a0f551f`});
 const su=i<6?ou[i+1]:0,on=ou[i]>.01&&su<.98&&t<ZO+.1;st(DE[i],{display:on?'':'none',opacity:1-pr(t,ZO-.2,.2)})});
if(G)COE[6].style.background='linear-gradient(135deg,#ffcf86,#ffb04f)';
// visage
const u6=ou[6]*(1-fer),fw=mx(wk,760,u6)*(G?fs*(G?.95:1):1);let fx=mx(kx,1420,u6),fy=mx(ky,560,u6);
if(G){const s=300*fs;const c=COE[6];const imp=Math.max(0,...W.filter(w=>t>=w.t).map(w=>Math.exp(-14*(t-w.t))),t>=near(3.9)?Math.exp(-14*(t-near(3.9))):0);const sx=1+.07*imp+.012*Math.sin(t*4),sy=1-.1*imp-.012*Math.sin(t*4);st(c,{width:s+'px',height:s+'px',left:kx-s/2+'px',top:ky-s/2+'px',borderRadius:s*.14+'px',transform:`rotate(${rot}deg) scale(${sx},${sy})`,display:''});c.style.visibility='';st($('#face'),{width:s+'px'});fx=kx;fy=ky;$('#face').style.transform=`translate(${kx-s/2+eye[0]}px,${ky-s/2+eye[1]}px) rotate(${rot}deg) scale(${sx},${sy})`}
else{if(u6>.5&&mood==='content'&&t<nb(O[6],3))mood='calme';st($('#face'),{width:fw+'px',transform:`translate(${fx-fw/2+eye[0]*k/850}px,${fy-fw/2+eye[1]-bt*u6*14}px) rotate(${rot*.5}deg)`})}
if(ou[3]>.99&&t>=nb(O[3],8)&&t<nb(O[3],10))mood='souci';
// clignement
const bl=(t%2.7);const ferme=mood==='calme'&&bl<.13;for(const h in FACE)$('#f-'+h).style.display=(h===mood)?'':'none';const y=$('#f-'+mood+' .yeux');if(y)y.setAttribute('transform',ferme?'translate(0 45) scale(1 .12)':'');
// ===== contenus
const L=i=>t-O[i],act=i=>DE[i].style.display!=='none',N=(i,j)=>nb(O[i],j);
if(act(0)){tape(DE[0],t,N(0,1));const u=back(pr(t,N(0,2)-.05,.45));st($('#acc'),{opacity:pr(t,N(0,2)-.05,.12),transform:`translateY(${(1-u)*160}px) scale(${mx(.8,1,u)}) rotate(${mx(9,2,u)}deg)`});
 $$('#qs div').forEach((q,i)=>{const v=back(pr(t,N(0,6+i)-.04,.3));st(q,{opacity:v>0?1:0,transform:`translateX(${(1-v)*700}px) rotate(${(i%2?1.2:-1.2)}deg)`})})}
if(act(1)){tape(DE[1],t,N(1,1));fade(DE[1].querySelector('.s'),t,N(1,5));const M=$('#menu'),u=back(pr(t,N(1,1)-.05,.45));st(M,{opacity:pr(t,N(1,1)-.05,.1),transform:`translateY(${(1-u)*300}px) scale(${mx(1.12,1.4,io(pr(t,N(1,5),.6)))*mx(.8,1,u)})`});
 const s0=N(1,6),pas=.16,nl=cl(Math.floor((t-s0)/pas)+1,0,6),res=t>=N(1,10),pop=back(pr(t,N(1,10)-.02,.3));const xs=[84,95,107,116,127,139,150];
 M.querySelector('.b').style.display=M.querySelector('.c').style.display=M.querySelector('.d').style.display=nl?'':'none';st(M.querySelector('.d'),{left:xs[nl]+'px',width:(res?0:575-xs[nl])+'px'});st(M.querySelector('.e'),{display:res?'':'none',transform:`scale(${mx(.85,1,pop)})`})}
if(act(2)){tape(DE[2],t,N(2,1));fade(DE[2].querySelector('.s'),t,N(2,4));const u=back(pr(t,N(2,1)-.05,.45)),v=back(pr(t,N(2,3)-.05,.45));st($('#pc'),{opacity:u>0?1:0,transform:`translateX(${(1-u)*900}px)`});st($('#tel'),{opacity:v>0?1:0,transform:`translateY(${(1-v)*900}px) rotate(${mx(20,5,v)}deg)`});
 const p=pr(t,N(2,7),nb(O[2],9)-N(2,7)),q=io(p),hit=Math.exp(-9*Math.max(0,t-N(2,9)))*(t>=N(2,9));st($('#photo'),{display:p>0&&t<N(2,9)+.5?'':'none',opacity:1-pr(t,N(2,9)+.05,.4),left:mx(1430,1060,q)+'px',top:mx(480,640,q)-Math.sin(q*Math.PI)*330+'px',transform:`rotate(${mx(5,-360,q)}deg) scale(${mx(1.25,.8,q)})`});if(hit)$('#pc').style.transform=`scale(${1+.035*hit}) rotate(${-1.4*hit}deg)`}
if(act(3)){tape(DE[3],t,N(3,1));const casse=N(3,8),rev=N(3,10);fade($('#s3a'),t,N(3,4));if(t>casse)$('#s3a').style.opacity=1-pr(t,casse,.15);fade($('#s3b'),t,casse+.15);
 const cr=$('#neuf'),i0=pr(t,N(3,1),N(3,7)-N(3,1))*6,d=Math.max(0,t-rev+.12),z=t>=casse&&t<rev;cristal(cr,t,i0,z?6+Math.sin(t*70)*2.4:6,640);st(cr,{left:1330+(z?Math.sin(t*95)*12:0)+'px',top:510+1900*d*d+'px',transform:`rotate(${z?-7:0}deg) rotate(${-90*d}deg)`,filter:t>=casse?'grayscale(1) brightness(.92)':'',display:d<1?'':'none'});const cs=cr.querySelector('svg');cs.innerHTML=FACE[t>=casse?'souci':'calme'];
 const cp=$('#copie'),r=back(pr(t,rev-.1,.5));cristal(cp,t,6,6+(1-r)*8,640);st(cp,{left:mx(2300,1330,r)+'px',top:'510px',transform:`rotate(${(1-r)*90}deg) scale(${1+.03*bt})`,display:r>0?'':'none'})}
if(act(4)){tape(DE[4],t,N(4,1));fade(DE[4].querySelector('.s'),t,N(4,5));$('#ic').style.transform=`rotate(-9deg) translate(${-L(4)*46}px,${-L(4)*18}px)`;$$('#ic img').forEach((e,i)=>{const x=i%8,y=i/8|0,u=back(pr(t,O[4]+.12+(x+y)*.045,.4)),w=bi(t)%4===(x+y)%4?bt:0;e.style.transform=`scale(${u*(1+.2*w)}) rotate(${w*(x%2?9:-9)}deg)`})}
if(act(5)){tape(DE[5],t,N(5,1));fade($('#s5'),t,N(5,3));const u=back(pr(t,O[5]+.05,.45)),a=cl(bi(t+.02)-B.indexOf(O[5])-1,0,12);st($('#fo'),{opacity:pr(t,O[5]+.05,.1),transform:`scale(${mx(.8,1,u)*(1+.018*bt)}) rotate(${-1.5}deg)`});$$('#fo img').forEach((e,i)=>e.style.display=i===a?'':'none')}
if(act(6))[0,1,2].forEach(i=>{const s=N(6,[2,7,12][i]),e=N(6,[7,12,99][i]),u=el(pr(t,s-.03,.7));st($('#g'+i),{display:t>=s-.03&&(i===2||t<e-.03)?'':'none',transform:`scale(${mx(.5,1,u)}) rotate(${mx(-9,-3,u)}deg)`})});
// ===== fin
const f=$('#fin');f.style.display=t>=FI-.1?'':'none';if(t>=FI-.1){const u=back(pr(t,nb(FI,1)-.05,.5)),v=out(pr(t,nb(FI,5),.35));st(f.querySelector('img'),{opacity:u>0?1:0,transform:`translateX(${(1-u)*-500}px)`});st(f.querySelector('p'),{opacity:v,transform:`translateY(${(1-v)*30}px)`})}
}
window.pret=Promise.all([document.fonts.ready,...['500','700'].map(w=>document.fonts.load(w+' 40px B')),...[...document.images].map(i=>i.decode().catch(e=>console.error('image',i.src)))]).then(()=>{draw(0);return true});
