#!/usr/bin/env node
// Filme la machine d'essai à vitesse réelle : les animations y sont ralenties, puis accélérées au montage.
// Usage : filmer.js sortie.mp4 [facteur=8] -- clic X Y pause MS touche K lancer CMD …   (pauses en temps du film)
const net=require('net'),fs=require('fs'),path=require('path'),{execFileSync,spawn}=require('child_process');const D=path.join(__dirname,'disque');
const [sortie,...r]=process.argv.slice(2);const f=r[0]==='--'?8:+r.shift();r.shift();
const T=fs.mkdtempSync(path.join(require('os').tmpdir(),'film-'));
const s=net.connect(path.join(D,'qmp.sock'));let buf='';const w=[];
s.on('data',d=>{buf+=d;let i;while((i=buf.indexOf('\n'))>=0){const l=JSON.parse(buf.slice(0,i));buf=buf.slice(i+1);if('return'in l||l.error)w.shift()(l)}});
const q=(execute,args)=>new Promise(k=>{w.push(k);s.write(JSON.stringify({execute,arguments:args})+'\n')});
const z=ms=>new Promise(k=>setTimeout(k,ms));let fin=false,avant=null;const vues=[];
const pos=(x,y)=>q('input-send-event',{events:[['x',x,1920],['y',y,1080]].map(([axis,v,m])=>({type:'abs',data:{axis,value:Math.round(v/m*32767)}}))});
const b=down=>q('input-send-event',{events:[{type:'btn',data:{button:'left',down}}]});
(async()=>{await q('qmp_capabilities');const t0=Date.now();
const camera=(async()=>{for(let n=0;!fin;n++){const t=Date.now()-t0;await q('screendump',{filename:'/vm/film.ppm',format:'ppm'});const i=fs.readFileSync(path.join(D,'film.ppm'));if(!avant||!i.equals(avant)){const o=path.join(T,n+'.ppm');fs.writeFileSync(o,i);vues.push([t,o]);avant=i}await z(Math.max(0,1000/60*f-(Date.now()-t0-t)))}})();
while(r.length){const c=r.shift();if(c==='clic'){await pos(+r.shift(),+r.shift());await z(120);await b(true);await z(60);await b(false)}else if(c==='survol')await pos(+r.shift(),+r.shift());else if(c==='pause')await z(+r.shift()*f);else if(c==='touche')await q('send-key',{keys:r.shift().split('+').map(data=>({type:'qcode',data}))});else if(c==='lancer')spawn(path.join(__dirname,'lancer.sh'),[r.shift()],{stdio:'ignore'})}
fin=true;await camera;s.end();
fs.writeFileSync(path.join(T,'l.txt'),vues.map(([t,o],i)=>`file '${o}'\nduration ${(((vues[i+1]||[Date.now()-t0])[0]-t)/1000/f).toFixed(5)}`).join('\n')+'\n');
execFileSync('ffmpeg',['-v','error','-y','-f','concat','-safe','0','-i',path.join(T,'l.txt'),'-vf','fps=60,scale=1280:-2','-c:v','libx264','-crf','20','-pix_fmt','yuv420p','-movflags','+faststart',sortie]);
console.log(vues.length+' vues, '+((Date.now()-t0)/1000/f).toFixed(1)+' s de film');fs.rmSync(T,{recursive:true});fs.rmSync(path.join(D,'film.ppm'),{force:true})})();
