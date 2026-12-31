# One layout of the head for every people: the face gets the room, the ears lie apart.
# python head_layout.py <base.npz: points b0 of the neutral man, ids, faces q, uv> head_layout.npz
import bpy,bmesh,sys,numpy as np
d=np.load(sys.argv[-2]);p=d['b0'][d['ids']];q=d['q'];n0=len(p)
from collections import Counter
e=Counter(tuple(sorted((int(a),int(b)))) for f in q for a,b in zip(f,np.roll(f,-1)));adj={}
for k,v in e.items():
    if v==1:
        for a,b in(k,k[::-1]):adj.setdefault(a,[]).append(b)
low=min(adj,key=lambda i:p[i,2]);loop=[low]
while True:
    x=[i for i in adj[loop[-1]] if i not in loop]
    if not x:break
    loop.append(x[0])
loop=np.array(loop);assert len(loop)==48
if np.cross(p[loop[1]]-p[loop[0]],[0,0,1.])@(p[loop[0]]-p[loop].mean(0))<0:loop=loop[::-1]
# The neck: five rings more, down to the collar bones.
rings=[loop];P=list(p);Q=[tuple(int(i) for i in f) for f in q];c=p[loop];a=np.arctan2(c[:,0],-(c[:,1]+.035))
for z0,rx,ry,cy in((1.520,.056,.060,-.040),(1.495,.056,.058,-.030),(1.470,.060,.060,-.022),(1.445,.070,.066,-.014),(1.415,.086,.072,-.008)):
    t=min(1.,(1.55-z0)/.06);tgt=np.c_[rx*np.sin(a),cy-ry*np.cos(a),z0+.012*np.cos(a)*-1];prev=np.array([P[i] for i in rings[-1]])
    k=[.45,.8,1,1,1][len(rings)-1];new=prev*(1-k)+tgt*k;new[:,2]=np.minimum(new[:,2],prev[:,2]-.004)
    ids=np.arange(len(P),len(P)+48);P+=list(new);b=rings[-1]
    for i in range(48):
        j=(i+1)%48;Q.append((int(b[i]),int(b[j]),int(ids[j]),int(ids[i])))
    rings.append(ids)
P=np.array(P)
# every face must look outward like those of the base
f0=q[0];
for g in range(len(q),len(Q)):
    f=Q[g];n=np.cross(P[f[1]]-P[f[0]],P[f[2]]-P[f[1]]);m=P[list(f)].mean(0)
    if n@(m-np.array([0,-.03,m[2]]))<0:Q[g]=f[::-1]
Q=np.array(Q)
bpy.ops.wm.read_factory_settings(use_empty=True)
me=bpy.data.meshes.new('h');me.from_pydata(P.tolist(),[],Q.tolist());o=bpy.data.objects.new('h',me);bpy.context.scene.collection.objects.link(o)
bpy.context.view_layer.objects.active=o;o.select_set(True)
bm=bmesh.new();bm.from_mesh(me);bm.verts.ensure_lookup_table()
# The ear: what stands out of the side of the skull.
ear=lambda v:abs(v.co.x)>.0705 and 1.572<v.co.z<1.640 and -.060<v.co.y<-.022
for f in bm.faces:f.tag=all(ear(v) for v in f.verts)
for x in bm.edges:
    ins=[f.tag for f in x.link_faces];v,w=x.verts
    if len(ins)==2 and ins[0]!=ins[1]:x.seam=True
    if abs(v.co.x)<1e-4 and abs(w.co.x)<1e-4 and (v.co.y+w.co.y)/2>-.045 and (v.co.z+w.co.z)/2>1.40:x.seam=True
    # nostrils, inside
bm.to_mesh(me);print('INFO:x ear faces',sum(f.tag for f in bm.faces),'seams',sum(x.seam for x in bm.edges))
g=o.vertex_groups.new(name='w')
for i,v in enumerate(P):
    w=np.exp(-((v[0]/.055)**2)-(((v[1]+.15)/.05)**2)-((v[2]-1.59)/.06)**2);g.add([i],float(.18+.82*w),'REPLACE')
bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.uv.unwrap(method='MINIMUM_STRETCH',fill_holes=True,iterations=60,use_weights=True,weight_group='w',weight_factor=2.5,margin=.004)
bpy.ops.uv.select_all(action='SELECT')
bpy.ops.object.mode_set(mode='OBJECT')
uv=np.array([[me.uv_layers.active.data[l].uv[:] for l in f.loop_indices] for f in me.polygons])
Q=np.array([list(f.vertices) for f in me.polygons])
np.savez(sys.argv[-1],p=P,q=Q,uv=uv,rings=np.array(rings),old=d['uv'])
