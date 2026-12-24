from kit import *
bpy.ops.wm.open_mainfile(filepath='/tmp/art/hero.blend')
arm=[o for o in bpy.data.objects if o.type=='ARMATURE'][0]
if 'Shoes' in bpy.data.objects:bpy.data.objects.remove(bpy.data.objects['Shoes'])
le=bpy.data.materials.new('shoe')
# Rows run from heel to toe along -Y.
rows=[(.075,.028,.030,.040),(.055,.040,.048,.050),(.0,.042,.055,.056),(-.05,.045,.045,.047),(-.10,.050,.036,.037),(-.15,.049,.030,.031),(-.185,.036,.024,.025),(-.205,.012,.012,.016)]
bm=bmesh.new();R=[]
for y,w,h,z in rows:
    r=[]
    for i in range(14):
        a=i/14*math.tau;x=w*math.cos(a);q=h*math.sin(a);r.append(bm.verts.new((.115+x-.012*(y<-.1)*0,y,max(.004,z+q*(1 if q>0 else 1.3)))))
    R.append(r)
for a,b in zip(R,R[1:]):
    for i in range(14):bm.faces.new((a[i],a[(i+1)%14],b[(i+1)%14],b[i]))
bm.faces.new(R[0]);bm.faces.new(R[-1]);bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
me=bpy.data.meshes.new('shoe');bm.to_mesh(me);bm.free();me.materials.append(le);s=link(me,'shoe')
for p in me.polygons:p.use_smooth=True
f=s.vertex_groups.new(name='foot_l');b=s.vertex_groups.new(name='ball_l')
for v in me.vertices:
    t=max(0,min(1,(-v.co.y-.08)/.07));f.add([v.index],1-t,'REPLACE');b.add([v.index],t,'REPLACE')
cu=loft('cuff',[(.085,.055,.066,.115,.012),(.12,.053,.062,.113,.014),(.17,.055,.062,.112,.016),(.185,.06,.067,.112,.016)],le,count=14,thick=.004);rigid(cu,calf_l=.6,foot_l=.4)
one=join([s,cu],'shoeL');two=mirror(one);sh=join([one,two],'Shoes');skin(sh,arm)
print('INFO:x',arm.matrix_world.to_scale()[:],[round(c,3) for c in (arm.matrix_world@arm.data.bones['foot_l'].head_local)],[round(c,3) for c in (arm.matrix_world@arm.data.bones['ball_l'].head_local)])
bpy.ops.wm.save_as_mainfile(filepath='/tmp/art/hero.blend')
