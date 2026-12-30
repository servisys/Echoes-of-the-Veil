# Shared shapes for the guardians: tubes, blades, robes, hoods, glowing marks.
from kit import *
V=Vector;T=Matrix.Translation;R=lambda d,a:Matrix.Rotation(math.radians(d),4,a);S=Matrix.Diagonal
def raw(name,bm,mt,smooth=True):
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new(name);bm.to_mesh(me);bm.free();me.materials.append(mt)
    for p in me.polygons:p.use_smooth=smooth
    return link(me,name)
def tube(pts,rad,mt,n=8,name='tube'):
    pts=[V(p) for p in pts];bm=bmesh.new();rows=[]
    if not hasattr(rad,'__len__'):rad=[rad]*len(pts)
    for i,p in enumerate(pts):
        d=(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]).normalized();u=d.cross(V((.13,.97,.2))).normalized();v=d.cross(u);r=max(rad[i],.0006)
        rows.append([bm.verts.new(p+u*r*math.cos(k/n*math.tau)+v*r*math.sin(k/n*math.tau)) for k in range(n)])
    for a,b in zip(rows,rows[1:]):
        for k in range(n):bm.faces.new((a[k],a[(k+1)%n],b[(k+1)%n],b[k]))
    bm.faces.new(rows[0]);bm.faces.new(rows[-1]);return raw(name,bm,mt)
def curve(a,b,c,n=9):a,b,c=V(a),V(b),V(c);return[a*(1-t)**2+b*2*t*(1-t)+c*t*t for t in[i/(n-1) for i in range(n)]]
def edge(outline,centre,t,mt,inset=.62):
    bm=bmesh.new();c=V((0,*centre));o=[bm.verts.new((0,y,z)) for y,z in outline]
    for s in(1,-1):
        r=[bm.verts.new(c+(v.co-c)*inset+V((s*t,0,0))) for v in o]
        for i in range(len(o)):j=(i+1)%len(o);bm.faces.new((o[i],o[j],r[j],r[i]))
        bm.faces.new(r)
    return raw('edge',bm,mt,False)
def ribbon(rows,mt):
    bm=bmesh.new();q=[]
    for y,w,z,t in rows:q.append([bm.verts.new(p) for p in((0,y-w,z),(t,y-w*.3,z),(t*.55,y,z),(t,y+w*.3,z),(0,y+w,z),(-t,y+w*.3,z),(-t*.55,y,z),(-t,y-w*.3,z))])
    for a,b in zip(q,q[1:]):
        for i in range(8):bm.faces.new((a[i],a[(i+1)%8],b[(i+1)%8],b[i]))
    return raw('ribbon',bm,mt)
def robe(z0,z1,r0,r1,mt,folds=11,depth=.026,rag=.05,arc=(0,math.tau),seed=1,flat=.86,cy=0,n=72,m=16,sway=.5,thick=.006):
    """Falling cloth from the hips. Weighted to the thighs so it follows a stride."""
    full=arc[1]-arc[0]>6.2;bm=bmesh.new();rows=[]
    for j in range(m+1):
        t=j/m;row=[]
        for i in range(n if full else n+1):
            a=arc[0]+(arc[1]-arc[0])*i/n;f=math.sin(a*folds+math.sin(a*3+seed)*1.4)*(.004+depth*t);r=r0+(r1-r0)*t**.9+.02*math.sin(min(1,t*3)*1.57)+f
            z=z0+(z1-z0)*t+(rag*(noise.noise(V((a*7,seed,2)))+.7*noise.noise(V((a*21,seed,5)))) if j==m else 0)
            row.append(bm.verts.new((r*math.sin(a),cy-flat*r*math.cos(a),z)))
        rows.append(row)
    k=len(rows[0])
    for a,b in zip(rows,rows[1:]):
        for i in range(k if full else k-1):bm.faces.new((a[i],b[i],b[(i+1)%k],a[(i+1)%k]))
    o=raw('robe',bm,mt);mods(o,('SOLIDIFY',dict(thickness=thick,offset=0)))
    g={x:o.vertex_groups.new(name=x) for x in('spine_01','pelvis','thigh_l','thigh_r')}
    for v in o.data.vertices:
        t=max(0,min(1,(z0-v.co.z)/(z0-z1)));w=min(sway,t*.75);sd=.5+.5*max(-1,min(1,v.co.x/.16));g['pelvis'].add([v.index],1-w,'REPLACE');g['thigh_l'].add([v.index],w*sd,'REPLACE');g['thigh_r'].add([v.index],w*(1-sd),'REPLACE')
    return o
def sleeve(s,mt,x0=.25,x1=.72,r0=.07,r1=.13,drop=.20,rag=.03,y=-.012,z=1.384,el=.438):
    bm=bmesh.new();rows=[];n=22
    for j in range(10):
        t=j/9;row=[]
        for k in range(n):
            a=k*math.tau/n;low=max(0,-math.sin(a));r=r0+(r1-r0)*t;f=.006*math.sin(a*7)*t
            row.append(bm.verts.new((s*(x0+(x1-x0)*t+(rag*noise.noise(V((a*5,s,1))) if j==9 else 0)),y+(r*.8+f)*math.cos(a),z+(r+f)*math.sin(a)*(1 if math.sin(a)>0 else 1)-low**1.5*drop*t**1.8)))
        rows.append(row)
    for a,b in zip(rows,rows[1:]):
        for i in range(n):bm.faces.new((a[i],a[(i+1)%n],b[(i+1)%n],b[i]))
    o=raw('sleeve',bm,mt);mods(o,('SOLIDIFY',dict(thickness=.006,offset=0)));k='_l' if s>0 else '_r';u=o.vertex_groups.new(name='upperarm'+k);l=o.vertex_groups.new(name='lowerarm'+k)
    for v in o.data.vertices:
        w=max(0,min(1,(abs(v.co.x)-el+.05)/.1));l.add([v.index],w,'REPLACE');u.add([v.index],1-w,'REPLACE')
    return o
def cowl(z0,z1,r0,r1,mt,ry=.8,rag=.03,folds=9,cy=-.01,seed=0,drop=0,thick=.008,n=60):
    """A short cape round the shoulders."""
    bm=bmesh.new();rows=[]
    for j in range(10):
        t=j/9;row=[]
        for i in range(n):
            a=i*math.tau/n;f=math.sin(a*folds+t*2+seed)*.012*t;q=r0+(r1-r0)*math.sin(min(1,t*1.2)*math.pi/2)+f;d=abs(math.sin(a))
            row.append(bm.verts.new((q*math.sin(a),cy-q*ry*math.cos(a),z0+(z1-z0)*t**1.5-drop*t*(1-d)+(rag*noise.noise(V((a*6,seed,3))) if j==9 else 0))))
        rows.append(row)
    for a,b in zip(rows,rows[1:]):
        for i in range(n):bm.faces.new((a[i],b[i],b[(i+1)%n],a[(i+1)%n]))
    o=raw('cowl',bm,mt);mods(o,('SOLIDIFY',dict(thickness=thick,offset=0)));g={k:o.vertex_groups.new(name=k) for k in('spine_03','upperarm_l','upperarm_r')}
    for v in o.data.vertices:
        w=max(0,min(.6,(abs(v.co.x)-.13)/.13));g['spine_03'].add([v.index],1-w,'REPLACE');g['upperarm_l' if v.co.x>0 else 'upperarm_r'].add([v.index],w,'REPLACE')
    return o
def strip(pts,w,mt,sides=V((1,0,0)),rag=.02,taper=1.):
    """A hanging band of cloth following the points."""
    pts=[V(p) for p in pts];bm=bmesh.new();rows=[]
    for i,p in enumerate(pts):
        k=w*(1+(taper-1)*i/(len(pts)-1));e=rag*random.random() if i==len(pts)-1 else 0
        rows.append([bm.verts.new(p-sides*k-V((0,0,e))),bm.verts.new(p+V((0,0,-rag*.5*(i==len(pts)-1)))),bm.verts.new(p+sides*k+V((0,0,e*.5)))])
    for a,b in zip(rows,rows[1:]):
        for i in(0,1):bm.faces.new((a[i],a[i+1],b[i+1],b[i]))
    o=raw('strip',bm,mt);mods(o,('SOLIDIFY',dict(thickness=.005,offset=0)));return o
hy=-.035;H=lambda *r:[(z,rx,ry,0,cy) for z,rx,ry,cy in r]
def liner(mt):return loft('liner',H((1.44,.075,.08,hy),(1.56,.083,.098,hy),(1.64,.089,.108,hy),(1.71,.085,.105,hy),(1.76,.05,.06,hy),(1.775,.002,.002,hy)),mt,thick=0)
def hood(mt,g=.62,peak=.0):
    o=[loft('hl',H((1.425,.17,.15,hy+.012),(1.47,.134,.137,hy+.004),(1.53,.12,.133,hy),(1.61,.117,.14,hy),(1.68,.115,.143,hy),(1.725,.109,.14,hy)),mt,count=30,arc=(g,math.tau-g),thick=.008),
     loft('hu',H((1.716,.111,.142,hy),(1.75,.101,.131,hy+.002),(1.79,.078,.108,hy+.012+peak*.3),(1.825,.043,.069,hy+.032+peak*.6),(1.84+peak*.5,.004,.01,hy+.05+peak)),mt,count=36,thick=.008)]
    rim=[V((r*math.sin(g),hy+c-ry*math.cos(g),z)) for z,r,ry,c in[(1.425,.175,.155,.012),(1.47,.139,.142,.004),(1.53,.125,.138,0),(1.61,.122,.145,0),(1.68,.12,.148,0),(1.722,.114,.145,0)]]
    top=[V((.114*math.sin(a),hy-.149*math.cos(a),1.728+.012*math.cos(a/g*1.57))) for a in[g*(1-i/4) for i in range(1,5)]];half=rim+top
    o.append(tube(half+[V((-p.x,p.y,p.z)) for p in reversed(half[:-1])],.0105,mt,8));return o
def glyph(size,mt,kind,place):
    """An angular rune made of short bars, in the XZ plane."""
    K=[[((0,-1),(0,1)),((0,1),(.6,.4)),((0,.2),(.6,-.4))],[((-.5,-1),(-.5,1)),((.5,-1),(.5,1)),((-.5,.5),(.5,-.1))],[((0,-1),(0,1)),((-.6,.3),(0,1)),((.6,.3),(0,1))],[((-.5,1),(.5,.2)),((.5,.2),(-.5,-.2)),((-.5,-.2),(.5,-1))],[((0,-1),(0,1)),((-.5,.5),(.5,-.5)),((.5,.5),(-.5,-.5))],[((-.4,-1),(-.4,1)),((-.4,1),(.5,.5)),((.5,.5),(-.4,0)),((-.4,0),(.5,-1))]][kind%6]
    q=[tube([(a[0]*size,0,a[1]*size),(b[0]*size,0,b[1]*size)],size*.13,mt,4) for a,b in K];o=join(q,'glyph') if len(q)>1 else q[0];o.data.transform(place);return o
def drape(P,src,**w):
    for o in src:P.append(rigid(o,**w))
def tris(o):return sum(len(p.vertices)-2 for p in o.data.polygons)
def slim(o,top):
    top=int(top*MORE);n=tris(o);print('INFO:x',o.name,n)
    if n>top:mods(o,('DECIMATE',dict(ratio=top/n)))
    return o
def flat(name):return bpy.data.materials.get(name) or bpy.data.materials.new(name)
def ship(name,arm,body,glow,weapon,extra=(),size=2048,glowing=(),fast=False):
    """Bake body and props into one texture set and export <name>.glb (body rigged, props loose)."""
    things=[body,weapon]+list(extra)
    for i,o in enumerate(things[1:],1):o.data.transform(T((i*4,0,0)))
    names=[o.name for o in things];count=[]
    for i,o in enumerate(things):
        mods(o,('TRIANGULATE',{}));t=o.data.attributes.new('part','INT','FACE');t.data.foreach_set('value',[i]*len(o.data.polygons));count.append(i)
    al=join(things,'All')
    if not fast:bake(al,'/tmp/art/out/'+name,size,10)
    a=0;out={}
    for i,(n,c) in enumerate(zip(names,count)):
        o=al.copy();o.data=al.data.copy();o.name=n+'_';o.data.name=n;bpy.context.scene.collection.objects.link(o);bm=bmesh.new();bm.from_mesh(o.data);q=bm.faces.layers.int['part']
        bmesh.ops.delete(bm,geom=[f for f in bm.faces if f[q]!=c],context='FACES');bm.to_mesh(o.data);bm.free();o.data.transform(T((-i*4,0,0)));o.data.attributes.remove(o.data.attributes['part']);out[n]=o
        if i:o.vertex_groups.clear()
    bpy.data.objects.remove(al)
    for n,o in out.items():o.name=n
    skin(out['Body'],arm);skin(glow,arm)
    for o in glowing:mods(o,('TRIANGULATE',{}))
    mods(glow,("TRIANGULATE",{}))
    if arm.animation_data:arm.animation_data.action=None
    for x in list(bpy.data.actions):bpy.data.actions.remove(x)
    bpy.ops.wm.save_as_mainfile(filepath='/tmp/art/%s.blend'%name)
    arm.name='Rig';bpy.ops.object.select_all(action='DESELECT')
    for o in[arm,out['Body'],glow]:o.select_set(True)
    kw=dict(use_selection=True,export_image_format='NONE',export_animations=False,export_tangents=True,export_def_bones=False,export_morph=False)
    bpy.ops.export_scene.gltf(filepath='/tmp/art/glb/%s.glb'%name,**kw)
    bpy.ops.object.select_all(action='DESELECT')
    for n,o in out.items():
        if n!='Body':o.select_set(True)
    for o in glowing:o.select_set(True)
    bpy.ops.export_scene.gltf(filepath='/tmp/art/glb/%s_props.glb'%name,**kw)
    for o in list(out.values())+list(glowing):
        if o.name!='Body':o.hide_render=True
    g=flat('Glow');g.use_nodes=True;b=g.node_tree.nodes['Principled BSDF'];b.inputs['Emission Color'].default_value=(*GLOWC.get(name,(1,.4,.1)),1);b.inputs['Emission Strength'].default_value=6
    shot('/tmp/art/%s_a.png'%name,cam=(.9,-4.1,1.5),at=(0,0,1.0),res=(560,640));shot('/tmp/art/%s_b.png'%name,cam=(-1.6,3.8,1.6),at=(0,0,1.0),res=(560,640))
    for o in list(out.values())+list(glowing):o.hide_render=o.name=='Body'
    arm.hide_render=True;glow.hide_render=True;x=0
    for n,o in list(out.items())[1:]:o.location=(x,0,0);[setattr(q,'location',(x,0,0)) for q in glowing if q.name.startswith(n)];x+=1.7
    shot('/tmp/art/%s_c.png'%name,cam=(x/2-.85,-5,.3),at=(x/2-.85,0,.3),res=(560,640))
GLOWC=dict(rune=(.15,.9,1),bell=(1,.35,.06),name=(1,.5,.08),dusk=(.3,.75,1))
