from kit import *
def build(kind='long'):
    st=mat('blade',(.22,.23,.245),(.8,.8,.8),.28,1.,grain=90,wear=.9,bump=.08,spots=(.12,.07,.04));br=mat('hilt',(.10,.075,.05),(.6,.45,.25),.42,1.,grain=80);le=mat('wrap',(.03,.016,.01),(.12,.07,.04),.8,0,grain=140,bump=.6)
    o=[];bm=bmesh.new();rows=[]
    for z,w in[(.07,.030),(.10,.027),(.45,.024),(.78,.019),(.90,.012),(.965,.0008)]:
        k=1 if z<.7 else .5
        rows.append([bm.verts.new(p) for p in[(0,-w,z),(.0045,-w*.45,z),(.0045-.0022*k,-w*.18,z),(.0045-.0022*k,w*.18,z),(.0045,w*.45,z),(0,w,z),(-.0045,w*.45,z),(-.0045+.0022*k,w*.18,z),(-.0045+.0022*k,-w*.18,z),(-.0045,-w*.45,z)]])
    for a,b in zip(rows,rows[1:]):
        for i in range(10):bm.faces.new((a[i],a[(i+1)%10],b[(i+1)%10],b[i]))
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new('blade');bm.to_mesh(me);bm.free();me.materials.append(st);b=link(me,'blade');o.append(b)
    for s in(1,-1):
        o.append(loft('g%d'%s,[(0,.013,.017,0,0),(.05,.010,.013,.004,0),(.09,.008,.011,.012,0),(.115,.013,.016,.02,0),(.128,.004,.005,.022,0)],br,count=8,thick=0,place=Matrix.Translation((0,0,.06))@Matrix.Rotation(-s*math.pi/2,4,'X')))
    o.append(loft('grip',[(-.12,.011,.013,0,0)]+[(-.12+.0135*i,.0125+.002*(i%2),.0155+.002*(i%2),0,0) for i in range(1,13)]+[(.055,.012,.015,0,0)],le,count=10,thick=0))
    o.append(loft('pommel',[(-.165,.003,.003,0,0),(-.16,.016,.02,0,0),(-.142,.021,.027,0,0),(-.125,.014,.017,0,0),(-.115,.01,.012,0,0)],br,count=10,thick=0))
    return join(o,'Sword')
