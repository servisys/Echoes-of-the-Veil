# Noise for wounds and stains, and the wet sounds. python gore_maps.py
import numpy as np,os,subprocess,tempfile,wave
from PIL import Image
D=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','')
rng=np.random.default_rng(12);N=256
def octave(c):
    g=rng.random((c,c));t=np.arange(N)/N*c;i=t.astype(int);f=t-i;f=f*f*(3-2*f);j=(i+1)%c
    a=g[i][:,i]*(1-f)+g[i][:,j]*f;b=g[j][:,i]*(1-f)+g[j][:,j]*f
    return a*(1-f[:,None])+b*f[:,None]
def fbm(c):
    v=sum(octave(c*2**k)*.55**k for k in range(5));v-=v.min();return v/v.max()
R=fbm(4);B=fbm(11)
# drops: bright at the centre, falling to zero at the rim
Y,X=np.mgrid[0:N,0:N];G=np.zeros((N,N))
for _ in range(150):
    x,y=rng.random(2)*N;r=2.2+9*rng.random()**3.2
    d=np.hypot((X-x+N/2)%N-N/2,(Y-y+N/2)%N-N/2)/r;G=np.maximum(G,np.clip(1-d,0,1))
Image.fromarray((np.dstack([R,G,B])*255).astype('uint8')).save(D+'materials/gore.webp',quality=88)
S=44100
def save(name,v,vol=.8):
    v=v/np.abs(v).max()*vol;t=tempfile.mktemp('.wav')
    with wave.open(t,'wb') as w:w.setnchannels(1);w.setsampwidth(2);w.setframerate(S);w.writeframes((v*32767).astype('<i2').tobytes())
    subprocess.run(['ffmpeg','-v','error','-y','-i',t,'-c:a','libvorbis','-q:a','4',D+'sounds/%s.ogg'%name],check=True);os.remove(t)
def band(v,lo,hi):
    f=np.fft.rfft(v);q=np.fft.rfftfreq(len(v),1/S);return np.fft.irfft(f*np.exp(-(np.maximum(0,lo-q)/(lo*.4))**2-(np.maximum(0,q-hi)/(hi*.35))**2),len(v))
def squelch(L,n,lo,hi,first=0.):
    v=np.zeros(int(L*S))
    for k in range(n):
        at=first+rng.random()**1.6*L*.62;d=.012+.035*rng.random();i=int(at*S);m=min(len(v)-i,int(d*6*S));t=np.arange(m)/S
        f0=lo+(hi-lo)*rng.random();v[i:i+m]+=np.sin(2*np.pi*(f0*t+f0*.9*t*t/d*.3))*np.exp(-t/d)*(1-np.exp(-t/.002))*(.4+.6*rng.random())
    return v
def thud(L,f,d):
    t=np.arange(int(L*S))/S;return np.sin(2*np.pi*(f*t+f*.05*(1-np.exp(-t*40))))*np.exp(-t/d)
for i in range(3):
    L=.34;t=np.arange(int(L*S))/S;cut=band(rng.standard_normal(len(t)),900,5200)*np.exp(-t/.035)*(1-np.exp(-t/.0015))
    wet=band(rng.standard_normal(len(t)),250,1300)*np.exp(-t/.075)*(.6+.4*np.sin(2*np.pi*(31+7*i)*t));save('flesh_%d'%i,cut*.7+wet*.9+squelch(L,16,180,900)*.45+thud(L,92-9*i,.06)*1.3)
for i in range(2):
    L=.62;t=np.arange(int(L*S))/S;snap=np.zeros(len(t))
    for at,a in((.0,1.),(.021,.7),(.047,.9),(.09,.4)):
        q=int(at*S);m=len(t)-q;u=t[:m];snap[q:]+=band(rng.standard_normal(m),700,3600)*np.exp(-u/.007)*a
    wet=band(rng.standard_normal(len(t)),200,1500)*np.exp(-t/.13)*(.55+.45*np.sin(2*np.pi*(23+6*i)*t));save('sever_%d'%i,snap*1.1+wet*.8+squelch(L,34,150,800,.04)*.5+thud(L,74,.09)*1.2)
for i in range(2):
    L=1.25;t=np.arange(int(L*S))/S;beat=np.maximum(0,np.sin(2*np.pi*2.4*t+.6))**2
    save('gush_%d'%i,band(rng.standard_normal(len(t)),500,2600)*np.exp(-t/.5)*(.25+beat)*.7+squelch(L,60,200,1100)*.35*np.exp(-t/.6),.55)
# The howl of the old wolf and a slow heart, for the two rites.
L=3.1;t=np.arange(int(L*S))/S
rise=1-np.exp(-t/.28);fall_=np.clip((t-2.1)/1.,0,1)
f=(210+235*rise-150*fall_**1.4)*(1+.011*np.sin(2*np.pi*5.1*t)*np.clip(t-.6,0,1))
p=2*np.pi*np.cumsum(f)/S;air=band(rng.standard_normal(len(t)),500,1600)*.35
v=(np.sin(p)+.42*np.sin(2*p+.4)+.2*np.sin(3*p)+.07*np.sin(4*p)+air)*np.clip(t/.22,0,1)*np.clip((L-t)/.7,0,1)
w=v.copy()
for d,a in((.19,.34),(.37,.24),(.61,.15),(.93,.08)):
    q=int(d*S);w[q:]+=v[:-q]*a
save('howl_0',w,.7)
L=2.6;v=np.zeros(int(L*S))
for at in(.05,.95,1.85):
    for o,a,hz in((0,1.,52),(.23,.7,61)):
        q=int((at+o)*S);b=thud(.4,hz,.085);m=min(len(b),len(v)-q);v[q:q+m]+=b[:m]*a
save('heart_0',v,.8)
# Blood thrown on the glass: six bursts that fly outward (+x), cells of 192 px.
rng=np.random.default_rng(31);C=192;R=C*2;sheet=np.zeros((C,C*6,4))
Y,X=np.mgrid[0:R,0:R]/(R/2.)-1.
def bead(at,long,wide,way):
    # Signed distance to a drop that tapers behind its flight.
    x=(X-at[0])*np.cos(way)+(Y-at[1])*np.sin(way);y=(Y-at[1])*np.cos(way)-(X-at[0])*np.sin(way)
    u=np.clip((x+long)/(2*long),0,1);return np.hypot(x-(u*2-1)*long,y)-wide*(.12+.88*u**1.6)
def join(a,b,k):
    h=np.clip(.5+.5*(b-a)/k,0,1);return b+(a-b)*h-k*h*(1-h)
for k in range(6):
    wob=sum(np.sin(X*f+rng.random()*6.3)*np.cos(Y*f*1.3+rng.random()*6.3)/f for f in(9,17,31))*.11
    d=np.full((R,R),9.)
    for _ in range(5):
        d=join(d,bead((-.42+rng.normal(0,.10),rng.normal(0,.13)),.05+.06*rng.random(),.05+.09*rng.random(),rng.normal(0,.5)),.09)
    for _ in range(46):
        way=rng.normal(0,.42);far=.10+1.15*rng.random()**1.2;w=(.008+.045*rng.random()**3)*(1.25-.6*far)
        at=(-.5+np.cos(way)*far,np.sin(way)*far)
        if max(abs(at[0]),abs(at[1]))>.86: continue
        d=join(d,bead(at,w*(1.+3.5*rng.random()),w,way),.02)
    d+=wob*np.clip(.12-np.abs(d),0,.12)/.12
    f=np.clip(-d/.012+.5,0,1);h=np.sqrt(np.clip(-d/.10,0,1))
    gy,gx=np.gradient(h);glint=np.clip((-gx*.5-gy)*9-.55,0,1)**2*.35*f
    tone=.20+.16*h;alpha=f*(.80+.16*(1-h))
    out=np.dstack([tone+glint,.004+glint*.6,.008+glint*.6])*alpha[...,None]
    small=np.dstack([out,alpha]).reshape(C,2,C,2,4).mean((1,3))
    small[...,:3]/=np.maximum(small[...,3:],1e-3);sheet[:,k*C:(k+1)*C]=np.clip(small,0,1)
Image.fromarray((sheet*255).astype('uint8'),'RGBA').save(D+'materials/lens.webp',quality=92)
