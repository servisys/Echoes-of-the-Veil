# The mounts of the other four origins: stag, ram, great cat and the horse of
# bones. Same method and same skeleton as horse.py (blended round shapes, then
# bones and weights), with joints, shapes and tack of their own. The colours
# are only a scale from dark to light: hide.gdshader gives each variant its
# coat. Writes stag.glb, ram.glb, cat.glb and bones.glb. Units are metres.
#   mounts.py [stag ram cat bones]
import sys,os
import numpy as np,bpy
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import horse as H
from horse import smin,smax,cone,ball,chain,st,mix,Kit,ribbon,push
C=H.H
HERE=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','characters')
OUT=os.environ['RICH']+'characters' if 'RICH' in os.environ else HERE
HORSE=dict(H.J)
DARK=C('17100e');MID=C('74502f');LIGHT=C('b9ab98')
LEATHER=C('4b3323');BLACK=C('2a1810');IRON=C('8d8578');GOLD=C('b08a4c');BONE=C('b5a68a')
rng=np.random.default_rng(11)
def V3(*a):return np.array(a,float)
def tone(P,t,shade):
    # 0 dark, .5 the body, 1 light.
    t=np.clip(t,0,1);c=mix(np.tile(DARK,(len(P),1)),MID,np.clip(t*2,0,1));c=mix(c,LIGHT,np.clip(t*2-1,0,1))
    x,y,z=P.T;f=.5+.5*np.sin(x*140+z*90)*np.sin(y*120+z*70)
    return c*((.88+.16*f)*shade**1.1)[:,None]
def near(P,c,r,k):return st(r+k,r,np.linalg.norm(P-V3(*c),axis=1))

def joints(trunk,fore,hind):
    J={}
    par=dict(spine='hips',chest='spine',neck='chest',neck2='neck',head='neck2',tail='hips',tail2='tail',tail3='tail2')
    for n in('hips','spine','chest','neck','neck2','head','tail','tail2','tail3'):J[n]=(trunk[n],par.get(n))
    for s,m in((-1,'l'),(1,'r')):
        for names,at in((('fore','knee','fetlock'),fore),(('thigh','hock','heel'),hind)):
            up='chest' if names[0]=='fore' else 'hips'
            for n,p in zip(names,at):J[n+'_'+m]=((s*p[0],p[1],p[2]),up);up=n+'_'+m
    return J

class Beast:
    # What the scripts of the horse ask for, for another animal.
    def use(s):
        H.J=s.J;H.NAMES=list(s.J);H.whole=s.hull;H.weights=s.weights;H.trunk_only=s.trunk_only
        for me in list(bpy.data.objects):bpy.data.objects.remove(me)
        H.rig=H.armature()
    # Where saddle and blanket lie, and where the bridle does.
    def hull(s,p):return s.whole(p)
    def bitten(s,p):return s.whole(p)
    def canon(s,P):
        # Legs in the measures of the horse, whose thresholds are known to work.
        x,y,z=P.T;q=[]
        for a,b,c in((s.J['fore_r'][0],s.J['knee_r'][0],s.J['fetlock_r'][0]),(s.J['thigh_r'][0],s.J['hock_r'][0],s.J['heel_r'][0])):
            i=len(q);h=[HORSE[n+'_r'][0] for n in(('fore','knee','fetlock') if i==0 else ('thigh','hock','heel'))]
            ys=[0,c[1],b[1],a[1],a[1]+.6];yt=[0,h[2][1],h[1][1],h[0][1],h[0][1]+.6]
            Y=np.interp(y,ys,yt)
            # Offset of the leg from its own axis, and of the axis from the horse's.
            axis=np.interp(y,[c[1],b[1],a[1]],[c[2],b[2],a[2]]);goal=np.interp(Y,[h[2][1],h[1][1],h[0][1]],[h[2][2],h[1][2],h[0][2]])
            q.append((x*h[0][0]/a[0],Y,goal+(z-axis)*s.girth))
        return q
    def weights(s,P,only=None):
        n=len(P);W={k:np.zeros(n) for k in s.J}
        if only:W[only]+=1;return W
        x,y,z=P.T;J=s.J
        a=V3(*J['neck'][0]);b=V3(*J['head'][0]);t=((P-a)@(b-a))/((b-a)@(b-a))
        d=V3(*s.muzzle)-b;d/=np.linalg.norm(d);front=(P-b)@d
        up=st(-.12,.22,t)*(z<a[2]+.17);n2=st(.36,.66,t)
        hd=np.maximum(st(.9,1.06,t),st(.02,.1,front)*(t>.55));up=np.maximum(up,hd)
        W['head']=up*hd;W['neck2']=up*n2*(1-hd);W['neck']=up*(1-n2)*(1-hd);rest=1-up
        zc=J['chest'][0][2];zs=J['spine'][0][2];zh=J['hips'][0][2]
        fr=st(zs-.12,zc+.08,z);bk=st(zs+.06,zh-.08,z)
        W['chest']=rest*fr;W['hips']=rest*bk;W['spine']=rest*(1-fr-bk).clip(0)
        (fx,fy,fz),(gx,gy,gz)=s.canon(P)
        for sd,m in((-1,'l'),(1,'r')):
            f=st(.02,.1,fx*sd)*st(1.26,1.02,fy)*(fz<-.12)*np.clip((-(.36-.18*st(.92,1.15,fy))-fz)/.12,0,1)*np.where(fy<.95,1,st(-.78,-.66,fz))
            mine=z<(J['fore_r'][0][2]+J['thigh_r'][0][2])/2
            f=np.where(fy<.92,(fx*sd>0)*mine*1.*np.where(fy>.58,st(-.33,-.4,fz)*st(.03,.09,fx*sd),1),f*mine)
            g=st(.02,.1,gx*sd)*st(1.42,1.08,gy)*np.where(gy>.78,np.clip((gz-(.44-.24*st(.92,1.2,gy)))/.16,0,1),1)
            g=np.where(gy<.88,(gx*sd>0)*(~mine)*1.*np.where(gy>.64,st(.42,.5,gz),1),g*~mine)
            k=st(.72,.6,fy);c=st(.25,.16,fy);h=st(.8,.64,gy);e=st(.25,.16,gy)
            for key in('hips','spine','chest','neck','neck2','head'):W[key]=W[key]*(1-f)*(1-g)
            W['fore_'+m]=f*(1-k);W['knee_'+m]=f*k*(1-c);W['fetlock_'+m]=f*k*c
            W['thigh_'+m]=g*(1-h);W['hock_'+m]=g*h*(1-e);W['heel_'+m]=g*h*e
        return s.tailed(P,W)
    def tailed(s,P,W):
        # A tail that belongs to the body shape.
        a=s.J['tail'][0]
        if s.tail_z is None:return W
        z=P[:,2];q=st(a[2]-.02,a[2]+.1,z)*(z>a[2]-.02)
        for k in W:W[k]=W[k]*(1-q)
        z2,z3=s.J['tail2'][0][2],s.J['tail3'][0][2];b=st(z2-.1,z2+.1,z);c=st(z3-.1,z3+.1,z)
        W['tail']=W['tail']+q*(1-b);W['tail2']=W['tail2']+q*b*(1-c);W['tail3']=W['tail3']+q*b*c
        return W
    tail_z=None
    def trunk_only(s,V):
        W=s.weights(V);J=s.J;z=V[:,2];low=V[:,1]<J['neck'][0][1]-.26
        up=np.where(low,0,W['neck']+W['neck2']+W['head']);zs=J['spine'][0][2]
        fr=st(zs-.12,J['chest'][0][2]+.08,z);bk=st(zs+.06,J['hips'][0][2]-.08,z)
        for k in s.J:W[k]=np.where(low,0,W[k]) if k in('neck','neck2','head') else 0*z
        W['chest']=(1-up)*fr;W['hips']=(1-up)*bk;W['spine']=(1-up)*(1-fr-bk).clip(0);return W
    def hung(s,V):
        # Reins follow head and neck, stirrups the trunk.
        W=s.weights(V);T=s.trunk_only(V)
        for k in W:
            if k[-2:] in('_l','_r'):W[k]=0*W[k]
        n=sum(W.values());rein=(V[:,2]<s.J['chest'][0][2]-.06)*(n>.3)
        return {k:np.where(rein,W[k],T[k]) for k in W}
    def body(s,lo,hi,h,tris):
        V,N,F=H.mesh_of(s.whole,lo,hi,h,tris);shade=H.occlusion(V,N,s.whole)
        H.emit('Horse',V,F,tone(V,s.paint(V,N),shade),s.weights(V),rough=np.full(len(V),s.rough))
    rough=.62
    def feet(s,f,color,name='Hooves',rough=.4):
        VV=[];FF=[];CC=[];who=[]
        for sd,m in((-1,'l'),(1,'r')):
            for back in(0,1):
                j=s.J[('heel_' if back else 'fetlock_')+m][0];c=V3(j[0],.08,j[2]-.04)
                v,n,q=H.mesh_of(lambda p:f(p,sd,back),c-(.15,.11,.2),c+(.15,.14,.17),.01,300);b=sum(map(len,VV))
                FF+=[tuple(b+i for i in t) for t in q];VV.append(v);CC.append(color(v,n));who+=[('heel_' if back else 'fetlock_')+m]*len(v)
        v=np.concatenate(VV);who=np.array(who);H.emit(name,v,FF,np.concatenate(CC),{k:(who==k)*1. for k in s.J},rough=np.full(len(v),rough))
    def eyes(s,at,r,color='160c08',name='Eyes',slit=None):
        VV=[];FF=[];CC=[]
        for sd in(-1,1):
            c=V3(sd*at[0],at[1],at[2]);v,n,q=H.mesh_of(lambda p:ball(p,c,r),c-r*1.7,c+r*1.7,r/6,180 if slit is None else 700);b=sum(map(len,VV));FF+=[tuple(b+i for i in t) for t in q];VV.append(v)
            if slit is None:CC.append(np.tile(C(color),(len(v),1)))
            else:
                # The iris is white, for the shader to colour; the pupil upright.
                w=slit*(sd,1,1);w=w/np.linalg.norm(w);u=np.cross((0,1,0),w);u/=np.linalg.norm(u);e=(v-c)/r;CC.append(np.tile(st(.12,.24,np.hypot(e@u,(e@np.cross(w,u))*.42)+9*((e@w)<0))[:,None],(1,3)))
        v=np.concatenate(VV);H.emit(name,v,FF,np.concatenate(CC),s.weights(v,'head'),rough=np.full(len(v),.08))
    def solid(s,name,f,lo,hi,h,tris,color,bone=None,rough=.5):
        V,N,F=H.mesh_of(f,lo,hi,h,tris);H.emit(name,V,F,color(V,N),s.weights(V,bone),rough=np.full(len(V),rough))
    def locks(s,name,make,W=None,rough=.6):
        V=[];F=[];K=[];make(V,F,K);V=np.array(V);H.emit(name,V,F,np.array(K),s.weights(V) if W is None else W(V),rough=np.full(len(V),rough))
    def out_of(s,pt,way,gap=.012):
        pt=np.array(pt,float)
        for _ in range(8):
            d=s.whole(pt[None])[0]
            if d<gap:pt=pt+np.array(way,float)*(gap-d+.002)
        return pt

    # ------------------------------------------------------------ tack
    # seat: middle of the saddle along the back. cy: middle of the trunk.
    leather=LEATHER;metal=IRON;trim=V3(1.5,1.15,.6);bit=True;fringe=0;flapped=True;shell=C('4a1d20')
    def tack(s):
        k=Kit();loose=Kit();blanket=Kit();cy=s.cy;z0=s.seat;wide=s.wide
        H.whole=s.bitten;sides=list(s.bridle(k));H.whole=s.hull
        for sd,d in sides:
            a=np.array(d);end=V3(sd*.05,s.crest[1]+.05,s.crest[2]);P=[a]
            for i in range(1,11):
                t=i/10;q=a*(1-t)+end*t;q[1]-=.12*np.sin(np.pi*t);q[0]=sd*max(abs(q[0]),.05)
                for _ in range(30):
                    if s.hull(q[None])[0]>.014:break
                    q[0]+=sd*.01
                P.append(q)
            loose.strap(P,.009,[(sd,.2,0)]*11,BLACK,.004)
        half=s.drape
        def cloth(u,v):
            z=z0-.4+.8*u;a=half*(2*v-1);w=np.array([np.sin(a),np.cos(a),0]);p=push((0,cy,z),w,.014+.004*np.sin(z*40)*abs(np.sin(a)))
            if s.fringe:
                hang=st(.8,1.,abs(2*v-1));p=p+V3(np.sin(a)*.03*hang,-s.fringe*hang*(.6+.4*np.sin(z*47)*np.sin(z*19+1)),0)
            edge=min(u,1-u,v,1-v);t=s.trim if .02<edge<.055 else np.ones(3);return p,t*(.85+.08*np.sin(z*90)+.12*np.cos(a))
        blanket.grid(cloth,26,30,s.shell,rough=.95)
        y0=push((0,cy,z0-.03),(0,1,0),0)[1];s.top=y0
        def seat(p):
            x,y,z=p[...,0]/wide,p[...,1],p[...,2]-z0-.02
            line=y0+.075+.55*(z+.02)**2
            d=np.maximum(np.abs(y-line+.75*x*x)-.042,np.sqrt((x/.2)**2+((z+.02)/.3)**2)*.2-.2)
            q=np.stack([x,y,z],-1)
            d=smin(d,chain(q,[(-.15,y0+.02,-.27,.03),(-.07,y0+.15,-.29,.035),(0,y0+.2,-.3,.04),(.07,y0+.15,-.29,.035),(.15,y0+.02,-.27,.03)],.04),.05)
            c=s.cantle;return smin(d,chain(q,[(-.19,y0+.03,.24,.032),(-.12,y0+c-.04,.28,.036),(0,y0+c,.3,.038),(.12,y0+c-.04,.28,.036),(.19,y0+.03,.24,.032)],.05),.06)
        def hide(V,N):
            w=.5+.5*np.sin(V[:,0]*60)*np.sin(V[:,2]*50);c=np.tile(s.leather,(len(V),1));c=mix(c,np.minimum(1,s.leather*2.1+.02),st(.5,1,N[:,1])*.6+.12*w)
            rim=st(y0+.13,y0+.2,V[:,1]);return mix(mix(c,BLACK,st(.1,-.7,N[:,1])*.8),s.metal,rim*s.plated)
        k.solid(seat,(-.27*wide,y0-.13,z0-.4),(.27*wide,y0+.4,z0+.42),.014,2300,hide,.45)
        for sd in(-1,1):
            def flap(u,v,sd=sd):
                a=sd*(.42+.9*u);z=z0-.01+(v-.5)*(.4-.12*np.sin(u*2.6))-.08*u;w=np.array([np.sin(a),np.cos(a),0]);e=min(v,1-v,1-u)
                return push((0,cy,z),w,.03+.006*(e>.06)),(s.metal/s.leather*.6 if s.plated else 1.25) if e<.05 else .95+.1*np.sin(v*9+u*5)
            k.grid(flap,12,10,s.leather,rough=.5)
            top=push((0,cy,z0-.08),(sd,.3,0),.045);foot=V3(sd*(s.half+.09),s.low,z0-.1)
            if sd>0:s.strap=top
            loose.strap([top,top*.5+foot*.5+(sd*.02,0,0),foot+(0,.12,0)],.018,[(sd,0,0)]*3,BLACK)
            loose.strap([foot+(0,.13,0),foot+(0,.08,-.055),foot+(0,0,-.062),foot+(0,-.012,0),foot+(0,0,.062),foot+(0,.08,.055),foot+(0,.13,0)],.02,[(0,1,0),(0,.4,-1),(0,-.4,-1),(0,-1,0),(0,-.4,1),(0,.4,1),(0,1,0)],IRON,.008,.35)
        P,N=H.ring(z0-.18,cy,.022,1.3,2*np.pi-1.3,24);k.strap(P,.036,N,BLACK)
        P=[];N=[]
        for i in range(25):
            a=-1.62+3.24*i/24;d=np.array([np.sin(a),0,-np.cos(a)]);p=push((0,cy+.04,s.J['chest'][0][2]-.06),d,.01);P.append(p);N.append(d)
        if s.breast:k.strap(P,.024,N,s.leather)
        for i in s.studs if s.breast else ():
            c=P[i]+N[i]*.012;k.solid(lambda p,c=c:ball(p,c,.026),c-.045,c+.045,.012,60,lambda V,N:np.tile(s.metal,(len(V),1)),.35)
        s.load(k,y0,z0)
        k.done('Saddle',s.trunk_only);blanket.done('Cloth',s.trunk_only);loose.done('Loose',s.hung)
    breast=True;cantle=.19;plated=0.;studs=(12,);drape=1.5
    def load(s,k,y0,z0):pass
    def loop(s,k,c,axis,up,gap,w,col,n=26,most=.17):
        # Under the jaw the way out leads down the whole neck: stop there.
        axis=V3(*axis);axis/=np.linalg.norm(axis);u=V3(*up);u-=axis*(u@axis);u/=np.linalg.norm(u);v=np.cross(axis,u);P=[];N=[]
        for i in range(n):
            a=2*np.pi*i/(n-1);d=u*np.cos(a)+v*np.sin(a);p=push(c,d,gap);far=np.linalg.norm(p-V3(*c));P.append(p if far<most else V3(*c)+d*most);N.append(d)
        k.strap(P,w,N,col)
    def points(s):
        # What steed.gd needs to seat a rider.
        z=s.seat;t=s.top
        print('  "seat":Vector3(0,%.2f,%.2f),"leather":Vector3(%.2f,%.2f,%.2f)'%(t+.197,z+.04,*s.strap))
        w=lambda x,y,z:s.hull(V3(x,y,z)[None])[0]
        for y in np.arange(s.cy-.4,s.cy+.3,.1):
            x=0.
            while w(x,y,z-.05)<0:x+=.004
            print('   girth %.2f %.2f'%(y,x),end='')
        print();a=V3(*s.ring);b=V3(.085,t+.36,z-.38)
        print('  "bit":Vector3(%.3f,%.3f,%.3f),"hands":Vector3(%.3f,%.3f,%.3f)'%(*a,*b))
        for u in(.35,.5,.65,.8):
            q=a*(1-u)+b*u;q[1]-=.08*np.sin(np.pi*u);x=.03
            while w(x,q[1],q[2])<.02 and x<.5:x+=.004
            print('   rein %.2f Vector3(%.2f,%.2f,%.2f)'%(u,max(x,q[0]),q[1],q[2]))

def hoofed(s,p,sd,back,r=.05,h=.1):
    j=s.J['heel_r' if back else 'fetlock_r'][0];x=sd*j[0];z=j[2]-.055
    d=cone(p,(x,h,z+.02),(x,.0,z-.012),r*.72,r);d=smax(d,-(p[...,1]),.008)
    # Two toes.
    return smax(d,-cone(p,(x,.0,z-.12),(x,h*1.1,z-.05),.008,.004),.008)
def branchy(p,paths,k=.02):
    d=None
    for q in paths:
        e=chain(p,q,k);d=e if d is None else smin(d,e,k)
    return d

# ------------------------------------------------------------------- stag
class Stag(Beast):
    J=joints(dict(hips=(0,1.36,.5),spine=(0,1.4,.12),chest=(0,1.4,-.32),neck=(0,1.46,-.58),neck2=(0,1.8,-.8),head=(0,2.14,-.94),tail=(0,1.46,.86),tail2=(0,1.36,.97),tail3=(0,1.26,1.02)),
        ((.17,1.12,-.48),(.165,.64,-.48),(.165,.19,-.465)),((.175,1.18,.5),(.165,.7,.76),(.165,.19,.69)))
    muzzle=(0,1.86,-1.4);girth=1.;cy=1.24;seat=0.;wide=.92;half=.31;low=.93;crest=(0,1.8,-.4)
    leather=C('5a4630');metal=C('a8b0b4');trim=V3(2.2,2.2,2.2);drape=1.62;studs=(6,9,12,15,18);plated=.8;cantle=.24
    def whole(s,p):
        d=chain(p,[(0,1.27,.44,.315),(0,1.23,.1,.32),(0,1.23,-.34,.335)],.2,(.84,1,1))
        d=smin(d,ball(p,(0,1.38,.58),(.25,.25,.33)),.12);d=smin(d,ball(p,(0,1.52,-.38),(.09,.12,.28)),.13)
        d=smin(d,ball(p,(0,1.2,-.62),(.2,.27,.2)),.12)
        # The neck is deep, with the shaggy throat of the autumn.
        d=smin(d,chain(p,[(0,1.36,-.5,.27),(0,1.62,-.7,.2),(0,1.88,-.84,.145),(0,2.1,-.95,.112)],.1,(.7,1,1)),.12)
        d=smin(d,chain(p,[(0,1.3,-.74,.13),(0,1.5,-.86,.13),(0,1.74,-.95,.09)],.1,(.75,1,1)),.09)
        for sd in(-1,1):
            x=sd*.165
            f=chain(p,[(sd*.18,1.34,-.52,.15),(x,1.08,-.46,.11),(x,.86,-.47,.07),(x,.66,-.485,.05)],.07);f=smin(f,ball(p,(x,.635,-.49),(.05,.07,.053)),.03)
            f=smin(f,chain(p,[(x,.58,-.478,.037),(x,.4,-.465,.032),(x,.24,-.46,.035)],.02),.03);f=smin(f,cone(p,(x,.2,-.465),(x,.09,-.515),.042,.04),.025);d=smin(d,f,.07)
            g=chain(p,[(sd*.15,1.3,.55,.205),(sd*.185,1.06,.48,.15),(x,.88,.63,.082),(x,.73,.745,.054)],.09);g=smin(g,cone(p,(x,.92,.72),(x,.75,.81),.028,.03),.05)
            g=smin(g,ball(p,(x,.7,.765),(.046,.076,.062)),.03);g=smin(g,chain(p,[(x,.64,.755,.039),(x,.42,.72,.034),(x,.24,.695,.037)],.02),.03);g=smin(g,cone(p,(x,.2,.69),(x,.09,.64),.042,.04),.025);d=smin(d,g,.075)
            d=smax(d,-ball(p,(sd*.39,1.02,.18),(.13,.24,.15)),.1)
        # Tail.
        d=smin(d,chain(p,[(0,1.48,.84,.06),(0,1.36,.96,.062),(0,1.24,1.0,.03)],.03),.05)
        # Head.
        h=chain(p,[(0,2.18,-.97,.112),(0,2.1,-1.1,.108),(0,1.98,-1.25,.074),(0,1.88,-1.37,.054)],.06,(.86,1,1))
        for sd in(-1,1):
            h=smin(h,ball(p,(sd*.04,2.05,-1.04),(.045,.09,.09)),.05);h=smin(h,ball(p,(sd*.074,2.16,-1.09),(.03,.036,.045)),.025)
            h=smax(h,-ball(p,(sd*.086,2.165,-1.105),(.018,.019,.023)),.012)
            h=smax(h,-ball(p,(sd*.036,1.885,-1.415),(.012,.02,.014)),.01)
            a=V3(sd*.075,2.24,-.93);b=V3(sd*.27,2.36,-.9);e=cone(p,a,b,.03,.012);m=ball(p,(a+b)/2+(sd*.02,0,0),(.12,.062,.03));e=smin(e,m,.03)
            e=smax(e,-ball(p,(a+b)/2+(sd*.03,.004,-.03),(.09,.036,.022)),.01);h=smin(h,e,.03)
            h=smin(h,cone(p,(sd*.05,2.25,-1.0),(sd*.065,2.31,-.99),.036,.034),.02)
        h=smin(h,ball(p,(0,1.865,-1.39),(.05,.046,.045)),.03);h=smax(h,-cone(p,(-.07,1.845,-1.41),(.07,1.845,-1.41),.006,.006),.006)
        return smin(d,h,.07)
    def paint(s,P,N):
        x,y,z=P.T;t=.5+.07*np.sin(z*9+x*7)*np.sin(y*11);t+=.12*st(.3,.9,N[:,1])*-1
        t+=.34*st(.1,.85,-N[:,1])*(y>.95);t=np.where(y<.95,t-.26*st(.95,.5,y),t)
        t+=.42*st(.72,.8,z)*st(.1,.6,N[:,2])*(y>1.05)        # rump patch
        t+=.45*near(P,(0,1.42,-.92),.1,.16)-.14*st(1.95,1.5,y)*st(-.62,-.72,z)*(y>1.3)  # throat and mane
        t=np.where((y<1.93)*(z<-1.3),.62-.55*st(-1.38,-1.42,z),t)
        for sd in(-1,1):t=np.maximum(t,.8*near(P,(sd*.085,2.165,-1.1),.034,.02))
        return t
    def antlers(s):
        paths=[]
        for sd in(-1,1):
            c=lambda *q:(sd*q[0],q[1],q[2],q[3])
            beam=[c(.06,2.29,-.99,.032),c(.13,2.42,-.9,.03),c(.27,2.58,-.78,.027),c(.4,2.78,-.74,.024),c(.44,3.0,-.82,.019),c(.4,3.18,-.95,.008)]
            paths+=[beam,[c(.09,2.34,-.95,.024),c(.12,2.36,-1.12,.019),c(.13,2.48,-1.27,.006)],[c(.17,2.46,-.87,.022),c(.23,2.52,-1.02,.017),c(.25,2.68,-1.12,.006)],
                [c(.33,2.66,-.76,.021),c(.42,2.72,-.9,.016),c(.45,2.88,-1.0,.006)],[c(.42,2.86,-.76,.02),c(.54,2.98,-.72,.014),c(.6,3.12,-.76,.005)],[c(.44,3.0,-.82,.016),c(.52,3.12,-.86,.012),c(.54,3.26,-.92,.005)],[c(.3,2.62,-.77,.018),c(.36,2.7,-.62,.013),c(.38,2.84,-.54,.005)]]
        def f(p):return branchy(p,paths)+.0025*np.sin(p[...,1]*150+p[...,2]*90)
        def paint(V,N):
            t=st(2.4,3.2,V[:,1]);return mix(np.tile(C('5a4632'),(len(V),1)),C('c9bb9a'),.15+.85*t)*(.8+.25*np.sin(V[:,1]*150+V[:,2]*90))[:,None]
        s.solid('Horns',f,(-.68,2.22,-1.34),(.68,3.32,-.46),.0125,3600,paint,'head',.55)
    def bridle(s,k):
        s.loop(k,(0,2.0,-1.22),(0,-.6,-.8),(0,1,-1),.004,.012,s.leather);s.loop(k,(0,2.12,-1.03),(0,-.4,-1.),(0,1,0),.004,.011,s.leather)
        for sd in(-1,1):
            a=push((0,2.12,-1.03),(sd,.1,0),.004);d=push((0,1.99,-1.22),(sd,-.1,0),.005);k.strap([a,(a+d)/2+(sd*.004,0,0),d],.01,[(sd,0,0)]*3,s.leather);s.ring=abs(d);s.ring[1:]=d[1:]
            k.solid(lambda p,d=d:ball(p,d,.02),d-.035,d+.035,.009,50,lambda V,N:np.tile(s.metal,(len(V),1)),.35);yield sd,d
    def load(s,k,y0,z0):
        # Two quivers of rolled leaves and silver bells along the breast.
        for sd in(-1,1):
            a=push((0,s.cy,z0+.42),(sd,.35,0),.07);b=a+V3(sd*.03,-.36,.1)
            k.solid(lambda p,a=a,b=b:cone(p,a,b,.062,.045),np.minimum(a,b)-.09,np.maximum(a,b)+.09,.016,300,lambda V,N:mix(np.tile(s.leather*.8,(len(V),1)),s.metal,(np.abs(V[:,1]-a[1]+.03)<.018)*.9),.6)
            for i in range(4):
                q=a+V3(sd*.012*(i-1.5),0,.018*(i-1.5));k.strap([q,q+V3(sd*.01,.16+.03*(i%2),-.02)],.012,[(sd,0,0)]*2,C('9a8a6a'))
    def make(s):
        s.body((-.45,.03,-1.5),(.45,2.45,1.1),.0165,10500);s.feet(lambda p,sd,b:hoofed(s,p,sd,b,.052,.1),lambda V,N:np.tile(C('1c1613'),(len(V),1)));s.eyes((.076,2.165,-1.1),.021);s.antlers()
        def ruff(V,F,K):
            for i in range(150):
                t=rng.random();sd=rng.choice([-1,1]);p=V3(sd*rng.random()*.09,1.3+.52*t,-.8-.17*t+.04*rng.random());p=s.out_of(p,(sd*.4,0,-1));L=rng.uniform(.13,.24)
                path=[p+V3(sd*.012*u,-L*u,-.02*np.sin(u*2.6)+.05*u*u) for u in np.linspace(0,1,5)];ribbon(V,F,K,path,.026,(sd*.4,.2,-1),H.mix(np.array([MID]),LIGHT,np.array([rng.random()*.4]))[0]*rng.uniform(.5,1.))
        s.locks('Hair',ruff);s.tack()

# -------------------------------------------------------------------- ram
class Ram(Beast):
    J=joints(dict(hips=(0,1.14,.44),spine=(0,1.18,.08),chest=(0,1.2,-.3),neck=(0,1.26,-.54),neck2=(0,1.42,-.7),head=(0,1.58,-.84),tail=(0,1.24,.76),tail2=(0,1.14,.86),tail3=(0,1.04,.89)),
        ((.18,.9,-.42),(.175,.5,-.42),(.175,.155,-.41)),((.18,.95,.44),(.17,.53,.66),(.17,.155,.6)))
    muzzle=(0,1.3,-1.24);girth=.85;cy=1.06;seat=-.02;wide=1.02;half=.37;low=.74;crest=(0,1.56,-.42);rough=.85
    leather=C('4a2f1c');metal=C('9a8a72');trim=V3(2.2,2.2,2.2);plated=1.;studs=(2,5,8,12,16,19,22);cantle=.27;drape=1.45
    def wool(s,p):
        d=chain(p,[(0,1.08,.4,.345),(0,1.05,.06,.35),(0,1.08,-.32,.355)],.2,(.93,1,1));d=smin(d,ball(p,(0,1.18,.5),(.29,.26,.3)),.12)
        d=smin(d,ball(p,(0,1.32,-.36),(.13,.13,.24)),.13);d=smin(d,ball(p,(0,1.08,-.58),(.25,.3,.2)),.12)
        d=smin(d,chain(p,[(0,1.2,-.46,.3),(0,1.38,-.64,.235),(0,1.53,-.78,.165)],.1,(.86,1,1)),.12)
        for sd in(-1,1):d=smin(d,chain(p,[(sd*.18,1.1,-.46,.185),(sd*.18,.86,-.42,.125),(sd*.176,.74,-.425,.085)],.07),.07);d=smin(d,chain(p,[(sd*.15,1.1,.5,.23),(sd*.19,.86,.44,.155),(sd*.175,.7,.55,.09)],.09),.08)
        x,y,z=p[...,0],p[...,1],p[...,2]
        # Heavy curls.
        return d-.021*(np.sin(x*31+np.sin(y*17)*1.4)*np.sin(y*34+np.sin(z*13)*1.5)*np.sin(z*32+np.sin(x*15)*1.2))
    def hull(s,p):return s.wool(p)-.004
    def whole(s,p):
        d=s.wool(p)
        for sd in(-1,1):
            x=sd*.175
            f=chain(p,[(x,.8,-.42,.09),(x,.52,-.432,.058)],.04);f=smin(f,ball(p,(x,.495,-.437),(.054,.066,.056)),.03);f=smin(f,chain(p,[(x,.45,-.425,.044),(x,.3,-.415,.04),(x,.19,-.41,.043)],.02),.03);f=smin(f,cone(p,(x,.155,-.415),(x,.08,-.455),.047,.048),.025);d=smin(d,f,.03)
            x=sd*.17;g=chain(p,[(x,.72,.55,.08),(x,.56,.65,.058)],.05);g=smin(g,ball(p,(x,.535,.665),(.05,.07,.06)),.03);g=smin(g,chain(p,[(x,.47,.655,.045),(x,.3,.625,.041),(x,.19,.605,.044)],.02),.03);g=smin(g,cone(p,(x,.155,.6),(x,.08,.55),.047,.048),.025);d=smin(d,g,.03)
        d=smin(d,chain(p,[(0,1.26,.74,.075),(0,1.14,.84,.075),(0,1.02,.87,.045)],.03),.05)
        h=chain(p,[(0,1.6,-.88,.128),(0,1.55,-1.0,.122),(0,1.43,-1.12,.092),(0,1.33,-1.21,.07)],.06,(.84,1,1))
        for sd in(-1,1):
            h=smin(h,ball(p,(sd*.045,1.46,-.96),(.052,.1,.1)),.05);h=smin(h,ball(p,(sd*.085,1.575,-1.02),(.032,.036,.045)),.025);h=smax(h,-ball(p,(sd*.099,1.575,-1.035),(.018,.018,.023)),.012)
            h=smax(h,-ball(p,(sd*.036,1.345,-1.27),(.011,.02,.014)),.01)
            a=V3(sd*.11,1.58,-.88);b=V3(sd*.27,1.5,-.86);e=ball(p,(a+b)/2,(.1,.045,.026));h=smin(h,e,.03)
        h=smin(h,ball(p,(0,1.32,-1.235),(.06,.052,.05)),.03);h=smax(h,-cone(p,(-.08,1.292,-1.255),(.08,1.292,-1.255),.006,.006),.006)
        # A Roman nose.
        h=smin(h,cone(p,(0,1.63,-1.04),(0,1.46,-1.19),.05,.045),.04)
        return smin(d,h,.05)
    def paint(s,P,N):
        x,y,z=P.T;w=s.wool(P);t=.55+.3*st(.2,-.2,w)*0;t=np.full(len(P),.6)+.12*np.sin(x*31+np.sin(y*17)*1.4)*np.sin(y*34+np.sin(z*13)*1.5)
        t-=.28*st(.2,-.8,np.sin(x*31+np.sin(y*17)*1.4)*np.sin(y*34+np.sin(z*13)*1.5)*np.sin(z*32+np.sin(x*15)*1.2));face=(z<-.92)*(y>1.2)*st(.0,.02,w);leg=(y<.68)*st(.0,.02,w);t=mix(t[:,None],V3(.14),np.maximum(face,leg))[:,0]
        t=np.where((z<-1.2)*(y<1.45),.3,t);return t
    def horns(s):
        paths=[]
        for sd in(-1,1):
            q=[]
            for i in range(26):
                u=i/25;a=-1.2+u*6.6;r=.27-.13*u;q.append((sd*(.075+.09*min(1,u*5)+.27*u**1.2),1.62-.02+r*np.cos(a)*.9-.05*np.sin(u*3)+.02,-.82+r*-np.sin(-a)*.95-.0,.06*(1-u)**.7+.007))
            q[0]=(sd*.05,1.66,-.9,.07);paths.append(q)
        s.path=paths
        def f(p):
            d=None
            for q in paths:
                best=None;arc=0
                for i,(a,b) in enumerate(zip(q,q[1:])):
                    e=cone(p,a[:3],b[:3],a[3],b[3]);best=e if best is None else smin(best,e,.012)
                d=best if d is None else np.minimum(d,best)
            return d
        def paint(V,N):
            q=np.array(paths[0]);q[:,0]=abs(q[:,0]);A=V.copy();A[:,0]=abs(A[:,0]);i=np.argmin(((A[:,None]-q[None,:,:3])**2).sum(-1),1);u=i/25
            # The rings of the years.
            near_=np.sqrt(((A-q[i,:3])**2).sum(-1));return mix(np.tile(C('a08460'),(len(V),1)),C('4a3826'),u)*(.7+.45*(i%2))[:,None]
        s.solid('Horns',f,(-.58,1.22,-1.2),(.58,1.98,-.42),.0125,3400,paint,'head',.6)
    def bridle(s,k):
        s.loop(k,(0,1.45,-1.1),(0,-.7,-.7),(0,1,-1),.005,.016,s.leather)
        for sd in(-1,1):
            d=push((0,1.45,-1.1),(sd,-.1,0),.006);a=push((0,1.5,-.95),(sd,0,0),.006);k.strap([a,(a+d)/2+(sd*.006,0,0),d],.013,[(sd,0,0)]*3,s.leather);s.ring=abs(d);s.ring[1:]=d[1:]
            k.solid(lambda p,d=d:ball(p,d,.026),d-.04,d+.04,.01,60,lambda V,N:np.tile(s.metal,(len(V),1)),.35);yield sd,d
        # An iron plate on the brow, riveted.
        def plate(u,v):
            a=(v-.5)*1.7;c=V3(0,1.68,-.96)*(1-u)+V3(0,1.42,-1.17)*u;d=V3(np.sin(a),.62*np.cos(a),-.78*np.cos(a));p=push(c-V3(0,.05,-.06),d,.014);e=min(u,1-u,v,1-v);return p,(1.5 if e<.09 else .85)*(1.4 if abs(v-.5)<.05 else 1)
        k.grid(plate,10,11,s.metal*.7,rough=.35,around=V3(0,1.45,-.95))
    def load(s,k,y0,z0):
        # A keg on each side, hooped with iron.
        for sd in(-1,1):
            c=push((0,s.cy+.04,z0+.44),(sd,.08,0),.07);a=c-V3(0,0,.15);b=c+V3(0,0,.15)
            def keg(p,c=c):
                r=np.linalg.norm((p-c)[...,:2],axis=-1);z=p[...,2]-c[2];return smax(r-(.125-.9*z*z),np.abs(z)-.155,.01)
            def wood(V,N,c=c):
                z=V[:,2]-c[2];hoop=(np.abs(np.abs(z)-.09)<.016);a=np.arctan2(V[:,1]-c[1],V[:,0]-c[0]);w=np.tile(C('6a4526'),(len(V),1))*(.8+.25*np.sin(a*14))[:,None];return mix(w,s.metal*.7,hoop*1.)
            k.solid(keg,c-.19,c+.19,.0145,900,wood,.55)
            for dz in(-.1,.1):
                top=push((0,s.cy,c[2]+dz),(sd*1.1,1,0),.012);A=np.linspace(-.5,3.3,10);k.strap([top]+[c+V3(sd*.13*np.sin(a),.13*np.cos(a),dz) for a in A],.014,[(sd*.6,1,0)]+[(sd*np.sin(a),np.cos(a),0) for a in A],BLACK)
        yb=push((0,s.cy,z0+.45),(0,1,0),0)[1]+.085;c=V3(0,yb,z0+.45)
        k.solid(lambda p:smax(np.linalg.norm((p-c)[...,1:],axis=-1)-.085,np.abs(p[...,0])-.24,.02),c-(.28,.12,.12),c+(.28,.12,.12),.016,500,lambda V,N:np.tile(C('5a4a38'),(len(V),1))*(.8+.3*np.sin(V[:,0]*60))[:,None],.95)
    def make(s):
        s.body((-.48,.03,-1.34),(.48,1.86,1.0),.0155,11500);s.feet(lambda p,sd,b:hoofed(s,p,sd,b,.06,.09),lambda V,N:np.tile(C('1c1613'),(len(V),1)));s.eyes((.088,1.575,-1.03),.021);s.horns()
        def beard(V,F,K):
            for i in range(60):
                sd=rng.choice([-1,1]);p=V3(sd*rng.random()*.05,1.3-.02*rng.random(),-1.06-.1*rng.random());L=rng.uniform(.16,.3)
                ribbon(V,F,K,[p+V3(sd*.02*u,-L*u,.05*u*u+.012*np.sin(u*5+i)) for u in np.linspace(0,1,6)],.016,(sd*.4,.1,-1),MID*rng.uniform(.7,1.5))
        s.locks('Hair',beard,lambda V:s.weights(V,'head'));s.tack()

# -------------------------------------------------------------- great cat
class Cat(Beast):
    J=joints(dict(hips=(0,1.1,.56),spine=(0,1.12,.12),chest=(0,1.12,-.38),neck=(0,1.18,-.66),neck2=(0,1.32,-.82),head=(0,1.46,-.96),tail=(0,1.14,.94),tail2=(0,.98,1.3),tail3=(0,.8,1.66)),
        ((.19,.94,-.5),(.19,.4,-.49),(.19,.12,-.5)),((.19,.96,.54),(.18,.4,.84),(.18,.12,.7)))
    muzzle=(0,1.34,-1.36);girth=.95;cy=1.02;seat=0.;wide=.94;half=.31;low=.72;crest=(0,1.46,-.46);tail_z=1;rough=.7
    leather=C('5c3a22');metal=BONE;trim=V3(2.2,2.2,2.2);drape=1.35;studs=(3,6,9,12,15,18,21);cantle=.17
    def whole(s,p):
        d=chain(p,[(0,1.03,.42,.275),(0,1.03,.08,.27),(0,1.0,-.36,.315)],.2,(.86,1,1));d=smin(d,ball(p,(0,1.08,.56),(.23,.23,.32)),.12)
        d=smin(d,ball(p,(0,1.2,-.4),(.13,.13,.26)),.12);d=smin(d,ball(p,(0,.98,-.6),(.2,.25,.17)),.1)
        d=smin(d,chain(p,[(0,1.1,-.52,.235),(0,1.28,-.74,.178),(0,1.42,-.9,.155)],.1,(.92,1,1)),.12)
        for sd in(-1,1):
            x=sd*.19
            d=smin(d,ball(p,(sd*.19,1.12,-.46),(.1,.2,.15)),.08)
            f=chain(p,[(x,1.04,-.5,.155),(x,.8,-.46,.115),(x,.6,-.47,.083),(x,.42,-.49,.066),(x,.2,-.48,.06)],.06);f=smin(f,ball(p,(x,.7,-.41),(.05,.06,.05)),.05);f=smin(f,cone(p,(x,.2,-.48),(x,.075,-.52),.06,.068),.03);d=smin(d,s.paw(p,f,x,-.565),.07)
            x=sd*.18;g=chain(p,[(sd*.15,1.04,.56,.21),(sd*.19,.82,.44,.155),(x,.6,.62,.09),(x,.42,.82,.054)],.09);g=smin(g,ball(p,(x,.41,.83),(.045,.06,.055)),.03);g=smin(g,chain(p,[(x,.38,.815,.05),(x,.18,.74,.055),(x,.08,.7,.064)],.03),.03);d=smin(d,s.paw(p,g,x,.625),.07)
            d=smax(d,-ball(p,(sd*.36,.82,.14),(.12,.2,.16)),.1)
        d=smin(d,chain(p,[(0,1.13,.86,.085),(0,1.06,1.12,.056),(0,.95,1.34,.052),(0,.8,1.66,.05),(0,.8,1.9,.052),(0,.9,2.08,.044)],.04),.07)
        return smin(d,1.22*s.skull((p-s.PIV)/1.22+s.PIV),.06)
    PIV=V3(0,1.44,-.93)
    def big(s,P):return (P-s.PIV)/1.22+s.PIV
    def paw(s,p,f,x,z):
        f=smin(f,ball(p,(x,.055,z+.02),(.075,.06,.1)),.03)
        for i in(-1.5,-.5,.5,1.5):f=smin(f,ball(p,(x+i*.036,.042,z-.065+.012*abs(i)),(.024,.04,.042)),.012)
        return smax(f,-p[...,1],.008)
    def skull(s,p):
        h=ball(p,(0,1.49,-1.0),(.155,.15,.175));h=smin(h,ball(p,(0,1.545,-1.05),(.115,.09,.12)),.05)
        # Bridge of the nose, muzzle, chin.
        h=smin(h,chain(p,[(0,1.545,-1.12,.06),(0,1.49,-1.23,.05),(0,1.455,-1.295,.042)],.03),.04)
        for sd in(-1,1):
            h=smin(h,ball(p,(sd*.1,1.44,-1.03),(.075,.095,.11)),.05)          # cheeks
            h=smin(h,ball(p,(sd*.043,1.415,-1.265),(.058,.05,.068)),.022)       # pads of the whiskers
            h=smin(h,ball(p,(sd*.078,1.548,-1.13),(.04,.024,.045)),.022)        # brow
            h=smax(h,-ball(p,(sd*.082,1.51,-1.172),(.03,.019,.026)),.012)      # eye
            h=smax(h,-ball(p,(sd*.021,1.443,-1.342),(.011,.008,.015)),.006)
            a=V3(sd*.112,1.6,-.97);e=ball(p,a+(sd*.01,.045,0),(.06,.075,.026));e=smax(e,-ball(p,a+(sd*.01,.045,-.026),(.04,.056,.02)),.01);h=smin(h,e,.025)
        h=smin(h,ball(p,(0,1.352,-1.235),(.062,.036,.07)),.02);h=smin(h,ball(p,(0,1.455,-1.318),(.032,.02,.02)),.01)
        h=smax(h,-cone(p,(-.07,1.38,-1.25),(-.01,1.388,-1.335),.007,.006),.006);h=smax(h,-cone(p,(.07,1.38,-1.25),(.01,1.388,-1.335),.007,.006),.006)
        return smax(h,-cone(p,(0,1.39,-1.345),(0,1.435,-1.345),.005,.005),.005)
    def paint(s,P,N):
        x,y,z=P.T;t=.5+.05*np.sin(z*8)*np.sin(y*10);t+=.45*st(.0,.8,-N[:,1])*(y>.62)*(z>-.9);t+=.12*st(.7,.15,y)*(y<.7)
        t-=.12*st(.4,.95,N[:,1])
        O=P;P=s.big(P);x,y,z=P.T;head=st(-.96,-1.04,z)
        for sd in(-1,1):
            t=np.maximum(t,.95*near(P,(sd*.045,1.4,-1.29),.055,.03));t=np.maximum(t,.8*near(P,(sd*.08,1.57,-1.15),.022,.025))
            t=np.minimum(t,1-.98*near(P,(sd*.082,1.51,-1.17),.028,.012));t=np.where((y>1.6)*(N[:,2]>-.1)*(np.abs(x)>.07),.06,t)
        t=np.maximum(t,.95*near(P,(0,1.34,-1.24),.05,.03));t=np.minimum(t,1-.8*near(P,(0,1.456,-1.33),.024,.01));mouth=near(P,(0,1.385,-1.32),.012,.01)*(np.abs(x)<.06);t=np.minimum(t,1-.9*mouth)
        t=np.minimum(t,1-.55*near(P,(0,1.62,-1.02),.02,.03)*head);return np.where(O[:,2]>1.84,.04,t)
    def bridle(s,k):
        # No bit: a collar of plaited hide, with the reins tied to it.
        for g,w in((.002,.034),(.012,.014)):s.loop(k,(0,1.27,-.74),(0,.62,-.78),(0,1,.6),g,w,s.leather if g<.01 else s.metal*.8,30,.5)
        for sd in(-1,1):
            d=push((0,1.27,-.76),(sd,-.12,-.35),.012);s.ring=abs(d);s.ring[1:]=d[1:]
            k.solid(lambda p,d=d:np.abs(np.linalg.norm((p-d)[...,1:],axis=-1)-.034)+np.abs(p[...,0]-d[0])-.01,d-.055,d+.055,.007,200,lambda V,N:np.tile(IRON,(len(V),1)),.35);yield sd,d
        for i in range(9):
            a=-1.0+i*.25;d=push((0,1.22,-.76),(np.sin(a),-.75*np.cos(a),-.66*np.cos(a)),.012);k.solid(lambda p,d=d:cone(p,d,d+V3(np.sin(a)*.02,-.085,-.03),.014,.003),d-(.05,.12,.07),d+(.05,.03,.05),.008,50,lambda V,N:np.tile(BONE,(len(V),1)),.5)
    def load(s,k,y0,z0):
        # Rolled furs behind the seat, a horn on the side.
        yb=push((0,s.cy,z0+.43),(0,1,0),0)[1]+.08;c=V3(0,yb,z0+.43)
        k.solid(lambda p:smax(np.linalg.norm((p-c)[...,1:],axis=-1)-.088-.008*np.sin(p[...,0]*45),np.abs(p[...,0])-.27,.03),c-(.32,.13,.13),c+(.32,.13,.13),.016,700,lambda V,N:np.tile(C('7a6248'),(len(V),1))*(.7+.4*np.sin(V[:,0]*90)*np.sin(V[:,1]*80))[:,None],.97)
        for x in(-.15,.15):
            A=np.linspace(0,2*np.pi,13);k.strap([c+V3(x,.1*np.cos(a),.1*np.sin(a)) for a in A],.013,[(0,np.cos(a),np.sin(a)) for a in A],BLACK)
        q=[push((0,s.cy,z0+.36),(1,.2,0),.05)];q+= [q[0]+V3(.02,-.08,.08),q[0]+V3(.02,-.12,.18),q[0]+V3(.0,-.1,.28)]
        k.solid(lambda p:chain(p,[(*q[0],.042),(*q[1],.033),(*q[2],.022),(*q[3],.006)],.02),np.min(q,0)-.07,np.max(q,0)+.07,.012,320,lambda V,N:mix(np.tile(BONE,(len(V),1)),BLACK,st(q[1][2],q[3][2],V[:,2])),.4)
    def make(s):
        s.body((-.42,-.01,-1.52),(.42,1.86,2.16),.0145,13000)
        def claw(p,sd,b):
            j=s.J['heel_r' if b else 'fetlock_r'][0];z=.56 if b else -.63;d=None
            for i in(-1.5,-.5,.5,1.5):
                a=V3(sd*j[0]+i*.036,.045,z-.03+.012*abs(i));e=cone(p,a,a+V3(0,-.03,-.03),.009,.002);d=e if d is None else np.minimum(d,e)
            return d
        VV=[];FF=[];who=[]
        for sd,m in((-1,'l'),(1,'r')):
            for b in(0,1):
                c=V3(sd*.185,.035,(.53 if b else -.66));v,n,q=H.mesh_of(lambda p:claw(p,sd,b),c-(.09,.045,.07),c+(.09,.045,.07),.006,200);o=sum(map(len,VV));FF+=[tuple(o+i for i in t) for t in q];VV.append(v);who+=[('heel_' if b else 'fetlock_')+m]*len(v)
        v=np.concatenate(VV);who=np.array(who);H.emit('Hooves',v,FF,np.tile(C('2a221c'),(len(v),1)),{k:(who==k)*1. for k in s.J},rough=np.full(len(v),.3))
        c=(V3(.082,1.511,-1.158)-s.PIV)*1.22+s.PIV;s.eyes(c,.0275,slit=V3(.42,.05,-.9))
        def fur(V,F,K):
            # Whiskers.
            for i in range(14):
                sd=-1 if i%2 else 1;p=(V3(sd*.07,1.42-.012*(i//4),-1.28+.012*(i%5))-s.PIV)*1.22+s.PIV;ribbon(V,F,K,[p,p+V3(sd*.09,.004,.02),p+V3(sd*.17,-.02-.008*(i%4),.05)],.0032,(0,1,0),LIGHT*1.6,.003)
        s.locks('Hair',fur,lambda V:s.weights(V,'head'));s.tack()

# --------------------------------------------------------- horse of bones
class Bones(Beast):
    J=HORSE;muzzle=(0,1.7,-1.66);girth=1.;cy=1.25;seat=-.02;wide=1.;half=.355;low=.93;crest=(0,1.84,-.42);rough=.6
    breast=False;leather=C('2c2326');metal=C('6a6468');trim=V3(2.2,2.2,2.2);fringe=.2;drape=1.9;plated=1.;studs=(3,8,12,16,21);cantle=.32
    def hull(s,p):return s.flesh(p)
    def bitten(s,p):return smin(s.flesh(p),ball(p,(0,1.73,-1.6),(.062,.05,.05)),.02)
    def flesh(s,p):
        d=chain(p,[(0,1.29,.45,.31),(0,1.25,.1,.33),(0,1.26,-.35,.32)],.2,(.86,1,1));d=smin(d,ball(p,(0,1.42,.6),(.24,.22,.32)),.12)
        d=smin(d,ball(p,(0,1.2,-.62),(.2,.25,.16)),.12);d=smin(d,ball(p,(0,1.55,-.4),(.08,.12,.3)),.12)
        d=smin(d,chain(p,[(0,1.42,-.55,.2),(0,1.66,-.8,.13),(0,1.88,-.99,.1),(0,2.08,-1.13,.09)],.1,(.7,1,1)),.12)
        return smin(d,s.head(p),.05)
    def head(s,p):
        d=chain(p,[(0,2.15,-1.17,.1),(0,2.06,-1.3,.098),(0,1.92,-1.46,.066),(0,1.79,-1.6,.05)],.05,(.8,1,1))
        for sd in(-1,1):
            d=smin(d,cone(p,(sd*.05,2.0,-1.14),(sd*.035,1.74,-1.52),.034,.028),.02);d=smin(d,ball(p,(sd*.05,2.02,-1.14),(.03,.09,.06)),.03);d=smin(d,cone(p,(sd*.085,2.09,-1.24),(sd*.07,1.98,-1.42),.02,.022),.025)
            d=smax(d,-ball(p,(sd*.082,2.12,-1.31),(.042,.044,.05)),.012);d=smax(d,-ball(p,(sd*.03,1.835,-1.62),(.018,.05,.03)),.012);d=smax(d,-ball(p,(sd*.075,1.97,-1.28),(.03,.035,.07)),.02)
            d=smin(d,cone(p,(sd*.055,2.24,-1.13),(sd*.075,2.34,-1.15),.02,.006),.02)
        # Teeth between the jaws.
        gap=cone(p,(-.09,1.735,-1.6),(.09,1.735,-1.6),.016,.016);d=smax(d,-gap,.008)
        for i in range(5):
            for sd in(-1,1):
                a=V3(sd*(.012+.009*i),1.76+.012*i,-1.635+.032*i);d=np.minimum(d,cone(p,a,a+V3(0,-.045,.01),.009,.007))
        return d
    def whole(s,p):
        d=s.head(p)
        # The spine, one knot after another.
        S=[(0,1.55,.92),(0,1.58,.6),(0,1.56,.2),(0,1.58,-.2),(0,1.58,-.48),(0,1.66,-.72),(0,1.86,-.95),(0,2.08,-1.12)];S=[V3(*q) for q in S]
        L=[0];[L.append(L[-1]+np.linalg.norm(b-a)) for a,b in zip(S,S[1:])];n=26
        at=lambda u:V3(*[np.interp(u*L[-1],L,[q[i] for q in S]) for i in range(3)]);K=[at(i/(n-1)) for i in range(n)]
        for i,q in enumerate(K):
            big=.046 if q[2]<-.6 else .038;d=smin(d,ball(p,q,(big,big*.9,big*.9)),.02);w=at(min(1,i/(n-1)+.01))-at(max(0,i/(n-1)-.01));w/=np.linalg.norm(w);u=V3(0,-w[2],w[1]);u=u if u[1]>0 else -u
            d=smin(d,cone(p,q,q+u*(.13 if -.55<q[2]<-.1 else .075),.018,.012),.02)
        # Ribs: hoops that open under the chest.
        for i in range(10):
            z=-.5+.085*i;r=.29-.012*abs(i-4);dn=.52-.022*max(0,i-4)**1.5
            for sd in(-1,1):
                R=[(sd*.03,1.55,z,.021)]
                for a in np.linspace(.35,2.55 if i<8 else 1.9,8):R.append((sd*r*np.sin(a)*(.98 if a<1.6 else 1),1.28+(dn*.5)*np.cos(a),z+.1*(1-np.cos(a))*.6,.0175))
                d=smin(d,chain(p,R,.01),.012)
        d=smin(d,chain(p,[(0,1.0,-.56,.036),(0,.985,-.2,.03),(0,1.02,.1,.022)],.02),.03)
        for sd in(-1,1):
            # Shoulder blade, hip bone.
            b=np.maximum(np.abs(p[...,0]-sd*(.235-.12*(p[...,1]-1.2)))-.012,ball(p,(sd*.2,1.38,-.44),(.3,.2,.1)));d=smin(d,b,.025);d=smin(d,cone(p,(sd*.19,1.56,-.38),(sd*.21,1.14,-.5),.02,.032),.02)
            d=smin(d,chain(p,[(sd*.04,1.56,.4,.035),(sd*.2,1.5,.42,.04),(sd*.2,1.28,.52,.045),(sd*.1,1.34,.82,.034),(sd*.03,1.46,.86,.03)],.03),.03)
            x=sd*.185
            for q in([(sd*.2,1.14,-.5,.046),(x,.98,-.44,.034),(x,.7,-.5,.044)],[(x,.62,-.5,.04),(x,.45,-.485,.027),(x,.25,-.48,.036)],[(x,.18,-.49,.034),(x,.09,-.53,.036)],[(x*1.12,.94,-.4,.02),(x*1.08,.72,-.46,.014)]):d=smin(d,chain(p,q,.03),.018)
            x=sd*.18
            for q in([(sd*.2,1.26,.52,.052),(sd*.21,1.0,.42,.04),(sd*.2,.94,.44,.054)],[(sd*.2,.92,.46,.046),(x,.8,.62,.032),(x,.7,.77,.042)],[(x,.76,.85,.028),(x,.66,.8,.043),(x,.45,.755,.029),(x,.25,.735,.037)],[(x,.18,.72,.035),(x,.09,.68,.037)]):d=smin(d,chain(p,q,.03),.018)
        d=smin(d,chain(p,[(0,1.54,.9,.03),(0,1.4,1.03,.022),(0,1.2,1.1,.012)],.02),.03)
        return d
    def paint(s,P,N):
        x,y,z=P.T;t=.62+.2*np.sin(x*31+z*23)*np.sin(y*27+z*11);t-=.3*st(.6,.05,y)
        for sd in(-1,1):t=np.minimum(t,1-near(P,(sd*.07,2.12,-1.3),.04,.02));t=np.minimum(t,1-near(P,(sd*.03,1.835,-1.61),.03,.02))
        return t
    def bridle(s,k):
        for r in H.bridle(k):s.ring=abs(r[1]);s.ring[1:]=r[1][1:];yield r
    def load(s,k,y0,z0):
        # A bell without a clapper, tied behind the seat.
        for sd in(-1,1):
            c=push((0,s.cy,z0+.42),(sd,.15,0),.09);k.solid(lambda p,c=c:smax(np.abs(cone(p,c+V3(0,.07,0),c-V3(0,.08,0),.04,.085))-.008,p[...,1]-(c[1]+.12)+0*p[...,0],.01),c-.17,c+.17,.013,620,lambda V,N:np.tile(C('5a4a34'),(len(V),1))*(.7+.4*np.sin(V[:,1]*60))[:,None],.4)
            top=push((0,s.cy,z0+.42),(sd*.4,1,0),.02);k.strap([top,c+V3(0,.12,0)],.012,[(sd,1,0)]*2,BLACK)
    def make(s):
        s.body((-.46,.05,-1.74),(.46,2.4,1.16),.0135,15000);s.feet(lambda p,sd,b:H.hoof(p,sd,b),lambda V,N:np.tile(C('17131a'),(len(V),1)))
        # What burns inside: the eyes, the heart and the mane.
        VV=[];FF=[];who=[]
        for c,r,b in((V3(-.068,2.12,-1.29),V3(.024,.024,.024),'head'),(V3(.068,2.12,-1.29),V3(.024,.024,.024),'head'),(V3(0,1.32,-.22),V3(.13,.15,.24),'chest')):
            v,n,q=H.mesh_of(lambda p:ball(p,c,r),c-r*1.5,c+r*1.5,r.min()/4,260);o=sum(map(len,VV));FF+=[tuple(o+i for i in t) for t in q];VV.append(v);who+=[b]*len(v)
        v=np.concatenate(VV);who=np.array(who);H.emit('Glow',v,FF,np.ones((len(v),3)),{k:(who==k)*1. for k in s.J},rough=np.full(len(v),1.))
        s.mane()
        H.whole=s.hull;s.tack()
    def mane(s):
        # Flames in place of hair: they rise backwards. The tip is bright in
        # green, which moves it in the shader.
        V=[];F=[];K=[];n=0
        for i in range(64):
            t=rng.random();p=V3(rng.uniform(-.02,.02),1.7+.55*t,-.58-.56*t);L=rng.uniform(.2,.38);sd=rng.uniform(-1,1);b=len(V)
            ribbon(V,F,K,[p+V3(sd*.1*u*u+.02*np.sin(u*6+i),L*(.75*u),L*(.95*u+.3*u*u)) for u in np.linspace(0,1,6)],.03,(1,0,0),V3(1,1,1));n=len(V)
            for q in range(b,n):K[q]=V3((q-b)//4/5,1,1)
        for i in range(46):
            p=V3(rng.uniform(-.03,.03),1.52+rng.uniform(-.05,.02),.92);L=rng.uniform(.6,.95);sd=rng.uniform(-1,1);b=len(V)
            ribbon(V,F,K,[p+V3(sd*.14*u+.025*np.sin(u*7+i),.06*np.sin(u*3)-L*.85*u**1.5,L*.42*np.sin(min(1,u*1.3)*1.5)) for u in np.linspace(0,1,8)],.034,(1,0,0),V3(1,1,1))
            for q in range(b,len(V)):K[q]=V3((q-b)//4/7,1,1)
        V=np.array(V);W=s.weights(V);tail=np.arange(len(V))>=n;y=V[:,1];a=st(1.36,1.12,y);b=st(1.0,.76,y)
        for k in W:W[k]=np.where(tail,0,W[k])
        W['tail']=np.where(tail,1-a,0);W['tail2']=np.where(tail,a*(1-b),0);W['tail3']=np.where(tail,a*b,0)
        H.emit('Flame',V,F,np.array(K),W,rough=np.ones(len(V)))

ALL=dict(stag=Stag,ram=Ram,cat=Cat,bones=Bones)
if __name__=='__main__':
    for id in sys.argv[1:] or ALL:
        bpy.ops.wm.read_factory_settings(use_empty=True);s=ALL[id]();s.use();s.make()
        bpy.ops.export_scene.gltf(filepath=os.path.join(OUT,id+'.glb'),export_format='GLB',export_vertex_color='ACTIVE',export_all_vertex_colors=True,export_materials='PLACEHOLDER',export_animations=False)
        print(id);s.points()
