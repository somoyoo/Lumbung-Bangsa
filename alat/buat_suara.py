# Semua efek & musik disintesis di sini (tanpa aset orang lain). Pakai: python3 buat_suara.py
import numpy as np, wave, subprocess, os
SR=32000; rng=np.random.default_rng(7); OUT='../game/efek/'; os.makedirs(OUT,exist_ok=True)
def T(d): return np.arange(int(d*SR))/SR
def noise(d): return rng.standard_normal(int(d*SR))
def band(x,lo,hi,s=.15):
    X=np.fft.rfft(x); f=np.fft.rfftfreq(len(x),1/SR)+1e-6; lf=np.log2(f)
    g=1/(1+np.exp(-(lf-np.log2(max(lo,1)))/s))*1/(1+np.exp((lf-np.log2(hi))/s)); return np.fft.irfft(X*g,len(x))
def env(d,a,r): t=T(d); return np.minimum(1,t/max(a,1e-4))*np.exp(-np.maximum(0,t-a)/r)
def sine(f,d,ph=0):
    f=np.broadcast_to(f,(int(d*SR),)); return np.sin(2*np.pi*np.cumsum(f)/SR+ph)
def gema(x,d=1.2,w=.3):
    n=int(d*SR); ir=rng.standard_normal(n)*np.exp(-np.arange(n)/SR/(d/5)); ir=band(ir,120,4500); ir/=np.sqrt((ir**2).sum())
    N=len(x)+n; y=np.fft.irfft(np.fft.rfft(x,N)*np.fft.rfft(ir,N),N); y[:len(x)]+=0; out=w*y; out[:len(x)]+=x; return out
def loop(x,f=.6):
    n=int(f*SR); a=x[:-n].copy(); k=np.linspace(0,1,n); a[:n]=a[:n]*np.sqrt(k)+x[-n:]*np.sqrt(1-k); return a
def simpan(n,x,p=.8,q=3):
    x=np.asarray(x); x=x/max(1e-9,np.abs(x).max())*p; w='/tmp/_s.wav'
    with wave.open(w,'wb') as f: f.setnchannels(1); f.setsampwidth(2); f.setframerate(SR); f.writeframes((x*32767).astype('<i2').tobytes())
    subprocess.run(['ffmpeg','-y','-loglevel','error','-i',w,'-c:a','libvorbis','-q:a',str(q),OUT+n+'.ogg'],check=True)
def taruh(a,x,t,g=1):
    i=int(t*SR); e=min(len(a),i+len(x)); 
    if e>i: a[i:e]+=g*x[:e-i]
# langkah
for k in range(4):
    b=env(.16,.002,.022)*band(noise(.16),90+k*12,900)+.5*env(.16,.001,.012)*sine(78+6*k,.16); c=np.zeros(int(.3*SR)); taruh(c,b,0); taruh(c,env(.12,.004,.02)*band(noise(.12),500,3200),.035,.35); simpan(f'langkah_beton{k}',gema(c,.5,.12),.7)
    c=np.zeros(int(.34*SR)); taruh(c,env(.2,.01,.04)*band(noise(.2),150,1400),0); taruh(c,env(.16,.02,.03)*band(noise(.16),900,5000),.03,.5); simpan(f'langkah_tanah{k}',c,.6)
    c=np.zeros(int(.5*SR)); taruh(c,env(.3,.01,.06)*band(noise(.3),300,2600),0); 
    for j in range(7): d=.05; taruh(c,env(d,.002,.012)*sine(np.linspace(500+rng.random()*900,1300+rng.random()*900,int(d*SR)),d),.05+rng.random()*.3,.35)
    simpan(f'langkah_air{k}',gema(c,.8,.2),.7)
    b=env(.2,.001,.03)*band(noise(.2),60,600)+.9*env(.2,.001,.02)*sine(62,.2); simpan(f'bot{k}',gema(b,.9,.3),.9)
# hujan
d=8.6; h=band(noise(d),900,9000)*.5+band(noise(d),200,900)*.35
for _ in range(900):
    taruh(h,env(.03,.0008,.006)*band(noise(.03),1500,7000),rng.random()*(d-.1),.5+rng.random()*1.6)
simpan('hujan',loop(h),.6); g=band(h,180,2200)
for _ in range(700): taruh(g,env(.05,.0008,.012)*sine(700+rng.random()*900,.05),rng.random()*(d-.1),.10+.2*rng.random())
simpan('hujan_seng',loop(g),.6)
# jangkrik, angin, ombak
d=8.6;t=T(d); j=np.zeros(len(t))
for f,r,p in [(4100,2.1,0),(4550,1.7,.4),(3800,2.6,.7)]: j+=sine(f,d)*(.5+.5*np.sign(np.sin(2*np.pi*28*t)))*np.clip(np.sin(2*np.pi*r*t/2+p*6),0,1)**2
simpan('jangkrik',loop(band(j,2500,7000)+.12*band(noise(d),100,700)),.35)
w=band(noise(d),80,520)*(1+.6*np.sin(2*np.pi*t/4.0)); simpan('angin',loop(w),.5)
d=12.6;t=T(d); o=band(noise(d),120,1600)*(.25+np.clip(np.sin(2*np.pi*t/6),0,1)**2)+.3*band(noise(d),40,160); simpan('ombak',loop(o),.55)
# pintu, ketukan, jebol, geser besi
for n,f in [('ketuk',170)]:
    c=np.zeros(int(2.6*SR))
    for i in range(3): taruh(c,env(.25,.001,.035)*(sine(f,.25)+.6*sine(f*2.3,.25)+.5*band(noise(.25),200,1800)),.1+i*.75)
    simpan(n,gema(c,.7,.25),.95)
c=env(1.2,.001,.10)*band(noise(1.2),60,3500)+env(1.2,.001,.16)*sine(np.linspace(95,45,int(1.2*SR)),1.2)*1.6
for i in range(22): taruh(c,env(.08,.001,.014)*band(noise(.08),600,6000),.03+rng.random()*.7,.6*rng.random())
simpan('jebol',gema(c,1.2,.35),1)
d=1.1; f=180+90*np.cumsum(rng.standard_normal(int(d*SR)))/SR**.5/3; x=np.sign(sine(np.clip(f,90,420),d))*(.3+.7*np.abs(band(noise(d),2,14))*8).clip(0,1.4)*np.hanning(int(d*SR)); simpan('derit',gema(band(x,250,3500),.8,.3),.5)
d=2.6; x=band(noise(d),100,2600)*(.6+.4*np.sign(np.sin(2*np.pi*17*T(d))))*np.minimum(1,T(d)/.2); x+=.5*sum(sine(f,d) for f in(213,331,467))*.3*(.5+.5*np.sin(2*np.pi*17*T(d))); x[-int(.05*SR):]*=np.linspace(1,0,int(.05*SR)); x=np.concatenate([x,env(.5,.001,.08)*band(noise(.5),60,1500)*2]); simpan('pintu_besi',gema(x,1.8,.4),.9)
# jantung, tinnitus
c=np.zeros(int(1.0*SR)); 
for t0,g in((0,1),(.24,.7)): taruh(c,env(.22,.012,.045)*sine(np.linspace(70,42,int(.22*SR)),.22),t0,g)
simpan('jantung',c,.95)
d=4; simpan('denging',(sine(3900,d)+.4*sine(5230,d))*np.exp(-T(d)/1.5)+.3*band(noise(d),40,200)*np.exp(-T(d)/2),.5)
# HP
c=np.zeros(int(2.0*SR))
for r in range(2):
    for i,f in enumerate((1318,1046,1318,1568)): taruh(c,env(.14,.003,.07)*(sine(f,.14)+.4*np.sign(sine(f*2,.14))*.3),r*.9+i*.12)
simpan('dering',gema(band(c,700,6000),.7,.2),.9)
simpan('kirim',np.concatenate([env(.09,.002,.05)*sine(880,.09),env(.3,.002,.09)*sine(1320,.3)]),.5)
simpan('getar',np.tile(np.concatenate([band(noise(.35),80,300)*np.sign(np.sin(2*np.pi*150*T(.35))),np.zeros(int(.15*SR))]),2),.5)
# siulan Sangkala: nada karangan sendiri, tangga minor, pelan
nad=[(69,.55),(72,.35),(71,.35),(69,.55),(64,.9),(0,.2),(65,.45),(69,.45),(68,.9),(64,1.1)]; seg=[]
ph=0
for m,du in nad:
    n=int(du*SR); t=np.arange(n)/SR
    if m==0: seg.append(np.zeros(n)); continue
    f=440*2**((m+12-69)/12)*(1+.006*np.sin(2*np.pi*5.3*t)*np.minimum(1,t/.25))*(1-.05*np.exp(-t/.03)); p=ph+2*np.pi*np.cumsum(f)/SR; ph=p[-1]
    a=np.minimum(1,t/.04)*np.minimum(1,(t[-1]-t)/.06); seg.append(a*(np.sin(p)+.06*np.sin(2*p)+.10*band(rng.standard_normal(n),900,3500)))
simpan('siulan',gema(np.concatenate(seg),2.2,.5),.7,4)
# kamera
c=np.zeros(int(1.6*SR)); taruh(c,env(.05,.0005,.006)*band(noise(.05),1200,9000),0); taruh(c,env(.05,.0005,.008)*band(noise(.05),800,6000),.07,.8); taruh(c,env(.3,.001,.05)*band(noise(.3),200,5000),.02,.4); taruh(c,sine(np.geomspace(2500,11000,int(1.3*SR)),1.3)*np.hanning(int(1.3*SR)),.25,.05); simpan('kilat',c,.9)
# tembakan, tendangan, gergaji, truk, tong, cebur, kertas, pecah, karung
c=env(1.0,.0005,.05)*noise(1.0)+1.3*env(1.0,.001,.09)*sine(np.geomspace(160,40,int(SR)),1.0); simpan('tembak',gema(c,2.4,.45),1)
simpan('tendang',gema(env(.3,.002,.045)*(band(noise(.3),60,900)+sine(70,.3)),.5,.2),.9)
d=3.2;t=T(d); s=band(noise(d),900,6500)*np.abs(np.sin(2*np.pi*.95*t))**.7*(.6+.4*np.sign(np.sin(2*np.pi*70*t))); s+=.25*sine(1750+120*np.sin(2*np.pi*.95*t),d)*np.abs(np.sin(2*np.pi*.95*t)); simpan('gergaji',gema(s,1.2,.3),.6)
d=5.6;t=T(d); tr=sum(np.sin(2*np.pi*f*t+rng.random()*6)/(i+1) for i,f in enumerate((31,62,93,124,186)))*(1+.3*np.sin(2*np.pi*15.5*t))+.5*band(noise(d),60,500); simpan('truk',loop(tr),.7)
simpan('sorot',env(.5,.001,.02)*band(noise(.5),500,5000)+.3*env(.5,.01,.2)*sine(120,.5),.6)
c=env(2.4,.004,.35)*band(noise(2.4),150,4500)
for _ in range(40): taruh(c,env(.08,.002,.02)*sine(np.linspace(300+rng.random()*500,900+rng.random()*700,int(.08*SR)),.08),.2+rng.random()*1.6,.25)
simpan('cebur',gema(c,1.0,.3),.95)
d=8.6; b=band(noise(d),40,380)+.0
for _ in range(60): du=.10+rng.random()*.15; taruh(b,env(du,.01,.05)*sine(np.linspace(220+rng.random()*200,520+rng.random()*400,int(du*SR)),du),rng.random()*(d-.5),.9*rng.random())
simpan('bawah_air',loop(b),.6)
simpan('kertas',env(.45,.05,.1)*band(noise(.45),1500,9000)*(.5+.5*rng.random(int(.45*SR))),.45)
c=np.zeros(int(1.5*SR)); taruh(c,env(.3,.0005,.03)*noise(.3),0)
for _ in range(40): taruh(c,env(.25,.0005,.05)*sine(2500+rng.random()*5000,.25),rng.random()*.7,.3*rng.random())
simpan('kaca',gema(c,.8,.2),.9)
simpan('karung',env(.5,.02,.1)*band(noise(.5),120,1600)*(.5+.5*np.abs(band(noise(.5),3,20))*9).clip(0,2),.7)
simpan('ambil',env(.22,.004,.04)*band(noise(.22),300,3000)+.3*env(.22,.002,.05)*sine(420,.22),.5)
simpan('stempel',gema(env(.25,.001,.03)*(band(noise(.25),80,1500)+sine(95,.25)),.4,.15),.8)
simpan('pena',band(noise(1.3),2000,8000)*np.clip(np.sin(2*np.pi*4.2*T(1.3)),0,1),.3)
# uap, TV, lampu, tetes, api kompor/pisau
d=6.6; simpan('uap',loop(band(noise(d),1800,9000)*(.7+.3*np.sin(2*np.pi*T(d)/3))+.5*band(noise(d),60,260)*(1+np.sin(2*np.pi*7*T(d)))),.4)
d=5.6;t=T(d); simpan('tv',loop(.5*np.sin(2*np.pi*100*t)+.25*np.sin(2*np.pi*200*t)+.12*band(noise(d),1000,7000)+.04*np.sin(2*np.pi*12400*t)),.35)
simpan('lampu',gema(env(.6,.001,.02)*band(noise(.6),300,4000)+.4*env(.6,.03,.25)*np.sign(sine(100,.6))*.5,1.2,.3),.7)
simpan('tetes',gema(env(.12,.001,.03)*sine(np.linspace(900,1700,int(.12*SR)),.12),1.6,.5),.5)
c=np.zeros(int(1.9*SR))
for i in range(3): taruh(c,env(.2,.001,.03)*(band(noise(.2),150,2500)+.6*sine(210,.2)),i*.55)
simpan('pisau',gema(c,.9,.25),.85)
# makhluk: banyak kaki + geraman
d=4.6;c=np.zeros(int(d*SR))
for i in range(64): taruh(c,env(.12,.001,.016)*band(noise(.12),120,1700),i*.07+rng.random()*.02,.5+.7*rng.random())
simpan('kaki_banyak',loop(gema(c,.9,.35)[:int(d*SR)],.3),.9)
def suara_serak(d,f0,f1,fm):
    f=np.linspace(f0,f1,int(d*SR))*(1+.05*np.cumsum(rng.standard_normal(int(d*SR)))/np.sqrt(np.arange(1,int(d*SR)+1))); s=2*((np.cumsum(f)/SR)%1)-1
    return sum(band(s,q*.85,q*1.15,.08)*g for q,g in fm)+.15*band(noise(d),800,4000)
x=suara_serak(1.8,420,210,((700,1),(1250,.8),(2700,.5)))*np.hanning(int(1.8*SR))**.5; y=suara_serak(1.8,97,60,((400,1),(900,.5)))*np.hanning(int(1.8*SR))**.5; simpan('jerit_makhluk',gema(x+1.1*y,1.6,.45),.95)
x=suara_serak(2.2,88,64,((300,1),(700,.6),(1500,.2)))*np.hanning(int(2.2*SR))*(.6+.4*np.sin(2*np.pi*19*T(2.2))); simpan('geram',gema(x,1.3,.4),.8)
# kejut & ketahuan
d=2.2;t=T(d); x=sum(sine(f*(1+.02*np.exp(-t*4)),d) for f in(311,330,466,494,659,700))*env(d,.01,.5)+1.5*env(d,.002,.25)*sine(np.geomspace(110,38,int(d*SR)),d)+.5*env(d,.002,.1)*band(noise(d),400,5000); simpan('kejut',gema(x,1.8,.35),.95)
x=env(1.4,.35,.3)*sum(sine(f,1.4) for f in(146,155,220)); simpan('curiga',gema(x,1.2,.3),.5)
x=sum(env(2.2,.004,.55)*sine(f,2.2)*g for f,g in((523,1),(784,.7),(1046,.4),(622,.5))); simpan('bukti',gema(x,1.8,.4),.55)
# musik (drone & denyut), putar ulang
def pad(d,nada,lo,hi,lfo=.11):
    t=T(d); x=np.zeros(len(t))
    for f in nada:
        for det in(-.35,0,.41): x+=2*((t*(f+det)+rng.random())%1)-1
    x=band(x,lo,hi); return x*(.75+.25*np.sin(2*np.pi*round(lfo*d)/d*t))
d=24.0; F=2.0
m=pad(d+F,(55,82.4,110),40,300)+.5*pad(d+F,(220,261.6),150,700,.05)+.5*band(noise(d+F),60,240); simpan('m_gelap',loop(m,F),.6,2)
m=pad(d+F,(49,51.9,98),35,240)+.35*pad(d+F,(369.9,392),300,900,.17); c=np.zeros(int((d+F)*SR))
for i in range(int((d+F)/2)): taruh(c,env(.5,.01,.12)*sine(np.linspace(62,45,int(.5*SR)),.5),i*2.0); taruh(c,env(.4,.01,.10)*sine(np.linspace(62,45,int(.4*SR)),.4),i*2.0+.32,.6)
simpan('m_sembunyi',loop(m/np.abs(m).max()+.9*c,F),.65,2)
b=60/148; L=round(16/(b*4))*b*4; c=np.zeros(int((L+1)*SR)); n=int(L/b)
for i in range(n*2):
    t0=i*b/2; taruh(c,env(.18,.002,.05)*np.sign(sine((55,55,65.4,55,82.4,55,65.4,58.3)[i%8],.18))*.5,t0,.7)
    if i%2==0: taruh(c,env(.3,.001,.07)*sine(np.geomspace(140,42,int(.3*SR)),.3),t0,1.5)
    if i%4==2: taruh(c,env(.2,.001,.04)*band(noise(.2),300,3000),t0,.8)
    taruh(c,env(.05,.001,.010)*band(noise(.05),4000,11000),t0,.25)
t=T(L+1); c+=.35*band(sum(np.sin(2*np.pi*f*t) for f in(466,494,698))*(.5+.5*np.sin(2*np.pi*t*2/b/4)),300,2500); c=c[:int(L*SR)]; simpan('m_kejar',c,.8,3)
def petik(f,d=2.6): t=T(d); return sum(np.sin(2*np.pi*f*k*t)*np.exp(-t*(1.2+k*.9))/k**1.3 for k in range(1,6))*np.minimum(1,t/.004)
lag=[(57,0),(64,1),(69,2),(71,3),(72,4),(71,5),(64,6),(60,7),(53,8),(60,9),(65,10),(69,11),(68,12),(64,13),(59,14),(56,15)]; d=16*.75*2; c=np.zeros(int((d+3)*SR))
for r in range(2):
    for m_,i in lag: taruh(c,petik(440*2**((m_-69)/12)),(r*16+i)*.75,.8)
    for ch,i in((45,0),(41,8),(40,12)): taruh(c,petik(440*2**((ch-69)/12),3),(r*16+i)*.75,.9)
k=int(3*SR); c[:k]+=c[-k:]; c=c[:int(d*SR)]; simpan('m_lintang',c+.05*pad(d,(110,164.8),80,400)[:len(c)],.65,3)
print(len(os.listdir(OUT)),'berkas')
