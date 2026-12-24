# Split the baked hero into equipment pieces that share one texture set,
# and model the starting blade, the staff and the jewels.
from kit import *
import sword
bpy.ops.wm.open_mainfile(filepath='/tmp/art/hero_tag.blend')
m=bpy.data.objects['Hero'].data;dom=dominant(bpy.data.objects['Hero'])
def tag(p):
    n=m.materials[p.material_index].name.split('#')
    if len(n)>1:return n[1]
    return 'Skirt' if n[0]=='wool' else 'Helm' if all(dom[v]=='Head' for v in p.vertices) else 'Hero'
tags=[tag(p) for p in m.polygons]
bpy.ops.wm.open_mainfile(filepath='/tmp/art/hero_onepiece.blend')
hero=bpy.data.objects['Hero'];arm=[o for o in bpy.data.objects if o.type=='ARMATURE'][0];assert len(tags)==len(hero.data.polygons)
for slot in('Boots','Arms','Shoulders','Mantle','Helm','Skirt','Hero'):
    o=hero.copy();o.data=hero.data.copy();o.name=slot if slot!='Hero' else 'Core';bpy.context.scene.collection.objects.link(o)
    bm=bmesh.new();bm.from_mesh(o.data);bm.faces.ensure_lookup_table()
    bmesh.ops.delete(bm,geom=[f for f in bm.faces if tags[f.index]!=slot],context='FACES');bm.to_mesh(o.data);bm.free()
bpy.data.objects.remove(hero);bpy.data.objects['Core'].name='Hero'
def plain(n):
    x=bpy.data.materials.new(n);return x
gold,gem=plain('gold'),plain('gem')
A=Matrix.Translation;Rx=lambda d,a:Matrix.Rotation(math.radians(d),4,a)
# Amulet: chain over the breastplate and a faceted stone in a setting.
P=[];bm=bmesh.new()
import mathutils
body=bpy.data.objects['Hero'];tree=mathutils.bvhtree.BVHTree.FromPolygons([v.co for v in body.data.vertices],[p.vertices[:] for p in body.data.polygons])
def on(x,z,lift=.006):
    h=tree.ray_cast(Vector((x,-1,z)),Vector((0,1,0)));return Vector((x,(h[0].y if h[0] else -.15)-lift,z))
def link_ring(p,n,s):
    o=loft('l',[(-.0016,s,s*.6,0,0),(.0016,s,s*.6,0,0)],gold,count=6,thick=.0014,bevel=0,place=A(p)@n);return o
for s in(1,-1):
    for i in range(12):
        t=i/11;P.append(link_ring(on(s*(.082*(1-t)+.012*t),1.455-.13*t,.004),Rx(90,'X')@Rx(90 if i%2 else 0,'Z'),.0075))
c=on(0,1.30,.004)
P.append(loft('set',[(-.004,.03,.034,0,0),(.004,.032,.037,0,0),(.01,.024,.028,0,0)],gold,count=8,thick=.002,bevel=0,place=A(c)@Rx(90,'X')))
am=join(P,'Amulet');rigid(am,spine_03=1.)
ge=loft('Gem',[(0,.022,.026,0,0),(.008,.023,.027,0,0),(.018,.013,.016,0,0),(.0185,.001,.001,0,0)],gem,count=8,thick=0,place=A(c)@Rx(90,'X'));ge.name='Gem';rigid(ge,spine_03=1.)
# Ring power shown as a stone on the back of both gauntlets.
R=[]
arms=bpy.data.objects['Arms'];at=mathutils.bvhtree.BVHTree.FromPolygons([v.co for v in arms.data.vertices],[p.vertices[:] for p in arms.data.polygons])
h=at.ray_cast(Vector((.60,-.012,2)),Vector((0,0,-1)))[0];print('INFO:x arm',h)
g=loft('ag',[(-.004,.024,.015,0,0),(.004,.024,.015,0,0),(.012,.013,.008,0,0),(.0125,.001,.001,0,0)],gem,count=8,thick=0,place=A(h));rigid(g,lowerarm_l=1.)
rg=join([g,mirror(g)],'ArmGem')
for o in(am,ge,rg):skin(o,arm)
# Starting blade: shorter, broad and unadorned. Shares the sword texture.
old=bpy.data.objects['Sword']
print('INFO:x',[(o.name,len(o.data.polygons)) for o in bpy.data.objects if o.type=='MESH'])
bpy.ops.wm.save_as_mainfile(filepath='/tmp/art/hero.blend')
# Staff
reset()
wood=mat('ash',(.06,.032,.016),(.2,.13,.07),.75,0,grain=90,bump=.8,wear=.7,spots=(.025,.014,.008));br=mat('hilt',(.10,.075,.05),(.6,.45,.25),.42,1.,grain=80);le=mat('wrap',(.03,.016,.01),(.12,.07,.04),.8,0,grain=140,bump=.6)
o=[loft('shaft',[(-.72+.06*i,.0135+.003*math.sin(i*1.9)+.002*(i>18),.0135+.003*math.cos(i*2.3)+.002*(i>18),.006*math.sin(i*.8),.006*math.cos(i*.6)) for i in range(28)],wood,count=10,thick=0),
   loft('foot',[(-.78,.003,.003,0,0),(-.74,.016,.016,0,0),(-.66,.019,.019,0,0),(-.65,.015,.015,0,0)],br,count=10,thick=0),
   loft('grip',[(-.13+.013*i,.018+.002*(i%2),.018+.002*(i%2),0,0) for i in range(20)],le,count=10,thick=0),
   loft('neck',[(.84,.02,.02,0,0),(.86,.027,.027,0,0),(.90,.025,.025,0,0),(.915,.02,.02,0,0)],br,count=10,thick=0)]
for k in range(4):
    a=k*math.pi/2;b=[]
    for i in range(9):
        t=i/8;r=.016+.062*math.sin(t*math.pi*.86)**.8;b.append((.89+.24*t,.0105*(1-.75*t),.0105*(1-.75*t),r*math.cos(a+t*.7),r*math.sin(a+t*.7)))
    o.append(loft('claw%d'%k,b,wood,count=6,thick=0))
s=join(o,'Staff');bake(s,'/tmp/art/out/staff',512,12)
st=loft('Stone',[(.935,.001,.001,0,0),(.965,.03,.03,0,0),(1.01,.036,.036,0,0),(1.05,.022,.022,0,0),(1.085,.001,.001,0,0)],plain('gem'),count=6,thick=0);st.name='Stone'
bpy.ops.object.select_all(action='DESELECT');s.select_set(True);st.select_set(True)
bpy.ops.export_scene.gltf(filepath='/tmp/art/glb/hero_staff.glb',use_selection=True,export_image_format='NONE',export_animations=False,export_tangents=True)
shot('/tmp/art/staff.png',cam=(0,-2.6,.3),at=(0,0,.2),res=(300,600))
