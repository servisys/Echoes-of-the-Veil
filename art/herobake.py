from clips import *
import sword,sys
reset();bpy.ops.wm.open_mainfile(filepath='/tmp/art/hero_raw.blend')
arm=[o for o in bpy.data.objects if o.type=='ARMATURE'][0];hero=bpy.data.objects['Hero']
bpy.context.scene.render.fps=30
fast='fast' in sys.argv
if not fast:bake(hero,'/tmp/art/out/hero',2048,16)
# cape
cloth=mat('capecloth',(.055,.006,.008),(.14,.03,.02),.95,0,grain=150,weave=80,bump=.7,wear=.3,spots=(.018,.008,.007))
bm=bmesh.new();rows=[];n=24;m=20
for j in range(m+1):
    t=j/m;row=[]
    for i in range(n+1):
        u=i/n*2-1;half=.17+.17*t;x=u*half;z=1.455-1.17*t+.05*abs(u)*(1-t)
        y=.115+.10*t**.7+math.sin(u*11+t*2)*.018*(.3+t)-.10*(abs(u)**3)*(1-t*.6)
        if j==m:z+=.055*noise.noise(Vector((i*.9,2,1)))+(.09 if i%7==3 else 0)
        row.append(bm.verts.new((x,y,z)))
    rows.append(row)
for a,b in zip(rows,rows[1:]):
    for i in range(n):bm.faces.new((a[i],a[i+1],b[i+1],b[i]))
me=bpy.data.meshes.new('Cape');bm.to_mesh(me);bm.free();me.materials.append(cloth);cape=link(me,'Cape')
for p in me.polygons:p.use_smooth=True
gs={k:cape.vertex_groups.new(name=k) for k in('spine_03','spine_01','pelvis','thigh_l','thigh_r')}
for v in me.vertices:
    t=max(0,min(1,(1.46-v.co.z)/1.15));s=max(0,1-t*2.2);l=max(0,t-.45)*.75;sd=.5+.5*max(-1,min(1,v.co.x/.2));w={'spine_03':s,'thigh_l':l*sd,'thigh_r':l*(1-sd)};r=1-sum(w.values());w['spine_01']=r*(1-t);w['pelvis']=r*t
    for k,x in w.items():gs[k].add([v.index],x,'REPLACE')
if not fast:bake(cape,'/tmp/art/out/cape',512,12)
sw=sword.build()
if not fast:bake(sw,'/tmp/art/out/sword',512,16)
for o in(hero,cape):skin(o,arm)
r=Rig(arm);author(r)
bpy.ops.wm.save_as_mainfile(filepath='/tmp/art/hero.blend')
print('TRIS',[a.name for a in r.acts])
