import numpy as np, wave, json
w=wave.open('s.wav');sr=44100;X=np.frombuffer(w.readframes(-1),np.int16).reshape(-1,2).astype(np.float64)/32768;m=X.mean(1);T=json.load(open('temps.json'))
def coup(t): # attaque la plus nette à ±70 ms
    h=64;a=int((t-.09)*sr);s=m[a:a+int(.18*sr)+512];F=np.lib.stride_tricks.sliding_window_view(s,512)[::h]*np.hanning(512);A=np.log1p(40*np.abs(np.fft.rfft(F,axis=1)));d=np.maximum(0,A[6:]-A[:-6]).sum(1);k=int(d.argmax());return (a+(k+3)*h+256)/sr,d.max()/np.median(d)
P={n:coup(T[n]) for n in (51,115,193,418)}
for n,(t,f) in P.items():print(n,round(T[n],3),round(t,3),'force',round(f,2))
c=[P[n][0]-.012 for n in(51,115,193,418)];fx=int(.018*sr)
seg=[(0,c[0]),(c[1],c[2]),(c[3],160.0)];out=None;cuts=[]
for a,b in seg:
    s=X[int(a*sr):int(b*sr)+fx].copy() if b<160 else X[int(a*sr):].copy()
    if out is None:out=s;continue
    r=np.linspace(0,1,fx)[:,None];cuts.append((len(out)-fx)/sr);out[-fx:]=out[-fx:]*np.cos(r*np.pi/2)+s[:fx]*np.sin(r*np.pi/2);out=np.vstack([out,s[fx:]])
print('raccords',cuts,'durée',len(out)/sr)
# étouffé quand Kubi est enseveli
n=len(out);t=np.arange(n)/sr;f=np.fft.rfftfreq(n,1/sr);G=1/np.sqrt(1+(f/420)**6);L=np.fft.irfft(np.fft.rfft(out,axis=0)*G[:,None],n,axis=0)
x=cuts[0];k=np.interp(t,[12.4,x-.75,x-.7,x-.02,x],[0,.93,1,1,0])[:,None];v=np.interp(t,[12.4,x-.75,x-.36,x-.02,x],[1,.95,.25,.12,1])[:,None]
out=(out*(1-k)+L*k)*v
out=np.vstack([out,np.zeros((int(.9*sr),2))]);out/=max(1,np.abs(out).max()/.97)
q=wave.open('mix.wav','wb');q.setnchannels(2);q.setsampwidth(2);q.setframerate(sr);q.writeframes((out*32767).astype(np.int16).tobytes())
b=[]
off=0
for (a,e),z in zip(seg,[0]+cuts):b+=[round(z+y-a,3) for y in T if a-.05<=y<e-.05]
b[0]=max(0,b[0]);json.dump({'t':b,'cuts':cuts,'fin':len(out)/sr},open('mix.json','w'));print(len(b),[round(y,2) for y in np.diff(b) if y<.27 or y>.37])
e=np.array([np.sqrt((out[i:i+441]**2).mean()) for i in range(0,len(out)-441,441)]);print('derniers sons',[round(i/100,2) for i in np.where(e>.02)[0][-1:]], 'dernier coup', [ (round(i/100,2),round(e[i],2)) for i in range(6560,min(len(e),6900),12)])
