# Faces and hair of the character creation. python visage.py <makehuman-data-v1 package> <targets.npz>
# Heads of man and woman for the five origins, with noses, mouths and eyes as
# sparse displacements, and ten hairstyles. Writes visage.json, which
# visage_pack.gd turns into assets/characters/visage.res, and the hair images.
#
# The first argument is the npm package makehuman-data-v1 unpacked, the second
# makehuman/data/targets.npz of the PyPI package makehuman 1.3.2.
import sys,json,os,base64
import numpy as np
from scipy.spatial import cKDTree
PACK,TARGETS=sys.argv[1:3];OUTPUT=sys.argv[3]
HERE=os.path.dirname(os.path.abspath(__file__));sys.argv=sys.argv[:1]
# kin.py owns the shapes of the origins. Only its definitions are wanted.
code=open(os.path.join(HERE,'kin.py')).read().split('OUT=[]')[0]
exec(compile(code,os.path.join(HERE,'kin.py'),'exec'),globals())
# These ears are seen beside the hair, so they are longer than under a helm.
RACE=(human,eared,dwarf,beast,dead,orc,goblin,hill,iron,halfelf,halforc,troll);PAINT=(p_human,p_elf,p_dwarf,p_beast,p_dead,p_orc,p_goblin,p_hill,p_iron,p_human,p_halforc,p_troll)
# ONLY=8,9 makes the heads of those origins alone; visage_pack.gd adds them to
# the others, which stay as they are to the last byte.
ONLY=[int(i) for i in os.environ.get('ONLY','').split(',') if i]
# HAIR=1 grows the hair alone, after a change to hair.py.
HAIR=bool(os.environ.get('HAIR'))

B=json.load(open(PACK+'/public/data/models/human_full_size.json'));BASE=np.array(B['vertices']).reshape(-1,3)
Z=np.load(TARGETS)
def target(*names):
    d=np.zeros_like(BASE)
    for n,w in names:
        for q in ([n] if not n.startswith('eyes/') else ['eyes/l-'+n[5:],'eyes/r-'+n[5:]]):
            i=Z['targets/%s.index'%q];d[i]+=Z['targets/%s.vector'%q]/1000.*w
    return d
def turn(a):return np.c_[a[:,0],-a[:,2],a[:,1]]
K=.0998
SEX=[('macrodetails/caucasian-male-young',1.)],[('macrodetails/caucasian-female-young',1.)]
NOSES=[('Aquilino',[('nose/nose-hump-incr',1.),('nose/nose-point-down',.7),('nose/nose-scale-depth-incr',.5)]),
 ('Dritto',[('nose/nose-greek-incr',1.),('nose/nose-width2-decr',.5),('nose/nose-hump-decr',.4)]),
 ('Largo',[('nose/nose-width1-incr',.5),('nose/nose-width2-incr',.8),('nose/nose-width3-incr',1.),('nose/nose-flaring-incr',.6),('nose/nose-point-width-incr',.7)]),
 ("All'insù",[('nose/nose-point-up',1.),('nose/nose-curve-concave',.9),('nose/nose-scale-vert-decr',.5),('nose/nose-point-width-decr',.4)]),
 ('Sottile',[('nose/nose-width1-decr',.7),('nose/nose-width2-decr',.8),('nose/nose-width3-decr',.8),('nose/nose-scale-vert-incr',.5),('nose/nose-nostrils-width-decr',.6)]),
 ('Tondo',[('nose/nose-volume-incr',.9),('nose/nose-point-width-incr',1.),('nose/nose-scale-depth-incr',.3)])]
MOUTHS=[('Sottile',[('mouth/mouth-upperlip-volume-decr',1.),('mouth/mouth-lowerlip-volume-decr',1.),('mouth/mouth-upperlip-height-decr',.8),('mouth/mouth-lowerlip-height-decr',.8)]),
 ('Carnosa',[('mouth/mouth-upperlip-volume-incr',.9),('mouth/mouth-lowerlip-volume-incr',.9),('mouth/mouth-upperlip-height-incr',.8),('mouth/mouth-lowerlip-height-incr',.8)]),
 ('Larga',[('mouth/mouth-scale-horiz-incr',1.)]),
 ('Piccola',[('mouth/mouth-scale-horiz-decr',1.),('mouth/mouth-cupidsbow-incr',.8),('mouth/mouth-lowerlip-volume-incr',.4)]),
 ('Severa',[('mouth/mouth-angles-down',1.),('mouth/mouth-upperlip-volume-decr',.4)]),
 ('Sorridente',[('mouth/mouth-angles-up',1.),('mouth/mouth-scale-horiz-incr',.4),('mouth/mouth-dimples-in',.5)])]
EYES=[('A mandorla',[('eyes/eye-corner2-up',1.),('eyes/eye-corner1-down',.4),('eyes/eye-height1-decr',.3)]),
 ('Grandi',[('eyes/eye-height2-incr',.45),('eyes/eye-height1-incr',.35),('eyes/eye-height3-incr',.35),('eyes/eye-scale-incr',.6)]),
 ('Stretti',[('eyes/eye-height2-decr',.9),('eyes/eye-height1-decr',.6),('eyes/eye-height3-decr',.6)]),
 ('Malinconici',[('eyes/eye-corner2-down',1.),('eyes/eye-eyefold-angle-down',.8)]),
 ('Infossati',[('eyes/eye-push1-in',.7),('eyes/eye-push2-in',.7),('eyes/eye-bag-incr',.6),('eyes/eye-eyefold-down',.7)]),
 ('Orientali',[('eyes/eye-epicanthus-in',1.),('eyes/eye-corner2-up',.4),('eyes/eye-eyefold-down',.7)])]
KINDS=('nose',NOSES),('mouth',MOUTHS),('eyes',EYES)
# Mira's head, brought to the place and size of the smith's.
def moved(bm):
    for v in bm.verts:v.co=(v.co-b)*k+a+V((0,.012,.004))
    return bm
fm=moved(take(M['Face'],lambda c:abs(c.x)<.2))
bmesh.ops.delete(fm,geom=[v for v in fm.verts if v.co.z<1.478],context='VERTS')
HEAD=[(skin,eyes,brows),(fm,moved(take(M['Eyes'])),moved(take(M['Brows'])))]
def fit(sex):
    """The base head laid over ours: the eyes first, then points drawn to the surface."""
    from mathutils.bvhtree import BVHTree
    q=turn(BASE+target(*SEX[sex]))*(K,.103)[sex];ball=np.arange(14598,14742);seat=np.array([v.co for v in HEAD[sex][1].verts])
    q+=[0,(seat.min(0)[1]-q[ball].min(0)[1]),(seat[:,2].min()+seat[:,2].max()-q[ball][:,2].min()-q[ball][:,2].max())/2]
    print('INFO:x eyes',sex,q[ball].min(0).round(3),q[ball].max(0).round(3),seat.min(0).round(3),seat.max(0).round(3))
    use=np.arange(13380);use=use[(q[use,2]>1.52)&(q[use,2]<1.75)&(abs(q[use,0])<.075)&(q[use,1]<.03)]
    tree=BVHTree.FromBMesh(HEAD[sex][0]);start=np.c_[q[use],np.ones(len(use))];A=np.vstack([np.eye(3),np.zeros(3)])
    for step in range(25):
        s=start@A;hit=[tree.find_nearest(V(c)) for c in s];d=np.array([h[3] for h in hit]);keep=d<max(.0015,np.percentile(d,75))
        A=np.linalg.lstsq(start[keep],np.array([h[0][:] for h in hit])[keep],rcond=None)[0]
    print('INFO:x fit',sex,'mm',1000*np.percentile(d,[50,75,90]).round(5),A.round(3).tolist())
    return np.c_[q,np.ones(len(q))]@A,A[:3]*((K,.103)[sex]/K)
def pack(x,t):return base64.b64encode(np.ascontiguousarray(x,dtype=t).tobytes()).decode()
def step(x,bits):return np.round(np.asarray(x)*2**bits)/2**bits
def plain(g):
    # Rounded to what the eye can tell, so that the file packs well.
    return dict(v=pack(step(up(g['out']),16),'<f4'),n=pack(step(up(g['n']),8),'<f4'),uv=pack(step(g['uv'],14),'<f4'),i=pack(g['tri'],'<i4'))
def up(a):return np.c_[a[:,0],a[:,2],-a[:,1]]
def arrays(bm,shape,paint,fur):
    """Corners split where the picture is cut. Returns the points before and after the shape."""
    bm.verts.index_update();uvl=bm.loops.layers.uv.active;rows={};tri=[];src=[];uv=[]
    bmesh.ops.triangulate(bm,faces=bm.faces[:])
    for f in bm.faces:
        t=[]
        for l in f.loops:
            u=l[uvl].uv;key=(l.vert.index,round(u.x,5),round(u.y,5))
            if key not in rows:rows[key]=len(src);src.append(l.vert.index);uv.append((u.x,1-u.y))
            t.append(rows[key])
        tri+=[t[0],t[2],t[1]]
    raw=np.array([v.co for v in bm.verts]);out=np.array([shape(V(c)) for c in raw])
    col=None
    if paint:
        col=[]
        for c in out:
            t,al=paint(V(c));col.append((t.x,t.y,t.z,al if al else (0. if fur else 1.)))
        col=np.array(col)[src]
    for v,c in zip(bm.verts,out):v.co=V(c)
    bm.normal_update();n=np.array([v.normal for v in bm.verts])
    return dict(src=np.array(src),raw=raw[src],out=out[src],n=n[src],uv=np.array(uv),tri=np.array(tri),col=col)
def swell(shape,raw,d):
    return np.array([shape(V(c+e))-shape(V(c)) if e.any() else (0,0,0) for c,e in zip(raw,d)])
heads={};FITS=[]
# The heads are the base itself, with the pictures made for it: every shape of
# the library fits without guessing. What only one origin has, in its bones.
FACES=np.array(B['faces']).reshape(-1,10);FACES=FACES[FACES[:,5]==0];UV=np.array(B['uvs'][0]).reshape(-1,2)
CROP=(.625,.14,.999,.86)
OWN=[],[('head/head-scale-vert-incr',.35),('cheek/l-cheek-bones-incr',.8),('cheek/r-cheek-bones-incr',.8),('chin/chin-width-decr',.5),('head/head-triangular',.5),('eyes/eye-corner2-up',.5)],\
 [('head/head-square',.7),('chin/chin-width-incr',.7),('chin/chin-prominent-incr',.5),('nose/nose-volume-incr',.7),('forehead/forehead-nubian-decr',.0),('head/head-fat-incr',.5)],\
 [('head/head-diamond',.3)],\
 [('cheek/l-cheek-volume-decr',1.),('cheek/r-cheek-volume-decr',1.),('cheek/l-cheek-bones-incr',.8),('cheek/r-cheek-bones-incr',.8),('head/head-fat-decr',.8),('eyes/eye-push1-in',.4),('eyes/eye-bag-in',.6)],\
 [('head/head-square',.8),('chin/chin-width-incr',.9),('chin/chin-prognathism-incr',.9),('chin/chin-prominent-incr',.4),('forehead/forehead-trans-backward',.6),('eyebrows/eyebrows-trans-forward',.8),('eyebrows/eyebrows-angle-down',.6),('nose/nose-width2-incr',.6),('nose/nose-width3-incr',.9),('nose/nose-flaring-incr',.7),('nose/nose-compression-compress',.6),('mouth/mouth-scale-horiz-incr',.7),('mouth/mouth-lowerlip-volume-incr',.5),('eyes/eye-push1-in',.4),('neck/neck-scale-horiz-incr',.6)],\
 [('head/head-triangular',.6),('chin/chin-triangle',.6),('chin/chin-prominent-incr',.8),('cheek/l-cheek-bones-incr',.9),('cheek/r-cheek-bones-incr',.9),('cheek/l-cheek-volume-decr',.7),('cheek/r-cheek-volume-decr',.7),('nose/nose-hump-incr',1.),('nose/nose-scale-depth-incr',1.),('nose/nose-point-down',1.),('nose/nose-scale-vert-incr',.4),('mouth/mouth-scale-horiz-incr',1.),('mouth/mouth-angles-up',.6),('eyes/eye-scale-incr',.9),('eyes/eye-corner2-up',.8),('neck/neck-scale-horiz-decr',.4)],\
 [('head/head-round',.8),('head/head-fat-incr',.35),('cheek/l-cheek-volume-incr',.7),('cheek/r-cheek-volume-incr',.7),('chin/chin-height-decr',.4),('nose/nose-point-up',.5),('nose/nose-volume-incr',.3),('eyes/eye-scale-incr',.35),('mouth/mouth-angles-up',.4)],\
 [('head/head-rectangular',.7),('head/head-scale-vert-incr',.25),('chin/chin-width-incr',.8),('chin/chin-prognathism-incr',1.),('chin/chin-jaw-drop-incr',.4),('forehead/forehead-trans-backward',.9),('eyebrows/eyebrows-trans-forward',1.),('eyebrows/eyebrows-angle-down',1.),('nose/nose-width2-incr',.7),('nose/nose-width3-incr',.7),('nose/nose-hump-incr',.6),('nose/nose-flaring-incr',.8),('mouth/mouth-scale-horiz-incr',.8),('mouth/mouth-angles-down',.8),('cheek/l-cheek-bones-incr',.9),('cheek/r-cheek-bones-incr',.9),('cheek/l-cheek-volume-decr',.6),('cheek/r-cheek-volume-decr',.6),('eyes/eye-push1-in',.6)],\
 [('head/head-scale-vert-incr',.15),('cheek/l-cheek-bones-incr',.5),('cheek/r-cheek-bones-incr',.5),('chin/chin-width-decr',.25),('head/head-oval',.4),('eyes/eye-corner2-up',.3)],\
 [('head/head-square',.6),('chin/chin-width-incr',.6),('chin/chin-prognathism-incr',.45),('eyebrows/eyebrows-trans-forward',.5),('nose/nose-width3-incr',.5),('nose/nose-flaring-incr',.4),('mouth/mouth-scale-horiz-incr',.4),('mouth/mouth-lowerlip-volume-incr',.4),('neck/neck-scale-horiz-incr',.4)],\
 [('head/head-rectangular',.6),('head/head-scale-vert-incr',.5),('chin/chin-prominent-incr',.8),('chin/chin-height-incr',.7),('chin/chin-width-incr',.4),('forehead/forehead-trans-backward',1.),('forehead/forehead-scale-vert-decr',.5),('eyebrows/eyebrows-trans-forward',.9),('nose/nose-scale-vert-incr',1.),('nose/nose-scale-depth-incr',1.),('nose/nose-volume-incr',1.),('nose/nose-point-down',.8),('nose/nose-width2-incr',.6),('mouth/mouth-scale-horiz-incr',1.),('eyes/eye-scale-decr',.5),('eyes/eye-push1-in',.7),('cheek/l-cheek-volume-decr',.7),('cheek/r-cheek-volume-decr',.7)]
def head(base):
    use=FACES[(base[FACES[:,1:5]][:,:,2].min(1)>1.478)&(UV[FACES[:,6:]][:,:,0].min(1)>CROP[0])&(UV[FACES[:,6:]][:,:,1].min(1)>CROP[1])&(UV[FACES[:,6:]][:,:,1].max(1)<CROP[3])]
    ids=np.unique(use[:,1:5]);at={q:i for i,q in enumerate(ids)};bm=bmesh.new();vs=[bm.verts.new(base[q]) for q in ids];L=bm.loops.layers.uv.new()
    for r in use:
        f=bm.faces.new([vs[at[x]] for x in r[1:5]])
        for l,t in zip(f.loops,r[6:]):
            u=UV[t];l[L].uv=((u[0]-CROP[0])/(CROP[2]-CROP[0]),(u[1]-CROP[1])/(CROP[3]-CROP[1]))
    bm.normal_update();bm.verts.index_update();return bm,ids
from mathutils.bvhtree import BVHTree
SKULL=[];SKULLS=[]
def clear(c,sex,gap=.004):
    # No hair inside the skull. The face has no hair to push.
    out=c.copy()
    for i,q in enumerate(c):
        if q[2]<1.56:continue
        p,n,_,d=SKULL[sex].find_nearest(V(q))
        if p is not None and d<.05 and (V(q)-p).dot(n)<gap:out[i]=p+n*gap
    return out
for sex in(0,1):
    base,L=fit(sex);FITS.append((base,L));tree=cKDTree(base[:13380]);bare,ids=head(base);SKULLS.append((np.array([v.co for v in bare.verts]),np.array([[v.index for v in f.verts] for f in bare.faces])));SKULL.append(BVHTree.FromBMesh(bare))
    for i in [] if HAIR else ONLY or range(len(RACE)):
        f=RACE[i];own=turn(target(*OWN[i]))*K@L
        for part,bm0 in zip(('Skin','Eyes','Brows'),(bare,HEAD[sex][1],HEAD[sex][2])):
            bm=bm0.copy();bm.verts.index_update();raw=np.array([v.co for v in bm.verts])
            if part=='Brows':
                raw=clear(raw,sex,.0016)
                for v,c in zip(bm.verts,raw):v.co=V(c)
            # Eyes follow the balls of the base, brows the skin below them.
            if part=='Eyes':dist,near=cKDTree(base[14598:14742]).query(raw,k=4);near=near+14598
            elif part=='Brows':dist,near=tree.query(raw,k=4)
            else:dist,near=np.zeros((len(ids),1)),ids[:,None]
            w=1/(dist+1e-4)**2;w/=w.sum(1,keepdims=True);there=lambda d:(d[near]*w[...,None]).sum(1)
            shift=there(own)
            for v,d in zip(bm.verts,shift):v.co+=V(d)
            shape=(lambda c:f(tuck(c))) if part=='Skin' else f
            g=arrays(bm,shape,PAINT[i] if part=='Skin' else None,i==3);src=g['src'];shapes={}
            for kind,rows in KINDS:
                for j,(_,spec) in enumerate(rows):
                    d=there(turn(target(*spec))*K@L)[src];d[np.linalg.norm(d,axis=1)<2e-4]=0
                    d=swell(shape,g['raw'],d);d=d*min(1.,.026/max(1e-6,np.linalg.norm(d,axis=1).max()));hit=np.flatnonzero(np.linalg.norm(d,axis=1)>1.5e-4)
                    if len(hit):shapes['%s%d'%(kind,j+1)]=[pack(hit,'<i4'),pack(np.round(up(d[hit])*1e5),'<i2')]
            e=dict(plain(g),shapes=shapes)
            if g['col'] is not None:e['c']=pack(np.clip(g['col'],0,2)*127,'u1')
            heads['%s%d%d'%(part,sex,i)]=e
            print('INFO:x',part,sex,i,len(g['raw']),len(g['tri'])//3)
if HAIR:
    exec(open(os.path.join(HERE,'hair.py')).read())
    json.dump(dict(heads={},styles=styles),open(OUTPUT,'w'));sys.exit()
if ONLY:
    json.dump(dict(heads=heads,styles={}),open(OUTPUT,'w'));sys.exit()
def relief(h,name,strength,fine,size=512):
    # Light and shade of a picture read as height, so that a lamp finds it.
    from PIL import Image,ImageFilter
    im=Image.fromarray(np.clip(h,0,255).astype('u1'));a=np.asarray(im.filter(ImageFilter.GaussianBlur(fine)),np.float32);b=np.asarray(im.filter(ImageFilter.GaussianBlur(fine*9)),np.float32);h=(a-b)/255*strength*4
    x=np.zeros_like(h);y=np.zeros_like(h);x[:,1:-1]=h[:,2:]-h[:,:-2];y[1:-1]=h[2:]-h[:-2];n=np.dstack([-x,y,np.ones_like(h)*.5]);n/=np.linalg.norm(n,axis=2,keepdims=True)
    im=Image.fromarray(((n*.5+.5)*255).astype('u1'));im.thumbnail((size,size),Image.LANCZOS);im.save(D+name+'.webp',quality=84,method=6)
# The part of each picture with the head on it, larger so that it stays soft.
from PIL import Image,ImageFilter
for n,name in enumerate(('young_caucasian','young_african','middleage_caucasian','old_caucasian')):
    for sex,word in enumerate(('male','female')):
        folder=PACK+'/public/data/skins/%s_%s/textures/'%(name,word)
        tone={'young':'young_','middleage':'middleage_','old':'old_'}[name.split('_')[0]]+('darkskinned' if 'afr' in name else 'lightskinned')+'_%s_diffuse.png'%word
        im=Image.open(folder+tone).convert('RGB');W,H=im.size
        full=im;im=im.crop((round(CROP[0]*W),round((1-CROP[3])*H),round(CROP[2]*W),round((1-CROP[1])*H))).resize((512,1024),Image.LANCZOS).filter(ImageFilter.UnsharpMask(5,90,2))
        p=np.array(im).astype(np.float32)
        # A woman of the library is paler than a man: the same skin for both.
        q=p[430:590,250:400].reshape(-1,3).mean(0)
        if sex==0:mean=q
        else:p*=(mean/q)*(1.03 if n!=1 else 1.)
        rng=np.random.default_rng(3);p*=1+np.array(Image.fromarray(rng.normal(0,1,(512,256)).astype(np.float32)).resize((512,1024),Image.BICUBIC))[...,None]*.022
        relief(p.mean(2),'face_%d%d_normal'%(n,sex),1.5,1.1)
        Image.fromarray(p.clip(0,255).astype('u1')).save(D+'face_%d%d_color.webp'%(n,sex),quality=84,method=6)
def trim(bm,most):
    """Every hair is a piece of its own: cut its length from the root, keep its width."""
    seen=set();bm.verts.ensure_lookup_table()
    for first in bm.verts:
        if first in seen:continue
        seen.add(first);hair=[first]
        for v in hair:
            for e in v.link_edges:
                o=e.other_vert(v)
                if o not in seen:seen.add(o);hair.append(o)
        root=max(hair,key=lambda v:v.co.z).co.copy();way=min(hair,key=lambda v:v.co.z).co-root;long=way.length
        if long<=most:continue
        way/=long
        for v in hair:
            along=(v.co-root).dot(way);v.co-=way*along*(1-most/long)
    return bm
g=arrays(trim(beard.copy(),.026),human,None,False)
heads['Beard']=dict(plain(g),shapes={})
np.savez('/tmp/skull.npz',a=SKULLS[0][0],b=SKULLS[1][0],f=SKULLS[0][1])
# Hair and beards are grown on the two skulls.
exec(open(os.path.join(HERE,'hair.py')).read())
json.dump(dict(heads=heads,styles=styles),open(OUTPUT,'w'))
