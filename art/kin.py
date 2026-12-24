# Heads of the five origins, reshaped from the smith's. python kin.py  (writes kin.glb)
import bpy,bmesh,math,os
from mathutils import Vector as V, noise
D=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','characters','')
bpy.ops.wm.read_factory_settings(use_empty=True)
def bring(name):
    old=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=D+name+'.glb');new=[o for o in bpy.data.objects if o not in old]
    return {o.name.split('.')[0]:o for o in new if o.type=='MESH'}
def take(o,keep=None):
    bm=bmesh.new();bm.from_mesh(o.data)
    if keep:bmesh.ops.delete(bm,geom=[v for v in bm.verts if not keep(v.co)],context='VERTS')
    bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-5);return bm
S=bring('smith');M=bring('mira')
face=take(S['Face'],lambda c:abs(c.x)<.2)
# the head is the one large piece, every hair of the beard is a small one
seen=set();big=[]
for v in face.verts:
    if v in seen:continue
    st=[v];seen.add(v);c=[]
    while st:
        q=st.pop();c.append(q)
        for e in q.link_edges:
            w=e.other_vert(q)
            if w not in seen:seen.add(w);st.append(w)
    if len(c)>len(big):big=c
big={v.index for v in big}
skin=face.copy();skin.verts.ensure_lookup_table();bmesh.ops.delete(skin,geom=[v for v in skin.verts if v.index not in big],context='VERTS')
beard=face.copy();beard.verts.ensure_lookup_table();bmesh.ops.delete(beard,geom=[v for v in beard.verts if v.index in big],context='VERTS')
hair=take(S['Hair']);brows=take(S['Brows']);eyes=take(S['Eyes'])
mane=take(M['Hair']);b0=take(M['Eyes'])
def mid(b):return sum((v.co for v in b.verts),V())/len(b.verts)
a,b=mid(eyes),mid(b0);k=1.07
for v in mane.verts:v.co=(v.co-b)*k+a+V((0,.012,.004))
EYE=mid(eyes);print('INFO:x eyes',EYE)
def bump(c,at,r):
    d=V((abs(c.x)-at[0],c.y-at[1],c.z-at[2]));return math.exp(-(d.x/r[0])**2-(d.y/r[1])**2-(d.z/r[2])**2)
def ear(c):return max(0.,min(1.,(abs(c.x)-.0745)/.010))*(1. if 1.575<c.z<1.675 and -.075<c.y<.02 else 0.)
def tuck(c):
    # the neck ends inside the collar
    t=max(0.,min(1.,(1.532-c.z)/.035)) if c.y>-.088 else 0.;return V((c.x*(1-.30*t),-.005+(c.y+.005)*(1-.30*t),c.z))
def low(c):return max(0.,min(1.,(1.61-c.z)/.09))
def human(c):return c
def elf(c,pull=1.):
    s=1 if c.x>0 else -1;w=pull*ear(c)*max(0.,min(1.,(c.z-1.585)/.05))
    c=V((c.x*(.95-.13*low(c)),c.y,c.z+.004*bump(c,(.045,-.13,1.64),(.03,.05,.015))))
    c+=V((s*.040,.050,.052))*w**1.5
    return c+V((0,.004,0))*bump(c,(.0,-.165,1.60),(.02,.03,.03))
def dwarf(c):
    s=1 if c.x>0 else -1
    c=V((c.x*(1.10+.07*low(c)),c.y,c.z))
    n=bump(c,(0,-.163,1.592),(.022,.03,.02));c+=V((c.x*.55,-.012,-.003))*n
    return c+V((0,-.007,-.003))*bump(c,(.03,-.14,1.645),(.04,.04,.012))
def beast(c):
    c=V((max(-.0755,min(.0755,c.x)) if ear(c)>0 else c.x,c.y,c.z))
    m=bump(c,(0,-.155,1.568),(.032,.06,.028));c=V((c.x*(1-.10*m),c.y-.046*m,c.z+.004*m))
    c+=V((0,-.010,0))*bump(c,(0,-.15,1.605),(.018,.05,.03))
    return V((c.x*(1+.06*bump(c,(.07,-.09,1.59),(.03,.05,.03))),c.y,c.z))
def dead(c):
    s=1 if c.x>0 else -1;h=bump(c,(.052,-.115,1.565),(.02,.04,.028))
    c=V((c.x*(.97-.05*low(c)),c.y,c.z));c+=V((-s*.012,.008,0))*h
    return c+V((0,.005,0))*bump(c,(.036,-.135,1.625),(.016,.03,.012))+V((s*.004,-.004,0))*bump(c,(.055,-.125,1.60),(.02,.03,.010))
W=V((1,1,1))
def mix(a,b,t):return a.lerp(b,max(0.,min(1.,t)))
def p_human(c):return W,0
def p_elf(c):
    # a dusk mark under the eyes and on the brow
    x=abs(c.x);t=0.
    if c.y<-.09:t=max(t,1-abs(c.z-(1.600-.30*(x-.03)))/.0045 if .022<x<.062 else 0,(1-x/.0045) if 1.665<c.z<1.70 else 0)
    return mix(W,V((.22,.20,.62)),t),0
def p_dwarf(c):return mix(W,V((1.25,.62,.52)),.8*bump(c,(0,-.17,1.595),(.03,.05,.02))+.45*bump(c,(.05,-.12,1.59),(.02,.05,.016))),0
def p_dead(c):
    x=abs(c.x);t=bump(c,(.035,-.135,1.622),(.020,.05,.015))*1.25
    if c.y<-.08:
        for q,w,z0,z1 in((.034,.0035,1.53,1.62),(.020,.0025,1.515,1.545),(.008,.0025,1.515,1.545),(.034,.003,1.64,1.68)):
            if z0<c.z<z1:t=max(t,1.3-x_(x,q)/w)
    return mix(W,V((.05,.06,.075)),t),0
def x_(x,q):return abs(x-q)
def p_beast(c):
    n=bump(c,(0,-.212,1.592),(.017,.026,.011));lip=1 if c.y<-.155 and abs(c.z-1.561)<.004 and abs(c.x)<.03 else 0
    base=V((.36,.19,.085)).lerp(V((.62,.46,.30)),min(1.,bump(c,(.0,-.17,1.55),(.04,.05,.035))+.7*bump(c,(.036,-.14,1.65),(.018,.03,.008))))
    x=abs(c.x);band=max(0.,1-abs(x-(.040+.35*max(0.,-(c.z-1.625))))/.010) if c.y<-.05 and c.z<1.632 else 0
    top=1. if c.z>1.655 and abs(math.sin(c.x*95+noise.noise(c*18)*1.4))>.86 else 0.
    base=base.lerp(V((.055,.032,.022)),min(1.,.8*band+.7*top+1.2*bump(c,(.035,-.14,1.624),(.017,.03,.008))))
    dark=max(n*1.4,lip);bare=max(dark,bump(c,(.034,-.145,1.624),(.018,.03,.008))*1.2)
    return base.lerp(V((.02,.014,.014)),min(1.,dark)),max(0.,min(1.,1-bare))*(.16 if c.y<-.145 and abs(c.x)<.036 and 1.545<c.z<1.612 else min(1.,.45+max(0.,(c.y+.17)/.09)*.55))
def make(name,src,shape,paint=None,fine=0,more=None):
    bm=src.copy()
    if fine:bmesh.ops.subdivide_edges(bm,edges=bm.edges[:],cuts=fine,use_grid_fill=True)
    if more:more(bm)
    col=bm.loops.layers.float_color.new('Color') if paint else None
    for v in bm.verts:v.co=shape(tuck(v.co.copy()) if name[:4]=='Skin' else v.co.copy())
    if paint:
        for f in bm.faces:
            for l in f.loops:
                t,al=paint(l.vert.co);l[col]=(t.x,t.y,t.z,al if al else (1. if paint is not p_beast else 0.))
    bmesh.ops.dissolve_degenerate(bm,edges=bm.edges[:],dist=1e-5)
    bm.normal_update();me=bpy.data.meshes.new(name);bm.to_mesh(me)
    for p in me.polygons:p.use_smooth=True
    me.validate()
    if paint:me.color_attributes.active_color=me.color_attributes[0];me.color_attributes.render_color_index=0
    o=bpy.data.objects.new(name,me);bpy.context.scene.collection.objects.link(o)
    uv=me.uv_layers[0].name if me.uv_layers else None
    o.data.materials.append(bpy.data.materials.get('m') or bpy.data.materials.new('m'));return o
def lathe(bm,rings,n=10):
    uv=bm.loops.layers.uv.verify();prev=None
    for c,ax,r in rings:
        z=ax.normalized();x=z.cross(V((0,1,.01))).normalized();y=z.cross(x)
        row=[bm.verts.new(c+(x*math.cos(i/n*math.tau)+y*math.sin(i/n*math.tau))*r) for i in range(n)]
        if prev:
            for i in range(n):bm.faces.new((prev[i],prev[(i+1)%n],row[(i+1)%n],row[i]))
        prev=row
    return bm
OUT=[]
for i,(n,f,p,fine) in enumerate((('human',human,p_human,0),('elf',elf,p_elf,1),('dwarf',dwarf,p_dwarf,0),('beast',beast,p_beast,1),('dead',dead,p_dead,1))):
    OUT.append(make('Skin%d'%i,skin,f,p,fine));OUT.append(make('Eyes%d'%i,eyes,f))
    if i!=3:OUT.append(make('Brows%d'%i,brows,f))
OUT.append(make('Hair0',hair,human));OUT.append(make('Hair2',hair,lambda c:dwarf(c)+V((0,0,.002))))
def swept(c):
    c=elf(c,0.);return c+V(((-.012 if c.x>0 else .012) if 1.58<c.z<1.68 and c.y<.0 and abs(c.x)>.07 else 0,.0,0))
OUT.append(make('Hair1',mane,swept))
# the dwarf's beard: thicker, longer, with two braids closed by rings
def full(c):
    t=max(0.,min(1.,(1.545-c.z)/.12));return dwarf(c)+V((0,-.022*t,-.085*t))
OUT.append(make('Beard2',beard,full))
br=bmesh.new();rg=bmesh.new()
for s in(1,-1):
    for h in range(3):
        rows=[]
        for q in range(29):
            t=q/28;a=t*math.tau*2.2+h*math.tau/3;c=V((s*(.045+.012*t)+.0095*math.cos(a),-.150-.030*math.sin(t*2.)+.0065*math.sin(2*a),1.500-.19*t));rows.append((c,V((0,0,-1)),.0098*(1-.35*t)*(1 if q<28 else .2)))
        lathe(br,rows,7)
    lathe(rg,[(V((s*.0565,-.177,1.327+dz)),V((0,0,-1)),r) for dz,r in((.012,.013),(.010,.0165),(-.010,.0165),(-.012,.013))],12)
    lathe(rg,[(V((s*.047,-.162,1.470+dz)),V((0,0,-1)),r) for dz,r in((.009,.014),(.007,.0185),(-.007,.0185),(-.009,.014))],12)
OUT.append(make('Braid2',br,human));OUT.append(make('Ring2',rg,human))
# the beast folk's upright ears, open toward the front
def shell(bm):
    n=14
    for s in(1,-1):
        for side in(0,1):
            g=[]
            for j in range(9):
                t=j/8;w=.038*(1-t)**.75*(1+.35*math.sin(t*math.pi));row=[]
                for q in range(n+1):
                    a=(q/n-.5)*math.pi*1.25;c=V((s*(.052+.034*t)+w*math.sin(a),-.045+.012*t+(w*.85-.004*side)*math.cos(a)*.9-.0*t,1.700+.105*t))
                    row.append(bm.verts.new(c))
                g.append(row)
            for j in range(8):
                for q in range(n):
                    f=(g[j][q],g[j][q+1],g[j+1][q+1],g[j+1][q]);bm.faces.new(f if side==0 else f[::-1])
eb=bmesh.new();shell(eb);eb.normal_update()
def p_ear(c):
    t=(c.z-1.70)/.105;return V((.36,.19,.085)).lerp(V((.045,.028,.02)),t*t),.55
OUT.append(make('Tuft3',eb,human,p_ear))
# a wound scarf closes the collar
sc=bmesh.new()
for h in range(3):
    rows=[]
    for q in range(33):
        a=q/32*math.tau;r=.092-.005*h+.004*math.sin(a*3+h*2);rows.append((V((r*math.sin(a),-.012-r*.98*math.cos(a)+.012*h*.3,1.488+.015*h+.006*math.sin(a*2+h))),V((math.cos(a),math.sin(a),0)),.0145+.002*math.sin(a*5+h)))
    lathe(sc,rows,7)
OUT.append(make('Wrap',sc,human))
# only the ears, for when a helm hides the rest
def ears(bm):bmesh.ops.delete(bm,geom=[v for v in bm.verts if ear(v.co)<.12],context='VERTS')
OUT.append(make('Ears1',skin,lambda c:elf(c)+V((.040 if c.x>0 else -.040,-.01,.0)),p_human,1,ears))
bpy.ops.object.select_all(action='DESELECT')
for o in OUT:o.select_set(True);print('INFO:x',o.name,len(o.data.vertices))
bpy.ops.export_scene.gltf(filepath=D+'kin.glb',use_selection=True,export_image_format='NONE',export_animations=False,export_yup=True,export_tangents=False,export_vertex_color='ACTIVE',export_morph=False)
