import numpy as np, subprocess
sr=32000;L=48;N=sr*L;r=np.random.default_rng(4)
def noise(f0,f1,tilt=1.):
    F=np.fft.rfftfreq(N,1/sr);a=np.zeros(len(F));b=(F>f0)&(F<f1);a[b]=1/np.maximum(F[b],20)**tilt
    s=np.fft.irfft(a*np.exp(2j*np.pi*r.random(len(F))),N);return s/np.abs(s).max()
t=np.arange(N)/sr
def lfo(ks): # periodic so the loop is seamless
    x=sum(np.sin(2*np.pi*k*t/L+r.random()*6.28) for k in ks);x=(x-x.min())/(x.max()-x.min());return x
out=[]
low=noise(40,420,1.);mid=[noise(300,1500,.6) for _ in range(2)];hi=[noise(1500,5000,.7) for _ in range(2)]
g1=lfo([2,3,5,7]);g2=lfo([3,5,11])**2
def tone(f,ch,det):
    f=round(f*L)/L;d=round((f+det)*L)/L
    s=sum(np.sin(2*np.pi*f*h*t+h+ch)/h**1.9+np.sin(2*np.pi*d*h*t+ch*2)/h**1.9 for h in (1,2,3,4,5));return s
ch_=[(73.42,110.,174.61),(58.27,116.54,146.83),(65.41,98.,155.56),(55.,110.,138.59)]
for c in range(2):
    s=.20*low*(.5+.5*g1)+.10*mid[c]*g1**2+.05*hi[c]*g2
    for i,cs in enumerate(ch_):
        p=((t-i*12+24)%L)-24 # centred on chord start
        e=np.clip((p+3)/6,0,1)*np.clip((15-p)/6,0,1);e=e*e*(3-2*e)
        for f in cs:s=s+.022*e*tone(f,c,.35 if f<120 else .6)
    out.append(s)
x=np.stack(out,1)
# sparse far bell with long tail, wrapped around the loop
for at,f,a in ((9,220,.05),(27.5,174.61,.045),(41,146.83,.04)):
    d=np.arange(sr*9)/sr;b=sum(np.sin(2*np.pi*f*m*d)*np.exp(-d*k)*w for m,k,w in((1,.5,1),(2.01,.9,.5),(2.76,1.4,.35),(5.4,2.6,.12)))*np.minimum(d*60,1)*a
    i=(int(at*sr)+np.arange(len(b)))%N
    x[i,0]+=b;j=(i+400)%N;x[j,1]+=b*.8
x=np.tanh(x*1.3);x*=.5/np.abs(x).max()
(x*32767).astype('<i2').tofile('/tmp/art/a.raw')
subprocess.run('ffmpeg -loglevel error -y -f s16le -ar 32000 -ac 2 -i /tmp/art/a.raw -c:a libvorbis -q:a 2 /home/claude/Echoes-of-the-Veil/assets/sounds/borderlands.ogg',shell=True)
