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
def ease(a,b,x):x=max(0.,min(1.,(x-a)/(b-a)));return x*x*(3-2*x)
def beast(c):
    # a cat's face: the nose and both jaws come forward, the bridge runs
    # straight from the brow to the tip, the cheeks widen into the ruff
    c=V((max(-.0755,min(.0755,c.x)) if ear(c)>0 else c.x,c.y,c.z));x=abs(c.x);front=ease(-.085,-.125,c.y)
    # the human nose sinks first
    n=ease(.024,.008,x)*ease(1.572,1.590,c.z)*ease(1.655,1.625,c.z)*front;c.y+=(max(0.,-.136-c.y))*.72*n
    z=ease(1.503,1.535,c.z)*ease(1.640,1.592,c.z);m=ease(.056,.020,x)*z*front
    c=V((c.x*(1-.06*m)+(.007 if c.x>0 else -.007)*ease(.004,.02,x)*m,c.y-.066*m,c.z-.006*m))
    # lower jaw shorter than the upper one, chin firm
    c.y+=.016*m*ease(1.560,1.545,c.z)
    c+=V((0,-.007,.002))*bump(c,(.030,-.135,1.655),(.022,.03,.010))
    r=bump(c,(.074,-.075,1.572),(.030,.045,.034));c+=V(((1 if c.x>0 else -1)*.017,.004,-.006))*r
    return V((c.x*(1+.05*bump(c,(.07,-.09,1.62),(.03,.05,.04))),c.y,c.z))
def dead(c):
    s=1 if c.x>0 else -1;h=bump(c,(.052,-.115,1.565),(.02,.04,.028))
    c=V((c.x*(.97-.05*low(c)),c.y,c.z));c+=V((-s*.012,.008,0))*h
    return c+V((0,.005,0))*bump(c,(.036,-.135,1.625),(.016,.03,.012))+V((s*.004,-.004,0))*bump(c,(.055,-.125,1.60),(.02,.03,.010))
# The later peoples. Their heads are only in visage.py, their traits in races.py.
def orc(c):
    # a heavy jaw that comes forward, a shelf of a brow, small torn ears
    s=1 if c.x>0 else -1;w=.42*ear(c)*ease(1.585,1.635,c.z)
    c=V((c.x*(1.05+.17*low(c)),c.y,c.z))
    c+=V((0,-.013,.002))*bump(c,(.028,-.14,1.652),(.045,.04,.011))
    c+=V((0,-.013,.003))*bump(c,(.012,-.13,1.532),(.042,.05,.020))
    return c+V((s*.034,.040,.030))*w
def goblin(c):
    # all nose, chin and ears: these stand straight out, as long as the face
    s=1 if c.x>0 else -1;w=ear(c)*ease(1.585,1.640,c.z)
    c=V((c.x*(1.03-.15*low(c)),c.y,c.z))
    c+=V((0,-.026,-.010))*bump(c,(0,-.170,1.588),(.017,.030,.020))+V((0,-.012,-.008))*bump(c,(0,-.13,1.512),(.022,.05,.016))
    return c+V((s*.120,.050,.030))*w**1.35
def hill(c):
    # round, with apples for cheeks and the least point to the ears
    s=1 if c.x>0 else -1;w=.40*ear(c)*ease(1.585,1.635,c.z)
    c=V((c.x*(1.05+.05*low(c)),c.y,c.z));c+=V((s*.006,-.007,.003))*bump(c,(.044,-.125,1.583),(.022,.04,.018))
    return c+V((s*.014,.018,.040))*w
def iron(c):
    # the orc again, narrower above and heavier below, with a broken nose
    c=orc(c);return V((c.x*(.97+.05*low(c)),c.y,c.z))+V((.004,.004,-.003))*bump(c,(0,-.165,1.600),(.020,.03,.020))+V((0,-.006,0))*bump(c,(.03,-.14,1.655),(.05,.04,.010))
def halfelf(c):return c.lerp(eared(c),.46)
def eared(c):return elf(c,1.35)
def halforc(c):return c.lerp(orc(c),.55)
def troll(c):
    # long downwards: nose, jaw and ears hang, the brow is a roof
    s=1 if c.x>0 else -1;w=ear(c)*ease(1.580,1.635,c.z)
    c=V((c.x*(.98+.10*low(c)),c.y,c.z))
    c+=V((0,-.016,.000))*bump(c,(.026,-.14,1.652),(.045,.04,.012))+V((0,-.030,-.016))*bump(c,(0,-.170,1.588),(.022,.030,.024))
    c+=V((0,-.016,-.008))*bump(c,(.010,-.13,1.525),(.040,.05,.024))
    return c+V((s*.085,.060,-.018))*w**1.2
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
def p_orc(c):
    # ash drawn with two fingers from the eyes to the jaw, dark about the eyes
    x=abs(c.x);t=.75*bump(c,(.034,-.135,1.628),(.024,.05,.014))+.35*bump(c,(0,-.14,1.560),(.034,.05,.008));k=mix(W,V((.30,.24,.24)),t)
    if c.y<-.07:
        for q in(.030,.043):k=mix(k,V((2.,2.1,2.4)),1.*ease(.0060,.0030,abs(x-q))*ease(1.522,1.535,c.z)*ease(1.612,1.600,c.z))
    return k,0
def p_goblin(c):
    # blood under a thin skin: the tips of nose and ears, warts of darker green
    x=abs(c.x);t=.75*bump(c,(0,-.195,1.580),(.018,.035,.020))+.75*ease(.105,.185,x);k=mix(W,V((1.45,.62,.55)),t)
    k=mix(k,V((.42,.44,.36)),.8*bump(c,(.034,-.135,1.626),(.022,.05,.013))+.55*ease(.35,.60,noise.noise(c*62)))
    return k,0
def p_iron(c):
    # soot about the eyes and the mouth, and old scars that stayed pale
    x=abs(c.x);t=.95*bump(c,(.034,-.135,1.630),(.028,.05,.018))+.5*bump(c,(0,-.14,1.545),(.040,.05,.022));k=mix(W,V((.22,.20,.21)),t)
    if c.y<-.07:
        for q,m,z0,z1 in((.036,.45,1.560,1.665),(-.050,-.30,1.535,1.605)):k=mix(k,V((1.9,1.55,1.45)),.9*ease(.0055,.0025,abs(c.x-q-m*(c.z-1.61)))*ease(z0,z0+.01,c.z)*ease(z1,z1-.01,c.z))
    return k,0
def p_halforc(c):return mix(W,V((.55,.46,.44)),.55*bump(c,(.034,-.135,1.628),(.024,.05,.014))),0
def p_troll(c):
    # moss where the rain stays, blood in the nose
    t=.85*ease(.10,.42,noise.noise(c*34))*max(ease(1.640,1.690,c.z),ease(.050,.080,abs(c.x)));k=mix(W,V((.62,.95,.42)),t)
    return mix(k,V((1.35,.80,.80)),.6*bump(c,(0,-.200,1.578),(.020,.035,.022))+.35*ease(.100,.150,abs(c.x))),0
def p_hill(c):return mix(W,V((1.22,.68,.60)),.75*bump(c,(.046,-.125,1.585),(.020,.05,.015))+.45*bump(c,(0,-.17,1.595),(.018,.04,.014))),0
def x_(x,q):return abs(x-q)
def p_beast(c):
    x=abs(c.x);dark=V((.050,.030,.020));pale=V((.80,.68,.50))
    # leather of the nose, a wedge at the tip; the line under it and the mouth
    n=ease(.017,.011,x+max(0.,1.592-c.z)*.55)*ease(1.578,1.584,c.z)*ease(1.606,1.599,c.z)*ease(-.176,-.186,c.y)
    lip=max(ease(.0032,.0014,x)*ease(1.560,1.565,c.z)*ease(1.586,1.580,c.z),ease(.0050,.0022,abs(c.z-1.5615+.10*max(0.,x-.012)))*ease(.040,.034,x))*ease(-.150,-.165,c.y)
    muzzle=ease(.046,.026,x)*ease(1.600,1.584,c.z)*ease(-.135,-.155,c.y);chin=ease(1.560,1.545,c.z)*ease(-.05,-.10,c.y)
    base=V((.40,.20,.080)).lerp(pale,min(1.,max(.9*muzzle,.95*chin,.95*bump(c,(.034,-.13,1.664),(.016,.04,.007)),.8*bump(c,(.030,-.14,1.622),(.018,.04,.006)))))
    # stripes: from the corner of the eye to the ruff, and over the skull
    q=1.628-.42*max(0.,x-.040);s1=ease(.0075,.0035,abs(c.z-q))*ease(.036,.046,x)*ease(-.02,-.05,c.y)
    q=1.596-.30*max(0.,x-.040);s2=ease(.0065,.0030,abs(c.z-q))*ease(.046,.056,x)*ease(-.02,-.05,c.y)
    tear=ease(.0055,.0025,abs(x-.0235+.22*(c.z-1.61)))*ease(1.592,1.600,c.z)*ease(1.632,1.626,c.z)*ease(-.11,-.125,c.y)
    top=ease(1.650,1.668,c.z)*ease(.72,.90,abs(math.sin(c.x*92+noise.noise(c*18)*1.1)))
    rim=bump(c,(.035,-.14,1.638),(.021,.03,.0115))
    spots=muzzle*(1. if 1.568<c.z<1.583 and x>.012 and math.sin(c.z*1300)*math.sin(x*1050)>.55 else 0.)
    base=base.lerp(dark,min(1.,max(.9*s1,.8*s2,.85*tear,.85*top,1.15*rim,.7*spots)))
    base=base.lerp(V((.030,.016,.016)),min(1.,max(n,lip)))
    bare=max(n*1.3,lip,1.25*rim,.0)
    # hairs: short on the muzzle, long on the ruff
    short=.16 if c.y<-.150 and x<.045 else .30+.55*ease(-.150,-.085,c.y)
    return base,max(0.,min(1.,1-bare))*min(1.,short+.45*bump(c,(.080,-.075,1.565),(.03,.05,.04)))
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
