#!/usr/bin/env node
// Pilote la machine d'essai. Usage : piloter.js clic 960 1040 attends 1500 photo /chemin/a.png touche meta_l texte "abc"
const net=require('net'),fs=require('fs'),path=require('path');const D=path.join(__dirname,process.env.BISMO_DISQUE||'disque');
const s=net.connect(path.join(D,'qmp.sock'));let buf='',wait=[];const W=1920,H=1080;
s.on('error',e=>{console.error('machine injoignable :',e.message);process.exit(1)});
s.on('data',d=>{buf+=d;let i;while((i=buf.indexOf('\n'))>=0){const l=JSON.parse(buf.slice(0,i));buf=buf.slice(i+1);if('return'in l||l.error)wait.shift()(l)}});
const q=(execute,args)=>new Promise(r=>{wait.push(l=>{if(l.error)console.error(execute,l.error.desc);r(l)});s.write(JSON.stringify({execute,arguments:args})+'\n')});
const z=ms=>new Promise(r=>setTimeout(r,ms));
const pos=(x,y)=>q('input-send-event',{events:[['x',x,W],['y',y,H]].map(([axis,v,m])=>({type:'abs',data:{axis,value:Math.round(v/m*32767)}}))});
const btn=(button,down)=>q('input-send-event',{events:[{type:'btn',data:{button,down}}]});
const key=k=>q('send-key',{keys:k.split('+').map(data=>({type:'qcode',data}))});
const azerty={a:'q',q:'a',z:'w',w:'z',m:'semicolon',' ':'spc','-':'6','_':'8','/':'shift+dot','.':'shift+comma',';':'comma',':':'dot',',':'m','|':'alt_r+6','~':'alt_r+2','"':'3',"'":'4','(':'5',')':'minus','=':'equal','&':'1','>':'shift+less','<':'less','!':'slash','$':'bracket_right','*':'backslash','+':'shift+equal','é':'2','\n':'ret'};
(async()=>{await q('qmp_capabilities');const a=process.argv.slice(2);while(a.length){const c=a.shift();
if(c==='clic'||c==='droit'){await pos(+a.shift(),+a.shift());await z(150);const b=c==='clic'?'left':'right';await btn(b,true);await z(60);await btn(b,false)}
else if(c==='survol')await pos(+a.shift(),+a.shift());
else if(c==='attends')await z(+a.shift());
else if(c==='touche')await key(a.shift());
else if(c==='texte')for(const l of a.shift()){await key(azerty[l]??(l>='0'&&l<='9'||l!==l.toLowerCase()?'shift+'+(azerty[l.toLowerCase()]??l.toLowerCase()):l));await z(50)} // clavier français
else if(c==='photo'){const f=a.shift();await q('screendump',{filename:'/vm/ecran.png',format:'png'});await z(200);fs.copyFileSync(path.join(D,'ecran.png'),f)}
else console.error('inconnu',c);await z(120)}s.end()})();
