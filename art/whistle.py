# The call for the horse: two whistled notes with breath in them. Writes
# assets/sounds/whistle_0.ogg.
import numpy as np,subprocess,os
R=44100;out=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','sounds','whistle_0.ogg')
rng=np.random.default_rng(3);n=int(R*.95);t=np.arange(n)/R
def note(a,b,f0,f1,bow):
    u=np.clip((t-a)/(b-a),0,1);f=f0+(f1-f0)*u**1.4+bow*np.sin(np.pi*u)+9*np.sin(2*np.pi*6.5*t)
    e=np.clip((t-a)/.03,0,1)*np.clip((b-t)/.07,0,1);p=2*np.pi*np.cumsum(f)/R
    air=np.convolve(rng.standard_normal(n),np.ones(4)/4,'same')
    return e*(np.sin(p)+.06*np.sin(2*p)+.10*air*(.6+.4*np.sin(p)))
x=note(.02,.28,1480,2150,60)+1.05*note(.34,.8,2250,1650,220)
for d,g in((.061,.2),(.113,.13),(.19,.08)):
    k=int(d*R);y=np.zeros(n);y[k:]=x[:-k]*g;x=x+y
x=x/np.abs(x).max()*.6
subprocess.run(['ffmpeg','-loglevel','error','-y','-f','f32le','-ar',str(R),'-ac','1','-i','-','-c:a','libvorbis','-q:a','4',out],input=x.astype('<f4').tobytes(),check=True)
