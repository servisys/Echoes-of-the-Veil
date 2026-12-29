# The first gear of a class: the steel of the warrior, the leather of the thief,
# the coat of the mage.
# The pieces are generated from pictures on a
# graphics card of our own (see assets/ASSETS.md) and arrive one by one, each
# as large as a unit: here they are laid on the bones of the hero, lightened,
# doubled where they come in pairs, painted on one picture and written as
# forged.glb, thief.glb or mage.glb, in the same form as the clothes of garb.py.
# usage: python forged.py <forged|thief|mage|warden|cleric|necro, or a name in PLAIN> <folder of the pieces> <garb.glb> <output folder>
import bpy,bmesh,io,sys
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from scipy.spatial import cKDTree
from PIL import Image
KIND,SOURCE,GARB,OUT=sys.argv[-4:]
I=np.interp
import os
BIG=int(os.environ.get('BIG','1'));SIZE=2048*BIG
# Zones of garb.gd: the plates take the dye of metal, the lining the dark one.
METAL,OWN,DARK=3,7,9
# The dye the warrior gives to metal, see garb.gd dyes_of: what is painted here
# is divided by it, so that he wears the tones chosen below.
DYE=(np.array([0xc4,0xc8,0xd0])/255)**1.65*.88
GOLD=np.array([1.05,.80,.48])
# The classes after the first six need no fit of their own: the pieces are
# measured and brought to the shape of the body (see fitted below). For each:
# busto: height of the belt and of the shoulder line in the generated piece,
# spalla: what lies behind this depth is a strap to cut, tris: triangles
# where fur needs more, fur: height from which its strands are welded, gem:
# violet is crystal and not steel, scar: box behind where dark marks are painted
# over and holes are closed, dark: how dark such a mark is, plate: everything that is not dark is metal, iron: pieces where grey is metal,
# bone: nothing is metal,
# wolf: a head on the shoulder made grey (half width, heights, how far it sticks out),
# puff: a shoulder that is a whole ball (place along the arm, height, size),
# apron: under the belt, how far the middle of the chest may stick out and for
# what half width, because a cloth of the game hangs in front of it, arma: height of the
# grip, scale and how far the grip is from the middle, gamba: where the calf is measured when fur or a cuff is
# wider than the leg, with its half width, and how light each piece is made (dark leather about .15).
PLAIN={
 'barbarian':dict(busto=(-.25,.30),spalla=.45,arma=(-.36,.80),gamba=(-.15,.10,.068),hue=1.,tint=(1.12,.93,.80),tris=dict(stivale=1900),fur=dict(stivale=.11),light=dict(busto=.27,spalla=.25,braccio=.24,stivale=.21,arma=.30),steel='arma'),
 'sorcerer':dict(busto=(-.25,.30),spalla=.32,gamba=(-.25,.02,.070),arma=(-.38,.62),gem=True,scar=(-.21,.21,-.24,.13),light=dict(busto=.34,spalla=.27,braccio=.25,stivale=.23,arma=.42),steel='arma'),
 'pack':dict(busto=(-.24,.30),spalla=.45,arma=(-.12,1.45),gamba=(-.2,.15,.074),wolf=(.22,.0,.5,.06),fur=dict(stivale=.3),hue=.95,light=dict(busto=.33,spalla=.30,braccio=.33,stivale=.30,arma=.28)),
 'paladin':dict(busto=(-.15,.32),spalla=.45,arma=(-.30,1.05),gamba=(-.15,.10,.070),plate=True,apron=(.150,.12),hue=1.,light=dict(busto=.42,spalla=.42,braccio=.44,stivale=.42,arma=.48)),
 'monk':dict(busto=(-.24,.30),spalla=.45,arma=(0,1.5),gamba=(-.15,.10,.080),stivale=.35,scar=(-.2,.2,-.2,.2),hue=1.1,light=dict(busto=.62,spalla=.60,braccio=.50,stivale=.46,arma=.24)),
 'bard':dict(busto=(-.25,.30),spalla=9,puff=(.215,1.425,.24),arma=(-.35,1.),hue=1.,light=dict(busto=.42,spalla=.42,braccio=.34,stivale=.30,arma=.42),steel='arma'),
 'druid':dict(busto=(-.27,.30),spalla=.45,arma=(-.05,1.40,-.01),hue=1.,light=dict(busto=.30,spalla=.29,braccio=.32,stivale=.26,arma=.36)),
 'hemomancer':dict(busto=(-.17,.30),spalla=.45,arma=(-.10,.68,.04),gamba=(-.2,.15,.080),hue=1.,light=dict(busto=.13,spalla=.12,braccio=.13,stivale=.125,arma=.34),steel='arma'),
 'weaver':dict(busto=(-.22,.30),spalla=.45,arma=(-.30,1.05),hue=.95,light=dict(busto=.52,spalla=.52,braccio=.52,stivale=.42,arma=.56),steel='arma spalla braccio'),
 'dreamer':dict(busto=(-.27,.30),spalla=.43,arma=(-.05,1.45),gem=True,hue=1.,light=dict(busto=.33,spalla=.33,braccio=.34,stivale=.30,arma=.34)),
 'puppeteer':dict(busto=(-.23,.30),spalla=.45,arma=(-.30,.64),gamba=(-.25,.0,.068),scar=(-.2,.2,-.2,.3),dark=.2,hue=.95,light=dict(busto=.50,spalla=.52,braccio=.50,stivale=.20,arma=.46),steel='arma'),
 'forgeman':dict(busto=(-.27,.30),spalla=.45,arma=(-.30,.86),gamba=(-.2,.15,.080),apron=(.150,.17),iron='busto stivale braccio',hue=1.,light=dict(busto=.28,spalla=.24,braccio=.27,stivale=.25,arma=.28),steel='arma spalla'),
 'ossuary':dict(busto=(-.22,.30),spalla=.41,arma=(-.25,.95,.075),gamba=(-.2,.15,.080),bone=True,tint=(1.10,.97,.83),light=dict(busto=.55,spalla=.50,braccio=.46,stivale=.26,arma=.50)),
 'mapmaker':dict(busto=(-.25,.31),spalla=.36,arma=(-.05,1.40),gamba=(-.25,.10,.075),hue=.8,light=dict(busto=.29,spalla=.29,braccio=.32,stivale=.29,arma=.38),steel='arma'),
 'warlock':dict(busto=(-.25,.30),spalla=.27,arma=(-.33,.62),light=dict(busto=.105,spalla=.13,braccio=.105,stivale=.10,arma=.34),steel='arma'),
}
# place on the picture (x, y, side) and tone
CELL={'forged':{'corazza2':(0,0,1024,(.74,.75,.80)),'spallaccio':(1024,0,1024,(.64,.65,.70)),'braccio':(0,1024,1024,(.56,.57,.62)),
 'gamba':(1024,1024,512,(.44,.45,.49)),'stivale':(1536,1024,512,(.60,.61,.66)),'spada':(1024,1536,480,(.80,.82,.88))},
 # Leather keeps its own colour: how much light it gets.
 'thief':{'busto':(0,0,1024,(1.35,1.28,1.5)),'spalla':(1024,0,1024,(.98,.90,1.10)),'braccio':(0,1024,1024,(1.4,1.35,1.5)),'stivale':(1024,1024,512,(1.05,1.05,.74)),'pugnale':(1536,1024,512,(1.1,1.1,1.15))},
 'mage':{'busto':(0,0,1024,1.),'spalla':(1024,0,1024,1.),'bastone':(0,1024,1024,1.1),'braccio':(1024,1024,512,1.),'stivale':(1536,1024,512,1.)},
 'cleric':{'busto':(0,0,1024,1.),'spalla':(1024,0,1024,1.),'braccio':(0,1024,1024,1.),'stivale':(1024,1024,512,1.),'mazza':(1536,1024,512,1.)},
 'warden':{'busto':(0,0,1024,1.),'spalla':(1024,0,1024,1.),'braccio':(0,1024,1024,1.),'stivale':(1024,1024,512,1.),'arco':(1536,1024,512,1.)},
 'necro':{'busto':(0,0,1024,1.),'spalla':(1024,0,1024,1.),'braccio':(0,1024,1024,1.),'stivale':(1024,1024,512,1.),'falce':(1536,1024,512,1.)},
 **{k:{'busto':(0,0,1024,1.),'spalla':(1024,0,1024,1.),'braccio':(0,1024,1024,1.),'stivale':(1024,1024,512,1.),'arma':(1536,1024,512,1.)} for k in PLAIN}}[KIND]
# The five pieces came in five blues and three golds: all are brought to these.
BLUE,BRASS=np.array([.115,.185,.46]),np.array([.80,.55,.22])
# What the cleric wears: ivory, the same on every piece, pale steel and gold.
IVORY,STEEL,GILT=np.array([.60,.575,.51]),np.array([.46,.47,.50]),np.array([.74,.54,.25])
# The leather of the ranger: moss and bark.
MOSS,BARK=np.array([.125,.185,.095]),np.array([.235,.150,.092])
# Black leather that the night does not swallow, and old bone.
PITCH,BONE,IRON,WOOD=np.array([.088,.098,.102]),np.array([.60,.54,.42]),np.array([.27,.29,.31]),np.array([.17,.095,.065])
CELL={k:(x*BIG,y*BIG,s*BIG,t) for k,(x,y,s,t) in CELL.items()}
WHITE=(1536*BIG,1536*BIG,512*BIG)

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=GARB)
arm=[x for x in bpy.data.objects if x.type=='ARMATURE'][0]
B=[b.name for b in arm.data.bones]
def ref(n):
    x=[x for x in bpy.data.objects if x.type=='MESH' and x.name.split('.')[0]==n][0]
    g=[y.name for y in x.vertex_groups]
    p=np.array([x.matrix_world@y.co for y in x.data.vertices]);w=np.zeros((len(p),len(B)))
    for i,y in enumerate(x.data.vertices):
        for k in y.groups:w[i,B.index(g[k.group])]=k.weight
    return p,w,[tuple(f.vertices) for f in x.data.polygons],np.array([x.matrix_world.to_3x3()@y.normal for y in x.data.vertices])
TOP,LEG,ARM,BUST=[ref(n) for n in('TopPlate','LegSlim','ArmBare','TopBare')]
for x in list(bpy.data.objects):
    if x is not arm:bpy.data.objects.remove(x)

def near(R,V):
    d,n=cKDTree(R[0]).query(V,k=8);w=1/(d+.01)**2;w/=w.sum(1,keepdims=True)
    return (R[1][n]*w[...,None]).sum(1)
def one(name):
    w=np.zeros(len(B));w[B.index(name)]=1;return w
def between(a,b,u):
    u=np.clip(u,0,1)[:,None];return one(a)*(1-u)+one(b)*u
# The middle of a tube along its length.
def centre(v,t):
    ts=np.linspace(-.44,.36,17);m=[]
    for a in ts:
        q=v[abs(v[:,2]-a)<.035];m.append((q.max(0)[:2]+q.min(0)[:2])/2)
    m=np.array(m);k=np.array([.25,.5,.25])
    m=np.array([np.convolve(np.pad(m[:,i],1,mode='edge'),k,'valid') for i in(0,1)]).T
    return np.c_[I(t,ts,m[:,0]),I(t,ts,m[:,1])]

# Where each piece goes. Left side, arms straight out, z up, the front towards -y.
def corazza(v,all_):
    k=I(v[:,2],[-.36,-.27],[1.09,1.]);x=abs(v[:,0])
    kx=np.where((v[:,2]>.12)&(x>.25),(.25+(x-.25)*.45)/np.maximum(x,.01),1)
    return np.c_[v[:,0]*.69*k*kx,v[:,1]*.64*k+I(v[:,2],[-.4,0,.4],[-.010,-.022,-.030]),v[:,2]*.640+1.218]
def spalla(v,all_):
    p=np.c_[-v[:,1]*.32+.205,v[:,0]*.385-.016,v[:,2]*.36+1.418]
    a=np.radians(26);x,z=p[:,0]-.16,p[:,2]-1.42
    return np.c_[x*np.cos(a)-z*np.sin(a)+.16,p[:,1],x*np.sin(a)+z*np.cos(a)+1.42]
def braccio(v,all_):
    t=v[:,2];d=v[:,:2]-centre(all_,t);r=np.hypot(*d.T)
    # The elbow came out with thorns: they are drawn in.
    top=I(t,[-.16,-.10,.16,.22],[9,.125,.125,9]);d=d*np.where(r>top,(top+(r-top)*.3)/np.maximum(r,1e-6),1)[:,None]
    X=I(t,[-.5,.05,.5],[.712,.438,.205]);s=I(t,[-.45,-.1,.05,.4],[.80,.80,.62,.54])
    cy=I(X,[.21,.36,.44,.55,.7],[-.016,-.020,-.022,-.024,-.022]);cz=I(X,[.21,.26,.36,.44,.55,.7],[1.378,1.374,1.377,1.380,1.384,1.384])
    return np.c_[X,cy-d[:,1]*s,cz-d[:,0]*s]
def gamba(v,all_):
    t=v[:,2];d=v[:,:2]-centre(all_,t);Z=I(t,[-.5,-.02,.5],[.10,.51,.885])
    sx=I(t,[-.45,-.15,0,.3],[.74,.70,.62,.59]);sy=I(t,[-.45,-.15,0,.3],[.76,.76,.72,.76])
    cx=I(Z,[.1,.3,.51,.72,.885],[.110,.111,.103,.096,.099]);cy=I(Z,[.1,.3,.51,.72,.885],[.066,.062,.028,-.013,-.005])
    return np.c_[cx+d[:,0]*sx,cy+d[:,1]*sy,Z]
def stivale(v,all_):
    k=I(v[:,2],[-.05,.2],[1.,.86])
    # A sabaton has no heel: the back sinks and its block is pressed flat.
    z=np.maximum(v[:,2]-I(v[:,1],[-.1,.2],[0,.075]),-.267)
    return np.c_[v[:,0]*.37*k+.108,(v[:,1]-.215)*.36*k+.0524,(z+.267)*.38]
def spada(v,all_):return np.c_[v[:,1]*1.25,v[:,0]*1.35,(.37-v[:,2])*1.25]

# The leather of the thief.
def busto(v,all_):
    x=abs(v[:,0]);k=I(v[:,2],[-.5,-.3,-.1,.2],[.68,.68,.66,.62])
    kx=np.where((v[:,2]>.12)&(x>.27),(.27+(x-.27)*.45)/np.maximum(x,.01),1)
    return np.c_[v[:,0]*k*kx,v[:,1]*.64+I(v[:,2],[-.5,-.1,.4],[-.012,-.012,-.030]),v[:,2]*.61+1.180]
def spallina(v,all_):
    p=np.c_[-v[:,1]*.25+.200,v[:,0]*.29-.018,v[:,2]*.27+1.418]
    a=np.radians(22);x,z=p[:,0]-.16,p[:,2]-1.42
    return np.c_[x*np.cos(a)-z*np.sin(a)+.16,p[:,1],x*np.sin(a)+z*np.cos(a)+1.42]
def bracciale(v,all_):
    t=v[:,2];d=v[:,:2]-centre(all_,t);X=I(t,[-.5,.5],[.692,.440]);s=I(t,[-.5,0,.5],[.50,.54,.50])
    return np.c_[X,I(X,[.44,.55,.7],[-.022,-.024,-.022])-d[:,1]*s,I(X,[.44,.55,.7],[1.380,1.384,1.384])-d[:,0]*s]
def stivalone(v,all_):
    z=v[:,2];k=I(z,[-.4,-.2,.5],[.46,.50,.50])
    return np.c_[v[:,0]*k+.114,v[:,1]*k-.045+I(z,[-.42,-.22,.1,.5],[0,.050,.050,.028]),(z+.5)*.46+.002]
def pugnale(v,all_):return np.c_[v[:,1]*.9,(v[:,0]+.045)*.72,(v[:,2]+.33)*.72]

# The coat of the mage.
def giubba(v,all_):
    z=v[:,2];kx=I(z,[-.5,-.3,-.16,.15,.35,.5],[.96,1.02,.96,.74,.67,.62]);ky=I(z,[-.5,-.3,-.16,.15,.35,.5],[1.24,1.22,1.02,.74,.68,.68])
    # Behind it stays under the cloak.
    ky=ky*np.where(v[:,1]>0,I(z,[-.35,-.2],[.64,1.]),1)
    return np.c_[v[:,0]*kx,v[:,1]*ky+I(z,[-.5,-.3,-.16,.15,.4,.5],[-.006,.018,.004,-.025,-.020,-.022]),I(z,[-.5,-.16,.36,.5],[.80,1.07,1.462,1.535])]
def mantellina(v,all_):
    # A saddle: it lies across the shoulder, one flap before and one behind.
    p=np.c_[v[:,0]*.25+.195,v[:,1]*.31-.018,I(v[:,2],[-.49,.05,.5],[1.27,1.450,1.525])]
    a=np.radians(20);x,z=p[:,0]-.16,p[:,2]-1.42
    return np.c_[x*np.cos(a)+z*np.sin(a)+.16,p[:,1],-x*np.sin(a)+z*np.cos(a)+1.42]
def polsino(v,all_):
    t=v[:,2];d=v[:,:2]-centre(all_,t);X=I(t,[-.424,.489],[.688,.446])
    return np.c_[X,I(X,[.44,.55,.7],[-.022,-.024,-.022])-d[:,1]*.52,I(X,[.44,.55,.7],[1.380,1.384,1.384])-d[:,0]*.37]
def stivaletto(v,all_):
    z=v[:,2];return np.c_[v[:,0]*.36+.114,v[:,1]*.30-.060+I(z,[-.35,-.1],[0,.055]),(z+.495)*.36+.002]
def bastone(v,all_):return np.c_[v[:,0]*1.55,v[:,1]*1.55,I(v[:,2],[-.469,.21,.5],[-.78,.68,1.10])]

# The breastplate of the cleric.
def usbergo(v,all_):
    z=v[:,2];x=abs(v[:,0]);kx=I(z,[-.5,-.3,-.15,.15,.35,.5],[1.02,1.0,.90,.72,.66,.62]);ky=I(z,[-.5,-.3,-.15,.1,.35,.5],[1.24,1.16,.94,.70,.68,.68])
    kx=kx*np.where((z>.05)&(x>.26),(.26+(x-.26)*.5)/np.maximum(x,.01),1)
    return np.c_[v[:,0]*kx,v[:,1]*ky+I(z,[-.5,-.15,.1,.4,.5],[.004,-.004,-.018,-.030,-.030]),I(z,[-.5,-.15,.36,.5],[.82,1.07,1.462,1.530])]
def spallone(v,all_):
    p=np.c_[-v[:,1]*.30+.200,v[:,0]*.345-.018,v[:,2]*.31+1.412]
    a=np.radians(30);x,z=p[:,0]-.16,p[:,2]-1.42
    return np.c_[x*np.cos(a)-z*np.sin(a)+.16,p[:,1],x*np.sin(a)+z*np.cos(a)+1.42]
def manica(v,all_):
    # Its sun looks outwards when the arm hangs.
    t=v[:,2];d=v[:,:2]-centre(all_,t);X=I(t,[-.5,.5],[.692,.440]);s=I(t,[-.5,-.3,0,.5],[.40,.46,.46,.42])
    return np.c_[X,I(X,[.44,.55,.7],[-.022,-.024,-.022])+d[:,0]*s,I(X,[.44,.55,.7],[1.380,1.384,1.384])-d[:,1]*s]
def schiniere(v,all_):
    z=v[:,2];k=I(z,[-.4,-.2,.5],[.37,.43,.42]);return np.c_[v[:,0]*np.maximum(k,.44)+.112,(v[:,1]-.175)*k+.056,(z+.5)*.46+.002]
def mazza(v,all_):return np.c_[-v[:,1]*1.1,v[:,0]*.95,(v[:,2]+.36)*1.08]

# The leather of the ranger.
def farsetto(v,all_):
    z=v[:,2];x=abs(v[:,0]);t=[-.5,-.3,-.09,.12,.33,.5];kx=I(z,t,[1.08,1.06,.98,.78,.72,.64]);ky=I(z,t,[1.30,1.24,1.10,.88,.86,.80])
    # Behind it stays under the cloak.
    ky=ky*np.where(v[:,1]>0,I(z,[-.3,-.1],[.66,1.]),1)
    kx=kx*np.where((z>.05)&(x>.24),(.24+(x-.24)*.5)/np.maximum(x,.01),1)
    return np.c_[v[:,0]*kx,v[:,1]*ky+I(z,t,[-.002,-.006,-.012,-.028,-.030,-.026]),I(z,[-.5,-.09,.36,.5],[.80,1.07,1.462,1.530])]
def pelliccia(v,all_):
    # This one looks behind: it is turned first.
    p=np.c_[v[:,1]*.26+.195,-v[:,0]*.315-.018,v[:,2]*.29+1.415]
    a=np.radians(28);x,z=p[:,0]-.16,p[:,2]-1.42
    return np.c_[x*np.cos(a)-z*np.sin(a)+.16,p[:,1],x*np.sin(a)+z*np.cos(a)+1.42]
def gambale(v,all_):
    z=v[:,2];return np.c_[v[:,0]*I(z,[-.4,-.2,.5],[.48,.56,.56])+.112,(v[:,1]-.09)*I(z,[-.4,-.2,.5],[.50,.52,.50])+.050,(z+.5)*.50+.002]
def arco(v,all_):
    # Slung across the back, over the quiver.
    a=np.radians(23.4);l,b=v[:,2]*1.22,v[:,1]*1.22
    return np.c_[.025+l*np.sin(a)+b*np.cos(a),.268+v[:,0]*1.1,1.215+l*np.cos(a)-b*np.sin(a)]

# Leather and bones of the necromancer.
def costole(v,all_):
    z=v[:,2];x=abs(v[:,0]);t=[-.5,-.35,-.19,.1,.33,.5];kx=I(z,t,[1.10,1.08,1.0,.80,.72,.64]);ky=I(z,t,[1.24,1.20,1.10,.84,.80,.78])
    ky=ky*np.where(v[:,1]>0,I(z,[-.35,-.19],[.68,1.]),1)
    kx=kx*np.where((z>.05)&(x>.24),(.24+(x-.24)*.5)/np.maximum(x,.01),1)
    return np.c_[v[:,0]*kx,v[:,1]*ky+I(z,t,[-.002,-.004,-.012,-.028,-.030,-.026]),I(z,[-.5,-.19,.355,.5],[.82,1.07,1.462,1.530])]
def scapola(v,all_):
    p=np.c_[-v[:,1]*.29+.195,v[:,0]*.30-.018,v[:,2]*.30+1.418]
    a=np.radians(30);x,z=p[:,0]-.16,p[:,2]-1.42
    return np.c_[x*np.cos(a)-z*np.sin(a)+.16,p[:,1],x*np.sin(a)+z*np.cos(a)+1.42]
def falce(v,all_):return np.c_[-v[:,1]*1.5,(v[:,0]+.19)*1.35,(v[:,2]+.5)*1.92-.84]

# Any other class. The shape of a chest that suits everybody: height, half
# width, depth before and behind.
SHAPE=np.array([(.82,.300,.235,.165),(.95,.238,.210,.140),(1.07,.176,.190,.100),(1.15,.176,.185,.112),(1.25,.190,.187,.125),(1.33,.190,.165,.122),(1.40,.198,.130,.104),(1.46,.186,.092,.060),(1.53,.075,.100,.042)])
def torso(v,all_):
    belt,top=PLAIN[KIND]['busto'];Z=lambda t:I(t,[-.5,belt,top,.5],[.82,1.07,1.455,1.535])
    ts=np.linspace(-.49,.49,29);m=[]
    for t in ts:
        q=all_[abs(all_[:,2]-t)<.03];m.append((np.percentile(abs(q[:,0]),98),np.percentile(q[:,1],7),np.percentile(q[:,1],93)))
    m=np.array(m);k=np.array([.25,.5,.25]);m=np.array([np.convolve(np.pad(m[:,i],1,mode='edge'),k,'valid') for i in range(3)]).T
    z=Z(v[:,2]);w,a,b=[I(v[:,2],ts,m[:,i]) for i in range(3)];W,F,B_=[I(z,SHAPE[:,0],SHAPE[:,i]) for i in(1,2,3)]
    X=v[:,0]*W/w;Y=-F+(v[:,1]-a)*(F+B_)/np.maximum(b-a,.05)
    if 'apron' in PLAIN[KIND]:
        far,half=PLAIN[KIND]['apron'];Y=np.where((abs(X)<half)&(z<1.045)&(Y<-far),-far+(Y+far)*.08,Y)
    return np.c_[X,Y,z]
def guard(v,all_):
    if 'puff' in PLAIN[KIND]:
        # Its band closes round the arm, its top looks towards the neck.
        x,z,k=PLAIN[KIND]['puff'];a=np.radians(28);q=v*k
        return np.c_[x+q[:,0]*np.sin(a)-q[:,2]*np.cos(a),-q[:,1]-.018,z+q[:,0]*np.cos(a)+q[:,2]*np.sin(a)]
    # The deep side of the shell looks towards -y and hangs on the arm.
    d=np.ptp(all_[:,1][all_[:,1]<PLAIN[KIND]['spalla']]);w=np.ptp(all_[:,0]);o=all_[:,1].min()+d/2
    # What adorns the right half of the piece ends up in front.
    p=np.c_[-(v[:,1]-o)*.225/d+.195,-v[:,0]*.268/w-.018,v[:,2]*.30+1.418]
    a=np.radians(30);x,z=p[:,0]-.16,p[:,2]-1.42
    return np.c_[x*np.cos(a)-z*np.sin(a)+.16,p[:,1],x*np.sin(a)+z*np.cos(a)+1.42]
def wrist(v,all_):
    t=v[:,2];c=centre(all_,all_[:,2]);ts=np.linspace(-.45,.45,10);e=np.hypot(*(all_[:,:2]-c).T)
    r=I(t,ts,[np.percentile(e[abs(all_[:,2]-a)<.06],70) for a in ts]);s=I(t,[-.5,-.2,.5],[.066,.064,.078])/r
    d=v[:,:2]-centre(all_,t);X=I(t,[-.5,.5],[.692,.440])
    return np.c_[X,I(X,[.44,.55,.7],[-.022,-.024,-.022])+d[:,0]*s,I(X,[.44,.55,.7],[1.380,1.384,1.384])-d[:,1]*s]
def boot(v,all_):
    lo,up,wide=PLAIN[KIND].get('gamba',(-.15,.35,.082));q=all_[(all_[:,2]>lo)&(all_[:,2]<up)];cy=(np.percentile(q[:,1],3)+np.percentile(q[:,1],97))/2
    H=PLAIN[KIND].get('stivale',.49);kx=wide/np.percentile(abs(q[:,0]),97);ky=.090/(np.percentile(q[:,1],97)-cy)
    foot=(all_[all_[:,2]<-.35][:,1]);kf=min(.30/np.ptp(foot),ky*1.1);z=v[:,2]
    s=I(z,[-.38,-.2],[0,1]);out=np.c_[v[:,0]*I(z,[-.4,-.2],[min(kx,.055/np.abs(all_[all_[:,2]<-.4][:,0]).max()),kx])+.112,(v[:,1]-cy)*(kf*(1-s)+ky*s)+.052,(z+.5)*H+.002]
    # The heel and the calf stay inside, whatever the shape of the boot.
    if v is not all_:
        whole=boot(all_,all_);h=np.linspace(.02,.46,23);back=np.array([np.percentile(whole[abs(whole[:,2]-a)<.02][:,1],97) if (abs(whole[:,2]-a)<.02).any() else .14 for a in h])
        need=I(h,[.02,.06,.10,.15,.20,.28,.36,.46],[.118,.133,.142,.148,.156,.160,.157,.150]);k=I(out[:,2],h,np.clip((need-.055)/np.maximum(back-.055,.02),1,2))
        out[:,1]=np.where(out[:,1]>.055,.055+(out[:,1]-.055)*k,out[:,1])
    return out
def held(v,all_):
    g,k,x=(*PLAIN[KIND]['arma'],0)[:3];return np.c_[-v[:,1]*k,(v[:,0]-x)*k,(v[:,2]-g)*k]

def shaft(V):
    c=np.clip((V[:,2]-.08)/.09,0,1)[:,None]
    return between('foot_l','ball_l',(-.075-V[:,1])/.05)*(1-c)+one('calf_l')*c
def trunk(V):
    W=near(TOP,V)
    for i,n in enumerate(B):
        if n.startswith(('upperarm','thigh','Head','lowerarm','calf')):W[:,i]=0
    W[W.sum(1)<1e-3]=one('pelvis')
    return W/W.sum(1,keepdims=True)
def foot(V):
    c=np.clip((V[:,2]-.11)/.07,0,1)[:,None]*.7
    return between('foot_l','ball_l',(-.075-V[:,1])/.05)*(1-c)+one('calf_l')*c
AXIS=lambda c,e:(e[0],e[1],c[2])
# file, name in the game, place, bones, triangles, what is inside (None: the
# axis of a tube, False: leave it).
SET={'forged':[('corazza2','TopForged',corazza,trunk,4400,lambda c,e:(0,0,c[2])),
 ('spallaccio','ShForged',spalla,lambda V:between('clavicle_l','upperarm_l',.24+np.clip((V[:,0]-.12)/.16,0,1)*.38),1500,lambda c,e:(c[0],c[1]*.5,-.35)),
 ('braccio','ArmForged',braccio,lambda V:between('upperarm_l','lowerarm_l',(V[:,0]-.415)/.046),2000,None),
 ('gamba','LegForged',gamba,lambda V:between('thigh_l','calf_l',(.535-V[:,2])/.05),1800,None),
 ('stivale','BootForged',stivale,foot,1400,False),
 ('spada','WpForged',spada,None,1300,False)],
 'thief':[('busto','TopThief',busto,trunk,4000,lambda c,e:(0,0,c[2])),
 ('spalla','ShThief',spallina,lambda V:between('clavicle_l','upperarm_l',.24+np.clip((V[:,0]-.12)/.16,0,1)*.38),1200,lambda c,e:(c[0],c[1]*.5,-.4)),
 ('braccio','CuffThief',bracciale,lambda V:np.tile(one('lowerarm_l'),(len(V),1)),1200,None),
 ('stivale','BootThief',stivalone,shaft,2000,False),
 ('pugnale','WpThief',pugnale,None,1100,False)],
 'mage':[('busto','TopMage',giubba,trunk,3800,lambda c,e:(0,0,c[2])),
 ('spalla','ShMage',mantellina,lambda V:between('clavicle_l','upperarm_l',.24+np.clip((V[:,0]-.12)/.16,0,1)*.38),1200,lambda c,e:(c[0],0,-.45)),
 ('braccio','CuffMage',polsino,lambda V:np.tile(one('lowerarm_l'),(len(V),1)),900,None),
 ('stivale','BootMage',stivaletto,shaft,1400,False),
 ('bastone','WpMage',bastone,None,2200,False)],
 'cleric':[('busto','TopCleric',usbergo,trunk,4200,lambda c,e:(0,0,c[2])),
 ('spalla','ShCleric',spallone,lambda V:between('clavicle_l','upperarm_l',.24+np.clip((V[:,0]-.12)/.16,0,1)*.38),1300,lambda c,e:(c[0],c[1]*.5,-.35)),
 ('braccio','CuffCleric',manica,lambda V:np.tile(one('lowerarm_l'),(len(V),1)),1000,None),
 ('stivale','BootCleric',schiniere,shaft,1900,False),
 ('mazza','WpCleric',mazza,None,1900,False)],
 'warden':[('busto','TopWarden',farsetto,trunk,4200,lambda c,e:(0,0,c[2])),
 ('spalla','ShWarden',pelliccia,lambda V:between('clavicle_l','upperarm_l',.24+np.clip((V[:,0]-.12)/.16,0,1)*.38),1800,lambda c,e:(c[0],-c[1]*.5,-.35)),
 ('braccio','CuffWarden',manica,lambda V:np.tile(one('lowerarm_l'),(len(V),1)),1200,None),
 ('stivale','BootWarden',gambale,shaft,1700,False),
 ('arco','BkWarden',arco,lambda V:np.tile(one('spine_03'),(len(V),1)),1000,False)],
 'necro':[('busto','TopNecro',costole,trunk,4600,lambda c,e:(0,0,c[2])),
 ('spalla','ShNecro',scapola,lambda V:between('clavicle_l','upperarm_l',.24+np.clip((V[:,0]-.12)/.16,0,1)*.38),1400,lambda c,e:(c[0],c[1]*.5,-.35)),
 ('braccio','CuffNecro',manica,lambda V:np.tile(one('lowerarm_l'),(len(V),1)),1300,None),
 ('stivale','BootNecro',gambale,shaft,1700,False),
 ('falce','WpNecro',falce,None,1900,False)],
 **{k:[('busto','Top'+k.title(),torso,trunk,3200,lambda c,e:(0,0,c[2])),
 ('spalla','Sh'+k.title(),guard,lambda V:between('clavicle_l','upperarm_l',.24+np.clip((V[:,0]-.12)/.16,0,1)*.38),1050,lambda c,e:(c[0],c[1]*.5,-.35)),
 ('braccio','Cuff'+k.title(),wrist,lambda V:np.tile(one('lowerarm_l'),(len(V),1)),800,None),
 ('stivale','Boot'+k.title(),boot,shaft,1050,False),
 ('arma','Wp'+k.title(),held,None,1300,False)] for k in PLAIN}}[KIND]

page={k:np.zeros((SIZE,SIZE,3),'uint8') for k in('color','normal','orm')}
x,y,s=WHITE
page['color'][y:y+s,x:x+s]=170;page['normal'][y:y+s,x:x+s]=(128,128,255);page['orm'][y:y+s,x:x+s]=(255,225,0)
def paint(name,mat):
    x,y,s,tone=CELL[name];node=next(n for n in mat.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
    def pic(key):
        # Walks back from the socket to the picture.
        todo=[node.inputs[key]];seen=0
        while todo and seen<40:
            seen+=1;k=todo.pop(0)
            for l in k.links:
                if l.from_node.type=='TEX_IMAGE':
                    im=l.from_node.image;return np.asarray(Image.open(io.BytesIO(im.packed_file.data)).convert('RGB').resize((s,s),Image.LANCZOS))
                todo+=list(l.from_node.inputs)
        raise SystemExit('no picture for '+key)
    raw=pic('Base Color').astype('float32')/255;hi=raw.max(2);sat=(hi-raw.min(2))/np.maximum(hi,.05)
    step=lambda a,b,v:(lambda t:t*t*(3-2*t))(np.clip((v-a)/(b-a),0,1))
    gold=(step(.28,.5,sat)*step(.2,.4,hi))[...,None]
    dye=np.array(tone)*(1-gold)+GOLD*gold
    if KIND=='forged':raw=raw*dye/DYE
    # The game shows a picture at 1.3 times its light, and near black is lost at night.
    elif KIND=='mage':
        blue=step(1.35,1.8,raw[...,2]/np.maximum(raw[...,0],.02))*step(.45,.65,sat);warm=step(1.2,1.6,raw[...,0]/np.maximum(raw[...,2],.02))*step(.40,.60,hi)
        for m,dye in((blue,BLUE),(warm,BRASS)):
            if (m>.5).any():
                rel=np.clip(hi/np.median(hi[m>.5]),.3,1.7)**.7;raw=raw*(1-m[...,None])+dye*rel[...,None]*m[...,None]
        if name=='bastone':raw=raw*(1-blue[...,None])+np.array([.22,.52,1.05])*(np.clip(hi/.55,.35,1.5)*blue)[...,None]
        raw=raw*tone
    elif KIND=='cleric':
        # Whites, steel and gold came out a little different on every piece.
        warm=step(.24,.42,sat)*step(.12,.25,hi)
        pale=IVORY if name!='stivale' else STEEL
        base=~(warm>.5)&(hi>.35);rel=np.clip(hi/np.median(hi[base]),.12,1.35)[...,None]
        side=np.clip(hi/max(np.median(hi[warm>.5]),.2),.25,1.6)[...,None]
        # Boot soles and the grip of the mace stay brown.
        brown=(step(.2,.35,sat)*(1-step(.30,.42,hi)))[...,None]
        new=pale*rel*(1-warm[...,None])+GILT*side*warm[...,None];raw=(new*(1-brown)+raw*brown)*tone
    elif KIND=='warden':
        green=step(1.08,1.35,raw[...,1]/np.maximum(raw[...,0],.02))*step(.10,.22,sat)
        # Buckles: pale and grey.
        bright=step(.30,.45,hi)*(1-step(.12,.25,sat));bright=bright*(name in('busto','stivale'))
        new=np.zeros_like(raw)
        for m,dye in((green,MOSS),(1-green,BARK)):
            if (m>.5).any():
                rel=np.clip(hi/max(np.median(hi[(m>.5)&(hi>.04)]),.05),.25,2.)**(.42 if dye is MOSS else .85);new+=dye*(rel*m)[...,None]
        raw=(new*(1-bright[...,None])+raw*bright[...,None])*tone
    elif KIND=='necro':
        bone=step(.26,.42,hi)*step(.05,.12,sat);wood=step(.35,.5,sat)*(1-bone)*(name=='falce');rest=np.clip(1-bone-wood,0,1)
        bright=rest*(name=='falce');new=np.zeros_like(raw)
        for m,dye,p in((bone,BONE,.9),(wood,WOOD,.8),(rest,IRON if name=='falce' else PITCH,.6)):
            if (m>.5).any():new+=dye*(np.clip(hi/max(np.median(hi[m>.5]),.02),.3,2.4)**p*m)[...,None]
        raw=new*tone
    elif KIND in PLAIN:
        # The hues stay, the light is brought to that of the other classes.
        want=PLAIN[KIND]['light'][name];mid=max(np.median(hi[hi>.02]),.02);gain=(want/mid)*(np.maximum(hi,.01)/mid)**-.15
        grey=raw.mean(2,keepdims=True);steady=step(.02,.09,hi)[...,None];raw=(grey+(raw-grey)*steady*PLAIN[KIND].get('hue',.85))*gain[...,None]*np.array(PLAIN[KIND].get('tint',(1,1,1)) if name not in PLAIN[KIND].get('steel','') else (1,1,1),'f')
        # What gets too bright is dimmed whole, or gold turns white.
        peak=raw.max(2,keepdims=True);raw=raw*np.where(peak>.45,(.45+(peak-.45)*.45)/np.maximum(peak,.01),1)
        gold=step(.30,.5,sat)*step(1.25,1.6,raw[...,0]/np.maximum(raw[...,2],.01))*step(1.6,2.4,hi/mid)*step(.45,.6,raw[...,1]/np.maximum(raw[...,0],.01))
        pale=(1-step(.12,.25,sat))*step(1.7,2.6,hi/mid)
        bright=np.maximum(gold,pale) if name not in PLAIN[KIND].get('steel','') else 1-step(.30,.5,sat)*(1-step(1.6,2.4,hi/mid))
        if PLAIN[KIND].get('plate'):bright=step(.14,.26,hi)*(1-step(.45,.6,sat)*(1-step(.38,.5,hi)))
        if name in PLAIN[KIND].get('iron',''):bright=np.maximum(bright,(1-step(.20,.32,sat))*step(.24,.34,hi))
        if PLAIN[KIND].get('bone'):bright=bright*0
        if PLAIN[KIND].get('gem'):bright=bright*(1-step(1.06,1.16,raw[...,2]/np.maximum(raw[...,1],.01)))
    # The light is raised, not the channels one by one, or black leather turns green.
    else:
        near=np.maximum(hi,.02)[...,None];grey=raw.mean(2,keepdims=True);raw=grey+(raw-grey)*step(.03,.12,hi)[...,None]
        raw=np.maximum(raw,.012)*near**-.25*np.array(tone)/1.3
    page['color'][y:y+s,x:x+s]=np.clip(raw,0,1)*255
    page['normal'][y:y+s,x:x+s]=pic('Normal');orm=pic('Roughness').copy();orm[...,0]=255
    if KIND!='forged':
        # Only what is pale is a buckle or a blade: the rest is leather, not steel.
        steel=bright if KIND in PLAIN or KIND in('warden','necro') else warm if KIND=='mage' else np.maximum(warm,(name=='stivale')*(1-brown[...,0])) if KIND=='cleric' else step(.10,.24,hi)*(1-step(.25,.5,sat));orm[...,2]=orm[...,2]*steel
        orm[...,1]=np.clip(np.maximum(orm[...,1],(1-steel)*125),0,185)
    page['orm'][y:y+s,x:x+s]=orm

def rig(o,W,right):
    for i,row in enumerate(np.argsort(-W,1)[:,:4]):
        r=W[i,row];r=r/r.sum()
        for k,x in zip(row,r):
            if x>.01:
                n=B[k][:-2]+'_r' if right and B[k].endswith('_l') else B[k]
                (o.vertex_groups.get(n) or o.vertex_groups.new(name=n)).add([i],float(x),'REPLACE')
def zone(me,z):
    c=me.color_attributes.new('Color','FLOAT_COLOR','POINT');c.data.foreach_set('color',np.tile([z/16,0,0,1.],len(me.vertices)).astype('f'))
def link(me,n):
    o=bpy.data.objects.new(n,me);bpy.context.scene.collection.objects.link(o);return o
# Dark cloth where the plates leave a gap, a little thinner than the body.
def lining(R,keep):
    f=[t for t in R[2] if keep(R[0][list(t)].mean(0))];used=sorted({i for t in f for i in t});at={i:k for k,i in enumerate(used)}
    V=(R[0]-R[3]*.014)[used];me=bpy.data.meshes.new('lining');me.from_pydata(V.tolist(),[],[[at[i] for i in t] for t in f])
    n=np.array([l.vertex_index for l in me.loops]);u=np.stack([(WHITE[0]+(100+V[n][:,0]*300)*BIG)/SIZE,1-(WHITE[1]+(200+V[n][:,2]*100)*BIG)/SIZE],1)
    me.uv_layers.new(name='UVMap').data.foreach_set('uv',u.astype('f').ravel());zone(me,DARK);o=link(me,'lining');rig(o,R[1][used],False);return [o]
LINE={**{'Top'+k.title():(BUST,lambda c:c[2]>1.40) for k in PLAIN},'TopNecro':(BUST,lambda c:c[2]>1.40),'TopWarden':(BUST,lambda c:c[2]>1.40),'TopCleric':(BUST,lambda c:c[2]>1.40),'TopMage':(BUST,lambda c:c[2]>1.40),'TopThief':(BUST,lambda c:c[2]>1.30),'TopForged':(BUST,lambda c:c[2]>1.36),'LegForged':(LEG,lambda c:c[2]>.78 or .42<c[2]<.60),'ArmForged':(ARM,lambda c:.14<abs(c[0])<.30 or .40<abs(c[0])<.48)}

def join(parts,name):
    for x in bpy.data.objects:x.select_set(x in parts)
    bpy.context.view_layer.objects.active=parts[0]
    if len(parts)>1:bpy.ops.object.join()
    o=parts[0];o.name=o.data.name=name;return o
out=[arm];total=0
for name,id_,fit,bones,count,mid in SET:
    if KIND in PLAIN:count=PLAIN[KIND].get('tris',{}).get(name,count)
    count=int(count*float(os.environ.get('MORE','1')))
    had=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=f'{SOURCE}/{name}.glb')
    new=[x for x in bpy.data.objects if x not in had];o=[x for x in new if x.type=='MESH'][0];me=o.data
    paint(name,me.materials[0])
    v=np.array([o.matrix_world@x.co for x in me.vertices])
    if KIND=='warden' and name=='busto':
        # A brown patch without a reason on the hem behind becomes leather like the rest.
        from PIL import ImageDraw
        x,y,s,_=CELL[name];mark=Image.new('L',(s,s));pen=ImageDraw.Draw(mark);uv=me.uv_layers[0].data
        for f in me.polygons:
            c=v[list(f.vertices)].mean(0)
            if c[1]>.03 and -.12<c[0]<.07 and -.475<c[2]<-.30:pen.polygon([(uv[l].uv[0]*s,(1-uv[l].uv[1])*s) for l in f.loop_indices],fill=255,outline=255)
        m=np.asarray(mark)>0;cell=page['color'][y:y+s,x:x+s];rust=m&(cell[...,0].astype(int)>cell[...,1]*1.02);cell[rust]=np.median(cell[m&~rust],0)
    if KIND in PLAIN and name=='busto' and 'scar' in PLAIN[KIND]:
        from PIL import ImageDraw,ImageFilter
        l_,r_,lo,up=PLAIN[KIND]['scar'];x,y,s,_=CELL[name];mark=Image.new('L',(s,s));pen=ImageDraw.Draw(mark);uv=me.uv_layers[0].data
        for f in me.polygons:
            c=v[list(f.vertices)].mean(0)
            if c[1]>.02 and l_<c[0]<r_ and lo<c[2]<up:pen.polygon([(uv[l].uv[0]*s,(1-uv[l].uv[1])*s) for l in f.loop_indices],fill=255,outline=255)
        m=np.asarray(mark)>0;cell=page['color'][y:y+s,x:x+s];lum=cell.max(2).astype(float);dark=m&(lum<np.median(lum[m])*PLAIN[KIND].get('dark',.72))
        dark=np.asarray(Image.fromarray((dark*255).astype('uint8')).filter(ImageFilter.MaxFilter(9)))>0;clean=m&~dark;cell[dark]=np.median(cell[clean],0)
        page['normal'][y:y+s,x:x+s][dark]=(128,128,255);page['orm'][y:y+s,x:x+s][dark]=np.median(page['orm'][y:y+s,x:x+s][m&~dark],0)
    if KIND in PLAIN and name=='spalla' and 'wolf' in PLAIN[KIND]:
        from PIL import ImageDraw,ImageFilter
        half,lo,up,out_=PLAIN[KIND]['wolf'];x,y,s,_=CELL[name];mark=Image.new('L',(s,s));pen=ImageDraw.Draw(mark);uv=me.uv_layers[0].data
        side=v[(abs(v[:,0])>half)&(abs(v[:,0])<half+.08)&(v[:,1]<.25)];hs=np.array([h for h in np.linspace(lo,up,9) if (abs(side[:,2]-h)<.05).sum()>5]);shell=[np.percentile(side[abs(side[:,2]-h)<.05][:,1],15) for h in hs]
        for f in me.polygons:
            c=v[list(f.vertices)].mean(0)
            if abs(c[0])<half and lo<c[2]<=up and c[1]<I(c[2],hs,shell)-out_:pen.polygon([(uv[l].uv[0]*s,(1-uv[l].uv[1])*s) for l in f.loop_indices],fill=255,outline=255)
        m=(np.asarray(mark.filter(ImageFilter.GaussianBlur(1)))/255.)[...,None];cell=page['color'][y:y+s,x:x+s];g=cell.mean(2,keepdims=True)*1.15*np.array([.96,1.,1.05])
        cell[:]=np.clip(cell*(1-m)+(cell*.12+g*.88)*m,0,255)
    o.parent=None;o.matrix_world.identity()
    me.vertices.foreach_set('co',v.astype('f').ravel());me.update();bpy.context.view_layer.objects.active=o
    for x in bpy.data.objects:x.select_set(x is o)
    if me.has_custom_normals:bpy.ops.mesh.customdata_custom_splitnormals_clear()
    b=bmesh.new();b.from_mesh(me);bmesh.ops.remove_doubles(b,verts=b.verts,dist=.006 if id_=='ShWarden' else 1e-5);b.normal_update()
    if KIND in PLAIN and name in PLAIN[KIND].get('fur',{}):bmesh.ops.remove_doubles(b,verts=[x for x in b.verts if x.co.z>PLAIN[KIND]['fur'][name]],dist=.02);b.normal_update()
    if id_=='ShNecro':bmesh.ops.delete(b,geom=[x for x in b.verts if x.co.y>.165],context='VERTS')
    if KIND in PLAIN and name=='spalla':bmesh.ops.delete(b,geom=[x for x in b.verts if x.co.y>PLAIN[KIND]['spalla']],context='VERTS')
    if KIND in PLAIN and name=='stivale':
        # The lining of the shaft would come through the wall once simplified:
        # it goes, but for the rim that is seen from above.
        tree=BVHTree.FromBMesh(b);c=np.array([f.calc_center_median() for f in b.faces]);e=centre(v,c[:,2]);dead=[]
        for f,p,q in zip(list(b.faces),c,e):
            r=Vector((p[0]-q[0],p[1]-q[1],0)).normalized()
            if -.28<p[2]<.38 and f.normal.dot(r)<-.2 and tree.ray_cast(Vector(p)+r*.002,r,.12)[0] is not None:dead.append(f)
        bmesh.ops.delete(b,geom=dead,context='FACES')
    if mid is not False:
        # Nobody sees the inside of a shell that is worn.
        tree=BVHTree.FromBMesh(b);c=np.array([f.calc_center_median() for f in b.faces]);e=centre(v,c[:,2]) if mid is None else np.zeros((len(c),2));dead=[]
        for f,p,q in zip(list(b.faces),c,e):
            r=Vector(p-np.array((mid or AXIS)(p,q))).normalized()
            if f.normal.dot(r)<-.35 and tree.ray_cast(Vector(p)+r*.003,r,.12)[0] is not None:dead.append(f)
        bmesh.ops.delete(b,geom=dead,context='FACES')
    if KIND in PLAIN and name=='busto' and 'scar' in PLAIN[KIND]:
        # A panel just under the cloth of the back closes its holes.
        l_,r_,lo,up=PLAIN[KIND]['scar'];tree=BVHTree.FromBMesh(b);X=np.linspace(l_,r_,15);Z=np.linspace(lo,up,13)
        Y=np.array([[(lambda h:h[0].y if h[0] and h[0].y>0 else np.nan)(tree.ray_cast(Vector((a,1,c)),Vector((0,-1,0)))) for a in X] for c in Z])
        for row in Y:k=np.isfinite(row);row[:]=I(X,X[k],row[k])
        g=[[b.verts.new((a,Y[j,i]-.010,c)) for i,a in enumerate(X)] for j,c in enumerate(Z)];lay=b.loops.layers.uv.active
        cell=page['color'][CELL[name][1]:,CELL[name][0]:][:CELL[name][2],:CELL[name][2]].astype(int);t=np.percentile(cell[clean],65,0);yy,xx=np.nonzero(clean);w=abs(cell[clean]-t).sum(1).argmin();s=CELL[name][2]
        for j in range(12):
            for i in range(14):
                f=b.faces.new((g[j][i+1],g[j][i],g[j+1][i],g[j+1][i+1]));f.smooth=True
                for l in f.loops:l[lay].uv=((xx[w]+.5)/s,1-(yy[w]+.5)/s)
        b.normal_update()
    b.to_mesh(me);b.free()
    d=o.modifiers.new('d','DECIMATE');d.ratio=min(1,count/len(me.polygons));bpy.ops.object.modifier_apply(modifier='d');me=o.data
    if len(me.polygons)>count*1.3:
        # Fur stops the first pass halfway.
        d=o.modifiers.new('d','DECIMATE');d.decimate_type='COLLAPSE';d.ratio=count/len(me.polygons);bpy.ops.object.modifier_apply(modifier='d');me=o.data
    print('  ',name,len(me.polygons))
    V=fit(np.array([x.co for x in me.vertices]),v);me.vertices.foreach_set('co',V.astype('f').ravel());me.update()
    if KIND in PLAIN and name=='spalla':me.flip_normals()
    x,y,s,_=CELL[name];n=len(me.loops);u=np.zeros(n*2,'f');lay=me.uv_layers[0];lay.data.foreach_get('uv',u);u=np.clip(u.reshape(-1,2),.002,.998)
    lay.data.foreach_set('uv',np.c_[(x+u[:,0]*s)/SIZE,1-(y+(1-u[:,1])*s)/SIZE].astype('f').ravel());lay.name='UVMap'
    for p in me.polygons:p.use_smooth=True
    me.materials.clear()
    for a in list(me.color_attributes):me.color_attributes.remove(a)
    zone(me,METAL if KIND=='forged' else OWN)
    for z in new:
        if z is not o:bpy.data.objects.remove(z)
    parts=[o]
    if bones:
        W=bones(V)
        if not id_.startswith(('Top','Bk')):
            r=link(me.copy(),'right');b=bmesh.new();b.from_mesh(r.data)
            for z in b.verts:z.co.x*=-1
            bmesh.ops.reverse_faces(b,faces=b.faces);b.to_mesh(r.data);b.free();rig(r,W,True);parts.append(r)
        rig(o,W,False)
        if id_ in LINE:parts+=lining(*LINE[id_])
    o=join(parts,id_);o.data.update()
    if bones:o.parent=arm;o.modifiers.new('a','ARMATURE').object=arm
    out.append(o);total+=len(o.data.loop_triangles) or sum(len(p.vertices)-2 for p in o.data.polygons);print(id_,sum(len(p.vertices)-2 for p in o.data.polygons))
print('triangles',total)
if KIND=='warden':
    # The quiver of old stays, without its bow and its strap.
    had=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=GARB);new=[x for x in bpy.data.objects if x not in had]
    o=next(x for x in new if x.type=='MESH' and x.name.split('.')[0]=='BkBow');b=bmesh.new();b.from_mesh(o.data);m=o.matrix_world
    P=np.array([m@v.co for v in b.verts]);key={};own=np.arange(len(P))
    def root(i):
        while own[i]!=i:own[i]=own[own[i]];i=own[i]
        return i
    for i,q in enumerate(np.round(P,5)):own[root(i)]=root(key.setdefault(tuple(q),i))
    for e in b.edges:own[root(e.verts[0].index)]=root(e.verts[1].index)
    part=np.array([root(i) for i in range(len(P))]);gone=set()
    for g in set(part):
        q=P[part==g]
        if q[:,0].max()>.12 or np.ptp(q[:,0])<.13 and q[:,1].min()>.239 and np.ptp(q[:,1])>.02:gone.add(g)
    bmesh.ops.delete(b,geom=[v for v in b.verts if part[v.index] in gone],context='VERTS');b.to_mesh(o.data);b.free()
    o.parent=arm;o.modifiers[0].object=arm
    for x in new:
        if x is not o:bpy.data.objects.remove(x)
    o.name=o.data.name='BkQuiver';out.append(o);print('BkQuiver',len(o.data.polygons),tuple(round(v,2) for v in o.dimensions))
for x in bpy.data.objects:x.select_set(x in out)
bpy.ops.export_scene.gltf(filepath=f'{OUT}/{KIND}.glb',use_selection=True,export_animations=False,export_materials='NONE',export_vertex_color='ACTIVE',export_all_vertex_colors=True)
for k,q in(('color',90),('normal',90),('orm',88)):Image.fromarray(page[k]).resize((SIZE if k=='color' else SIZE//2,)*2,Image.LANCZOS).save(f'{OUT}/{KIND}_{k}.webp',quality=q,method=6)
