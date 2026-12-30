# What the later peoples carry besides their heads. python races.py  (writes races.glb)
# Tusks of the orc, ears of orc and goblin for when a helm hides the rest, the
# rings of the goblin, the pan of the hill folk. Shapes and paints are in kin.py.
import os,sys
HERE=os.path.dirname(os.path.abspath(__file__))
code=open(os.path.join(HERE,'kin.py')).read().split('OUT=[]')[0]
exec(compile(code,os.path.join(HERE,'kin.py'),'exec'),globals())
OUT=[]
def tube(bm,line,radii,n=8):
    rows=[(c,(line[min(i+1,len(line)-1)]-line[max(i-1,0)]),r) for i,(c,r) in enumerate(zip(line,radii))];return lathe(bm,rows,n)
def tusks(name,long,thick):
    bm=bmesh.new()
    for s in(1,-1):
        line=[];radii=[]
        for q in range(9):
            t=q/8;line.append(V((s*(.0215+.009*math.sin(t*1.7)),-.140-.019*math.sin(min(1.,t*1.6)*1.57),1.556+long*t)));radii.append(thick*(1-t)**.65+.0004)
        tube(bm,line,radii)
    OUT.append(make(name,bm,human))
tusks('Tusks0',.042,.0068);tusks('Tusks1',.027,.0050)
def ears(bm):bmesh.ops.delete(bm,geom=[v for v in bm.verts if ear(v.co)<.12],context='VERTS')
def out(f):return lambda c:f(c)+V((.040 if c.x>0 else -.040,-.01,.0))
OUT.append(make('Ears5',skin,out(orc),p_orc,1,ears));OUT.append(make('Ears6',skin,out(goblin),p_goblin,1,ears))
def ring(bm,at,r,w,n=14):
    line=[at+V((0,math.sin(i/n*math.tau)*r,math.cos(i/n*math.tau)*r)) for i in range(n+1)];prev=None
    uv=bm.loops.layers.uv.verify()
    for i in range(n+1):
        a=i/n*math.tau;d=V((0,math.sin(a),math.cos(a)));row=[bm.verts.new(at+d*(r+w*math.cos(j/5*math.tau))+V((w*math.sin(j/5*math.tau),0,0))) for j in range(5)]
        if prev:
            for j in range(5):bm.faces.new((prev[j],prev[(j+1)%5],row[(j+1)%5],row[j]))
        prev=row
    return bm
# Three rings, two on one ear: found, not bought together.
bm=bmesh.new()
for x,y,z,r in((.128,-.012,1.612,.011),(.150,.000,1.624,.009),(-.138,-.006,1.614,.012)):ring(bm,V((x,y,z)),r,.0022)
OUT.append(make('Rings6',bm,human))
# The pan hangs from the belt at the back: a dish, its rim and the handle.
bm=bmesh.new();lathe(bm,[(V((0,.0,0)),V((0,1,0)),.002),(V((0,.0,0)),V((0,1,0)),.085),(V((0,-.032,0)),V((0,1,0)),.108),(V((0,-.036,0)),V((0,1,0)),.110),(V((0,-.030,0)),V((0,1,0)),.103),(V((0,-.006,0)),V((0,1,0)),.080),(V((0,-.006,0)),V((0,1,0)),.002)],20)
tube(bm,[V((0,-.030,.100)),V((0,-.024,.150)),V((0,-.020,.215)),V((0,-.024,.250))],[.010,.0085,.0095,.0110],7)
OUT.append(make('Pan7',bm,human))
bpy.ops.object.select_all(action='DESELECT')
for o in OUT:o.select_set(True);print('INFO:x',o.name,len(o.data.vertices))
bpy.ops.export_scene.gltf(filepath=D+'races.glb',use_selection=True,export_image_format='NONE',export_animations=False,export_yup=True,export_tangents=False,export_vertex_color='ACTIVE',export_morph=False)
