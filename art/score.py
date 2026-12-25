# The music of the game, written and played by this file alone. python score.py [track]
# One theme runs through every piece: the names calling from beyond the Veil.
import numpy as np,os,subprocess,sys,tempfile,wave
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','music','')
S=44100;rng=np.random.default_rng(3)
def hz(m):return 440.*2**((m-69)/12)
# ---------------------------------------------------------------- instruments
FORM={'viol':[(290,90,1.),(520,140,.8),(1150,350,.55),(2600,800,.30)],'a':[(680,110,1.),(1090,140,.62),(2500,220,.24),(3300,300,.12)],
 'o':[(430,90,1.),(780,120,.55),(2450,200,.10)],'u':[(320,70,1.),(650,110,.28),(2300,200,.05)],'horn':[(330,220,1.),(700,420,.5)]}
def table(f,form,tilt,top):
    # One period with the body of the instrument already in its harmonics.
    n=2048;k=np.arange(1,max(2,min(200,int(top/f)))+1);q=k*f
    g=sum(a*np.exp(-((q-c)/(w*1.6))**2) for c,w,a in FORM[form])+.10
    a=g/k**tilt/(1+(q/top)**4);p=rng.random(len(k))*2*np.pi
    x=np.arange(n)/n;t=(a[:,None]*np.sin(2*np.pi*k[:,None]*x+p[:,None])).sum(0)
    return t/np.sqrt((t**2).mean())
def env(n,att,rel,hold):
    t=np.arange(n)/S;e=np.minimum(1,t/att)**1.3;r=np.clip((t-hold)/rel,0,1);return e*(.5+.5*np.cos(np.pi*r))
def tones(m,dur,form,voices=5,cents=7.,vib=(.0045,5.2),tilt=1.,top=5200,att=.18,rel=.5,air=.02,swell=0.):
    f=hz(m);n=int((dur+rel)*S);t=np.arange(n)/S;out=np.zeros((n,2));tb=table(f,form,tilt,top);x=np.arange(len(tb)+1)/len(tb);tb=np.append(tb,tb[0])
    for v in range(voices):
        r=vib[1]*(1+.08*rng.standard_normal());depth=vib[0]*np.clip((t-.25)/.6,0,1)
        slow=np.interp(t,np.linspace(0,dur+rel,max(3,int(dur*3))),rng.standard_normal(max(3,int(dur*3)))*.0012)
        ph=np.cumsum(f*2**(cents*(rng.random()*2-1)/1200)*(1+depth*np.sin(2*np.pi*r*t+rng.random()*6.3)+slow))/S+rng.random()
        s=np.interp(ph%1,x,tb);p=.5+.38*(v/(max(1,voices-1))-.5)*2 if voices>1 else .5
        out[:,0]+=s*np.cos(p*np.pi/2);out[:,1]+=s*np.sin(p*np.pi/2)
    if air:
        b=band(rng.standard_normal(n),f*.9,min(9000,f*7));out+=(b/np.abs(b).max()*air*voices)[:,None]
    e=env(n,att,rel,dur)*(1+swell*np.sin(np.pi*np.clip(t/dur,0,1)))
    return out*e[:,None]/np.sqrt(voices)
def band(v,lo,hi):
    f=np.fft.rfft(v);q=np.fft.rfftfreq(len(v),1/S);return np.fft.irfft(f*np.exp(-(np.maximum(0,lo-q)/(lo*.4))**2-(np.maximum(0,q-hi)/(hi*.35))**2),len(v))
def strings(m,d,**k):return tones(m,d,'viol',**{'voices':6,'tilt':.95,'att':.35,'rel':.9,**k})
def cello(m,d,**k):return tones(m,d,'viol',**{'voices':2,'cents':3,'vib':(.0065,5.4),'tilt':.8,'top':4200,'att':.12,'rel':.35,'air':.035,'swell':.35,**k})
def choir(m,d,vowel='a',**k):return tones(m,d,vowel,**{'voices':7,'cents':14,'vib':(.007,4.9),'tilt':.75,'top':6000,'att':.5,'rel':1.1,'air':.05,**k})
def horn(m,d,**k):return tones(m,d,'horn',**{'voices':4,'cents':6,'vib':(.002,4.6),'tilt':1.,'top':2200,'att':.14,'rel':.4,'air':.01,'swell':.5,**k})
def flute(m,d,**k):
    n=int((d+.35)*S);t=np.arange(n)/S;f=hz(m);v=1+.006*np.clip((t-.3)/.5,0,1)*np.sin(2*np.pi*5.1*t+1)+.012*np.exp(-t/.05);p=2*np.pi*np.cumsum(f*v)/S
    s=np.sin(p)+.30*np.sin(2*p+.3)+.13*np.sin(3*p+1)+.04*np.sin(4*p);b=band(rng.standard_normal(n),f*.95,f*2.6);s+=b/np.abs(b).max()*.42*(.45+.55*np.exp(-t/.09))
    s*=env(n,.07,.3,d)*(1+.16*np.sin(2*np.pi*5.1*t+1)*np.clip((t-.3)/.5,0,1));return np.stack([s*.8,s*.62],1)
def lute(m,d=1.6,soft=.5,pan=.4):
    f=hz(m);N=int(round(S/f));n=int(d*S);b=rng.standard_normal(N);b=np.convolve(np.concatenate([b,b]),np.ones(3+int(5*soft))/(3+int(5*soft)),'same')[:N]
    pk=int(N*.19);b=b-np.roll(b,pk);out=np.zeros(n+N);out[:N]=b;prev=b;dec=.5**(1/(f*(.55+60/f)))
    for i in range(N,n,N):
        nx=(.5+.0)*(prev+np.roll(prev,1))*dec;out[i:i+N]=nx[:len(out[i:i+N])];prev=nx
    s=out[:n]*np.exp(-np.arange(n)/S/(d*.6));t=np.arange(n)/S;s+=.25*np.sin(2*np.pi*f*t)*np.exp(-t/.35);s/=np.abs(s).max()
    s*=np.clip((d-t)/.05,0,1);return np.stack([s*np.cos(pan*np.pi/2),s*np.sin(pan*np.pi/2)],1)
def drum(f0=92,f1=54,d=.9,click=.35,pan=.5,skin=.06):
    n=int(d*S);t=np.arange(n)/S;p=2*np.pi*np.cumsum(f1+(f0-f1)*np.exp(-t/skin))/S
    s=np.sin(p)*np.exp(-t/(d*.24))+.35*np.sin(1.59*p)*np.exp(-t/(d*.10))+.2*np.sin(2.14*p+1)*np.exp(-t/(d*.07))
    s+=click*band(rng.standard_normal(n),240,2600)*np.exp(-t/.016)*1.6;s*=np.clip((d-t)/.05,0,1);s=np.tanh(s*1.4)
    return np.stack([s*np.cos(pan*np.pi/2),s*np.sin(pan*np.pi/2)],1)
def hit(lo,hi,d,pan=.5):
    n=int(d*6*S);t=np.arange(n)/S;s=band(rng.standard_normal(n),lo,hi);s=s/np.abs(s).max()*np.exp(-t/d)*(1-np.exp(-t/.0012));return np.stack([s*np.cos(pan*np.pi/2),s*np.sin(pan*np.pi/2)],1)
def bell(m,d=6.,bright=.5,pan=.5):
    f=hz(m);n=int(d*S);t=np.arange(n)/S;s=np.zeros(n)
    for r,a,k in((.5,.55,1.),(1.,1.,.72),(1.19,.6,.6),(1.5,.35,.5),(2.,.55,.42),(2.51,.3*bright*2,.25),(2.67,.25*bright*2,.22),(3.01,.2*bright*2,.18),(4.1,.16*bright*2,.12),(5.4,.1*bright*2,.08)):
        for w in(-1,1):s+=a*.5*np.sin(2*np.pi*f*r*(1+w*.0006)*t+rng.random()*6)*np.exp(-t/(d*k*.32))
    s*=1-np.exp(-t/.002);s*=np.clip((d-t)/.3,0,1);return np.stack([s*np.cos(pan*np.pi/2),s*np.sin(pan*np.pi/2)],1)
# --------------------------------------------------------------------- the desk
class Piece:
    def __init__(s,bpm,beats,bars,tail=5.):
        s.b=60./bpm;s.n=beats;s.len=bars*beats*s.b;s.dry=np.zeros((int((s.len+tail)*S),2));s.wet=np.zeros_like(s.dry)
    def put(s,bar,beat,sound,vol,room=.5):
        # Nobody plays exactly on the beat.
        i=max(0,int(((bar*s.n+beat)*s.b+rng.normal(0,.006))*S));m=min(len(sound),len(s.dry)-i)
        if m>0:s.dry[i:i+m]+=sound[:m]*vol*(1-room*.6);s.wet[i:i+m]+=sound[:m]*vol*room
    def finish(s,name,size=2.6,dark=2600,level=.105,hall=1.):
        n=int(size*S);t=np.arange(n)/S;mix=s.dry.copy();L=len(mix)+n;F=1<<int(np.ceil(np.log2(L)))
        for c in(0,1):
            ir=rng.standard_normal(n)*np.exp(-t/(size*.19))*(1-np.exp(-t/.012));ir=band(ir,170,dark)
            for d,a in((.013+.004*c,.5),(.029+.003*c,.36),(.047-.005*c,.28),(.071+.006*c,.2)):ir[int(d*S)]+=a*ir.std()*24
            ir/=np.sqrt((ir**2).sum());w=np.fft.irfft(np.fft.rfft(s.wet[:,c]*.8+s.wet[:,1-c]*.2,F)*np.fft.rfft(ir,F),F)[:len(mix)];mix[:,c]+=w*hall
        for c in(0,1):
            f=np.fft.rfft(mix[:,c]);q=np.fft.rfftfreq(len(mix),1/S);mix[:,c]=np.fft.irfft(f*(1-np.exp(-(q/32)**2))*(1+.9/(1+(2300/np.maximum(q,1))**3)),len(mix))
        loud=np.sqrt((mix[:int(s.len*S)]**2).mean());mix=np.tanh(mix*level/loud*1.05)
        fade=int(1.2*S);mix[-fade:]*=np.linspace(1,0,fade)[:,None]**1.5
        os.makedirs(OUT,exist_ok=True);tmp=tempfile.mktemp('.wav')
        with wave.open(tmp,'wb') as w:w.setnchannels(2);w.setsampwidth(2);w.setframerate(S);w.writeframes((np.clip(mix,-1,1)*32000).astype('<i2').tobytes())
        subprocess.run(['ffmpeg','-v','error','-y','-i',tmp,'-c:a','libmp3lame','-b:a','96k','-ar','44100','-map_metadata','-1',OUT+name+'.mp3'],check=True);os.remove(tmp)
        print(name,round(len(mix)/S,1),'s peak',round(float(np.abs(mix).max()),2))
# The theme, eight bars of four: beat, length, step of the minor scale.
THEME=[[(0,1.5,0),(1.5,.5,4),(2,1.5,5),(3.5,.5,4)],[(0,1,2),(1,1,3),(2,2,4)],[(0,1.5,7),(1.5,.5,6),(2,1,5),(3,1,4)],[(0,1,3),(1,1,2),(2,2,1)],
 [(0,1.5,0),(1.5,.5,4),(2,1.5,5),(3.5,.5,4)],[(0,2,7),(2,1,6),(3,1,5)],[(0,1,4),(1,1,3),(2,1,2),(3,1,1)],[(0,3.6,0)]]
MINOR=[0,2,3,5,7,8,10];PHRYG=[0,1,3,5,7,8,10]
def deg(root,s,scale=MINOR):return root+scale[s%7]+12*(s//7)
CH={'i':(0,3,7),'III':(3,7,10),'VI':(8,12,15),'iv':(5,8,12),'VII':(10,14,17),'v':(7,10,14),'V':(7,11,14),'II':(1,5,8)}
PLAN=['i','III','VI','V','i','VI','iv','i']

def valle():
    # Mira's village and the woods: lute, breathing strings, flute, then a cello.
    p=Piece(63,4,28);R=50
    seq=['i','VI','III','VII']+PLAN+['i','VI','III','VII']+PLAN+['iv','VI','V','i']
    for b,c in enumerate(seq):
        ch=CH[c];pat=[0,1,2,1,3,1,2,1] if b%2 else [0,2,1,3,2,1,2,1]
        for k,i in enumerate(pat):
            if b>23 and k%2:continue
            m=R+(ch+(ch[0]+12,))[i];p.put(b,k*.5,lute(m,2.2,.7,.33+.05*(k%4)),(.50 if b<4 or b>25 else .40)*(1.15 if k==0 else .72+.1*rng.random()),.45)
        p.put(b,0,lute(R-12+ch[0]%12,3.4,.9,.5),.42,.4)
        if b>=4:
            for i,m in enumerate(ch):p.put(b,0,strings(R+m if m<9 else R+m-12,4*p.b*.98,att=.9,rel=1.4),.050+.014*(b>15),.8)
            p.put(b,0,strings(R-12+ch[0]%12,4*p.b*.98,att=.7,rel=1.2),.066,.7)
    for b in range(8):
        for at,l,d in THEME[b]:
            p.put(4+b,at,flute(deg(R+12,d),l*p.b*.96),.098,.85)
            p.put(16+b,at,cello(deg(R,d),l*p.b*.98),.155,.7)
            if b in(2,3,6,7):p.put(16+b,at,flute(deg(R+12,d+2),l*p.b*.9),.05,.9)
    for b in(0,12,24):p.put(b,0,bell(R+24,7,.3,.65),.035,.95)
    p.finish('valle',2.4,3000,.10)
def riva():
    # Valbruma, the ford and the salt pass: a slow boat song in three.
    p=Piece(84,3,40);R=45;seq=(['i','i','VII','VII','VI','VI','V','V']+['i','III','iv','VI','VII','III','V','i'])*2+['i','VI','iv','i','i','VI','V','i']
    tune=[(0,2,4),(2,1,5),(3,2,4),(5,1,2),(6,3,3),(9,3,1),(12,2,3),(14,1,4),(15,2,3),(17,1,1),(18,3,2),(21,3,-1),
          (24,2,0),(26,1,2),(27,2,4),(29,1,7),(30,2,5),(32,1,4),(33,3,5),(36,2,6),(38,1,5),(39,2,4),(41,1,2),(42,3,1),(45,3,0)]
    for b,c in enumerate(seq):
        ch=CH[c];p.put(b,0,lute(R+ch[0]%12,3,.9,.5),.50 if b<8 else .42,.4)
        for k,i in((1,1),(1.5,2),(2,1)) if b%2 else ((1,2),(2,1),(2.5,2)):p.put(b,k,lute(R+12+(ch[i]%12 if i else 0),1.8,.6,.35),(.34 if b<8 else .27)+.05*rng.random(),.5)
        if b%2==0 and b>=8:
            for m in ch:p.put(b,0,strings(R+12+m%12,6*p.b*.98,att=1.2,rel=1.6,top=3600),.05,.85)
        if b>=8 and b%4==0:p.put(b,0,choir(R+12+ch[0]%12,11.5*p.b,'u',att=2.,rel=2.),.05,.95)
    for o,ins,oct_,v in((8,flute,12,.10),(24,cello,0,.15)):
        for at,l,d in tune:
            if o*3+at<40*3:p.put(o,at,ins(deg(R+oct_+(0 if ins is cello else 0),d),l*p.b*.95),v,.8)
    p.finish('riva',2.8,2600,.095)
def strada():
    # Burnt road, Senzavolto and the court: low choir, a bell, a cello that remembers.
    p=Piece(52,4,22,6.);R=40
    for b in range(22):
        c=['i','II','i','VI','i','iv','II','i'][b%8];ch=CH[c]
        p.put(b,0,strings(R-12+ch[0]%12,4*p.b,att=1.2,rel=2,top=1500),.12,.7)
        if b%2==0:p.put(b,0,drum(70,41,1.6,.12),.30,.8);p.put(b,.5,drum(64,40,1.2,.05),.16,.8)
        if b>=2:
            for m in ch:p.put(b,0,choir(R+12+m%12,4*p.b*.98,'o' if b%4<2 else 'u',att=1.4,rel=1.8),.052,.95)
        if b%4==0:p.put(b,0,bell(R+12,9,.35,.4),.11,.95)
        if b>=10:
            for k in range(8):p.put(b,k*.5,cello(R+[0,0,3,0,1,0,3,5][k] if c=='i' else R+ch[0]%12,.42*p.b,voices=3,att=.03,rel=.12,swell=0),.055+.02*(k%4==0),.5)
    for b in range(8):
        for at,l,d in THEME[b]:p.put(6+b,at,cello(deg(R+12,d,PHRYG),l*p.b*.98),.145,.8)
    for b in range(4):
        for at,l,d in THEME[b]:p.put(16+b,at,choir(deg(R+24,d,PHRYG),l*p.b,'a',att=.25,rel=.9),.06,.95)
    p.finish('strada',3.4,2100,.10,1.1)
def isola():
    # The island and the far side of the Veil: glass, breath, six strokes and a silence.
    p=Piece(50,4,20,7.);R=45
    for b in range(20):
        ch=CH[['i','VI','iv','i','III','VII','VI','V','i','i'][b%10]]
        for m in ch:p.put(b,0,choir(R+12+m%12,4*p.b,'u' if b%3 else 'a',att=2.,rel=2.6,voices=8),.045,1.)
        p.put(b,0,strings(R-12+ch[0]%12,4*p.b,att=1.8,rel=2.4,top=1200),.085,.8)
        for k in range(3):
            if rng.random()<.7:p.put(b,rng.integers(0,8)*.5,bell(R+36+ch[rng.integers(0,3)]%12,4.5,.15,rng.random()),.020+.012*rng.random(),1.)
    for o in(0,10):
        for i in range(6):p.put(o,i*2,bell(R+[0,3,-2,1,-4,0][i]+12,8,.4,.3+.08*i),.085,.95)
    for b in range(8):
        for at,l,d in THEME[b]:
            if b<4 or b>=6:p.put(4+b,at,flute(deg(R+12,d),l*p.b*.97),.062,1.)
            p.put(12+b,at,choir(deg(R+12,d),l*p.b,'a',voices=3,att=.2,rel=.8,vib=(.009,5.)),.085,1.)
    p.finish('isola',4.2,3200,.088,1.35)
def skins(p,b,heavy,fill):
    for k in heavy:p.put(b,k,drum(98,52,1.,.4,.5),.52,.45)
    for k in(1,3) if not fill else(1,2.5,3,3.25,3.5,3.75):p.put(b,k,drum(150,86,.5,.6,.62),.30,.4)
    for k in np.arange(0,4,.5):p.put(b,k+.0,hit(2600,7200,.018,.36),.035+.03*(k%1==0),.3)
def scontro():
    # Common fights: running low strings, skins, horns that state the theme.
    p=Piece(132,4,44,4.);R=38
    run=[0,0,7,0,8,0,7,3];run2=[0,0,7,0,10,8,7,3]
    seq=(['i','i','i','i']+['i','i','VI','VI','iv','iv','V','V']+PLAN+['i','i','VI','VI','III','III','VII','V']+PLAN+['iv','iv','i','i','VI','VI','V','V'])
    for b,c in enumerate(seq):
        r=CH[c][0]%12
        for k in range(8):
            m=(run2 if b%2 else run)[k];m=m if c in('i','III','VI','VII') and m!=8 else (0 if m in(0,) else 7 if m!=3 else (4 if c=='V' else 3))
            p.put(b,k*.5,cello(R+r-(12 if r>7 else 0)+m,.42*p.b,voices=4,att=.018,rel=.09,swell=0,top=3600),.115+.045*(k%4==0),.35)
        skins(p,b,(0,1.5,2.5) if b%2 else (0,.75,2),b%8==7)
        if b>=4:
            for m in CH[c]:p.put(b,0,strings(R+24+m%12,(4 if b%2 else 3.8)*p.b,att=.06,rel=.3,voices=5),.045,.6)
        if b%8==4:p.put(b,0,hit(1800,9000,.55,.55),.07,.8);p.put(b,0,drum(76,38,1.8,.3),.45,.7)
    for o,ins,v,oc in((12,horn,.17,24),(28,choir,.10,24),(28,horn,.12,12)):
        for b in range(8):
            for at,l,d in THEME[b]:p.put(o+b,at,ins(deg(R+oc-(0 if oc<24 else 0),d),l*p.b*.95,**({'att':.08,'rel':.35} if ins is choir else {})),v,.6)
    p.finish('scontro',1.8,3200,.135,.8)
def re():
    # Masters, the king, the seventh: wide skins, brass and the whole choir.
    p=Piece(96,4,36,5.);R=40
    seq=['i']*4+(['i','II','i','VII','VI','iv','II','V'])*2+PLAN+['i','II','VI','V','i','II','iv','V']
    for b,c in enumerate(seq):
        ch=CH[c];r=ch[0]%12;r-=12 if r>7 else 0
        for k in np.arange(0,4,.25):
            if k%1==.25 and b%2:continue
            p.put(b,k,cello(R+r+(12 if k%1==.75 else 0),.21*p.b,voices=4,att=.014,rel=.07,swell=0,top=3400),.085+.05*(k%1==0),.35)
        for k in(0,1.5,2,3.5) if b%2 else(0,.5,2,2.75):p.put(b,k,drum(84,43,1.3,.4),.60,.5)
        for k in(1,3):p.put(b,k,drum(132,74,.6,.7,.6),.36,.45);p.put(b,k,hit(900,3600,.05,.42),.10,.5)
        if b%8==3 or b%8==7:
            for k in np.arange(2,4,.25):p.put(b,k,drum(150-10*k,80,.4,.6,.3+.1*k),.24+.07*k,.4)
        if b>=4:
            for m in ch:
                p.put(b,0,horn(R+12+m%12,3.7*p.b,att=.05,swell=.2),.075,.6)
                if b%2==0:p.put(b,0,choir(R+24+m%12,1.3*p.b,'a',att=.04,rel=.5),.062,.8);p.put(b,2,choir(R+24+m%12,1.3*p.b,'o',att=.04,rel=.5),.055,.8)
        if b%4==0:p.put(b,0,bell(R+12,7,.7,.45),.14,.8);p.put(b,0,hit(1500,9000,.8,.5),.06,.9)
    for b in range(8):
        for at,l,d in THEME[b]:
            for ins,v,o in((horn,.17,12),(choir,.115,24),(strings,.07,36)):p.put(20+b,at,ins(deg(R+o,d,MINOR),l*p.b*.96,att=.06,rel=.4),v,.7)
    p.finish('re',2.6,3000,.15,.95)
ALL=dict(valle=valle,riva=riva,strada=strada,isola=isola,scontro=scontro,re=re)
for name in sys.argv[1:] or ALL:ALL[name]()
