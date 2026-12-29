# Fox and wolf: blended round shapes, simplified, painted by position.
import numpy as np,bpy,sys
from skimage.measure import marching_cubes
def smin(a,b,k):
    h=np.clip(.5+.5*(b-a)/k,0,1);return b*(1-h)+a*h-k*h*(1-h)
def cone(p,a,b,r,s,sq=(1,1,1)):
    q=np.array(sq);p=p/q;a=np.array(a)/q;b=np.array(b)/q;d=b-a;t=np.clip(((p-a)@d)/(d@d),0,1)
    return (np.linalg.norm(p-a-t[...,None]*d,axis=-1)-(r+(s-r)*t))*min(sq)
def ball(p,c,r):
    r=np.array(r)*np.ones(3);k=np.linalg.norm((p-c)/r,axis=-1);return (k-1)*r.min()
def chain(p,pts,k):
    d=None
    for a,b in zip(pts,pts[1:]):
        e=cone(p,a[:3],b[:3],a[3],b[3]);d=e if d is None else smin(d,e,k)
    return d
import os
MORE=float(os.environ.get('MORE','1'))
def solid(f,lo,hi,h,tris,name,paint):
    if name.startswith('Wolf') and MORE>1:h*=.6;tris=int(tris*MORE)
    ax=[np.arange(l,u+h,h) for l,u in zip(lo,hi)];p=np.stack(np.meshgrid(*ax,indexing='ij'),-1)
    v,t,_,_=marching_cubes(f(p),0,spacing=(h,)*3);v=v+np.array(lo)
    me=bpy.data.meshes.new(name);me.from_pydata([(x,-z,y) for x,y,z in v],[],[tuple(int(i) for i in q) for q in t]);me.update()
    o=bpy.data.objects.new(name,me);bpy.context.scene.collection.objects.link(o)
    import bmesh;bm=bmesh.new();bm.from_mesh(me);bmesh.ops.recalc_face_normals(bm,faces=bm.faces);bm.to_mesh(me);bm.free()
    m=o.modifiers.new('d','DECIMATE');m.ratio=min(1,tris/len(t));bpy.context.view_layer.objects.active=o;o.select_set(True)
    for x in bpy.context.selected_objects:x.select_set(x==o)
    bpy.ops.object.modifier_apply(modifier='d');me=o.data
    for q in me.polygons:q.use_smooth=True
    c=me.color_attributes.new('Color','FLOAT_COLOR','POINT');uv=me.uv_layers.new(name='UV');P=np.array([(q.co.x,q.co.z,-q.co.y) for q in me.vertices]);N=np.array([(q.normal.x,q.normal.z,-q.normal.y) for q in me.vertices])
    rgb,fur,glow=paint(P,N)
    for i in range(len(P)):c.data[i].color=(*rgb[i],float(fur[i]))
    for l in me.loops:uv.data[l.index].uv=(float(glow[l.vertex_index]),0)
    mt=bpy.data.materials.get('fur') or bpy.data.materials.new('fur');me.materials.append(mt);print(name,len(me.polygons))
H=lambda s:np.array([(int(s[i:i+2],16)/255)**2.2 for i in(0,2,4)])
def st(a,b,x):t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def mix(a,b,t):return a*(1-t[:,None])+b*t[:,None]
def ear(p,s,c,tip,r,depth):
    # A flattened cone, hollow in front.
    a=np.array(c)*(s,1,1);b=np.array(tip)*(s,1,1)
    e=cone(p,a,b,r,r*.12,(1,1,.5));return np.maximum(e,-cone(p,a+(0,.0,-depth),b+(0,-r*.7,-depth),r*.72,r*.05,(1,1,.6)))
def head(p,d,c,r,mz,k,ears):
    c=np.array(c);d=smin(d,ball(p,c,(r,r*.93,r*1.06)),k)
    for s in(-1,1):d=smin(d,ball(p,c+(s*r*.52,-r*.28,-r*.12),r*.6),k*.6)
    (a,ra),(b,rb)=mz;d=smin(d,cone(p,a,b,ra,rb),k*.6);d=smin(d,cone(p,np.array(a)-(0,ra*.55,0),np.array(b)+(0,-rb*.9,rb*1.3),ra*.6,rb*.6),k*.25)
    for s in(-1,1):d=smin(d,ear(p,s,*ears),k*.22)
    return d
def fox():
    def body(p):
        d=chain(p,[(0,.49,.31,.115),(0,.515,.08,.105),(0,.495,-.2,.14)],.08);d=smin(d,chain(p,[(0,.55,-.22,.12),(0,.68,-.37,.095),(0,.8,-.45,.085)],.05),.07)
        d=smin(d,ball(p,(0,.60,-.38),(.085,.13,.075)),.05)
        for s in(-1,1):d=smin(d,ball(p,(s*.085,.48,.29),(.065,.11,.1)),.05);d=smin(d,ball(p,(s*.09,.47,-.25),(.055,.1,.075)),.05)
        d=head(p,d,(0,.865,-.5),.108,(((0,.845,-.575),.055),((0,.815,-.745),.021)),.05,((.066,.93,-.475),(.105,1.125,-.455),.055,.03))
        return smin(d,ball(p,(0,.824,-.762),.017),.008)
    def paint(p,n):
        x,y,z=p.T;w=.5+.5*np.sin(x*61+z*47)*np.sin(y*53+z*31)
        c=np.tile(H('e9f3fb'),(len(p),1));c=mix(c,H('7fa3bb'),st(-.1,.75,n[:,1]+.18*w)*st(.44,.56,y));c=mix(c,H('5d8199'),st(.5,1,n[:,1])*st(-.35,-.1,z)*.7)
        top=st(.895,.93,y)*(z<-.38);c=mix(c,H('6f95ae'),top*.8);front=st(.05,-.5,n[:,2]*-1);e=(y>.965)
        c=mix(c,H('2b2c48'),(st(1.02,1.09,y)*e));hollow=e*(n[:,2]<-.35);c=mix(c,H('79fff1'),hollow*.75)
        nose=st(-.742,-.752,z);c=mix(c,H('15131f'),nose);bridge=st(-.6,-.7,z)*st(.2,.8,n[:,1]);c=mix(c,H('8fb1c6'),bridge*(1-nose)*.7)
        fur=1-.0*x;fur=fur*(1-.75*st(-.52,-.62,z))*(1-.6*e);fur=np.where(nose>.2,0,fur);return c,fur,hollow*.6
    solid(body,(-.24,.27,-.8),(.24,1.17,.47),.011,2600,'FoxBody',paint)
    def legp(p,n):
        x,y,z=p.T;c=mix(np.tile(H('dbe9f3'),(len(p),1)),H('262544'),st(-.13,-.27,y));c=mix(c,H('79fff1'),st(-.425,-.45,y)*.5);return c,1-.85*st(-.1,-.3,y),st(-.425,-.45,y)*.4
    solid(lambda p:smin(chain(p,[(0,.02,0,.07),(0,-.16,.02,.045),(0,-.3,0,.028),(0,-.405,.006,.026)],.03),ball(p,(0,-.43,-.022),(.037,.03,.052)),.02),(-.1,-.48,-.12),(.1,.12,.12),.009,520,'FoxFore',legp)
    solid(lambda p:smin(chain(p,[(0,.02,0,.095),(0,-.14,-.045,.06),(0,-.255,.05,.032),(0,-.4,.03,.026)],.03),ball(p,(0,-.43,.0),(.037,.03,.052)),.02),(-.12,-.48,-.14),(.12,.14,.14),.009,560,'FoxHind',legp)
    def tp(p,n):
        x,y,z=p.T;c=mix(np.tile(H('e9f3fb'),(len(p),1)),H('7fa3bb'),st(-.2,.8,n[:,1])*.9);g=st(.6,.72,z);return mix(c,H('79fff1'),g),1.+.8*st(.1,.4,z),g*.8
    solid(lambda p:chain(p,[(0,.0,-.04,.05),(0,-.02,.16,.07),(0,.05,.4,.11),(0,.17,.62,.085),(0,.3,.82,.012)],.08),(-.17,-.17,-.12),(.17,.36,.87),.013,700,'FoxTail',tp)
def wolf():
    def body(p):
        d=chain(p,[(0,.9,.46,.215),(0,.93,.1,.2),(0,.9,-.36,.3)],.16);d=smin(d,ball(p,(0,1.1,-.38),(.27,.25,.34)),.14)
        d=smin(d,chain(p,[(0,1.08,-.55,.25),(0,1.2,-.78,.185),(0,1.29,-.93,.15)],.08),.12);d=smin(d,ball(p,(0,.92,-.66),(.16,.22,.13)),.1)
        for s in(-1,1):d=smin(d,ball(p,(s*.17,.86,.45),(.125,.21,.2)),.08);d=smin(d,ball(p,(s*.2,.88,-.46),(.12,.22,.17)),.08)
        d=head(p,d,(0,1.31,-.98),.172,(((0,1.27,-1.1),.1),((0,1.2,-1.36),.055)),.07,((.105,1.42,-.93),(.165,1.66,-.86),.075,.045))
        for s in(-1,1):d=smin(d,ball(p,(s*.075,1.375,-1.09),(.05,.026,.06)),.025)
        return smin(d,ball(p,(0,1.225,-1.4),(.036,.03,.028)),.012)
    def paint(p,n):
        x,y,z=p.T;w=.5+.5*np.sin(x*31+z*27)*np.sin(y*29+z*17)
        c=np.tile(H('5a4c56'),(len(p),1));c=mix(c,H('231f2a'),st(-.05,.7,n[:,1]+.25*w));c=mix(c,H('94806f'),st(.1,.8,-n[:,1])*.8);c=mix(c,H('8d7868'),st(-1.02,-1.15,z)*st(.6,-.2,n[:,1])*.8)
        e=y>1.5;c=mix(c,H('1c1922'),e*1.);nose=st(-1.395,-1.405,z)*(y>1.2);c=mix(c,H('0d0b10'),nose)
        fur=(1+.7*st(-.1,-.5,z)*st(1.,1.2,y))*(1-.8*st(-1.05,-1.2,z))*(1-.65*e);return c,np.where(nose>.2,0,fur),0*x
    solid(body,(-.42,.5,-1.48),(.42,1.72,.76),.02,3000,'WolfBody',paint)
    def legp(p,n):
        x,y,z=p.T;c=mix(np.tile(H('4b404a'),(len(p),1)),H('1d1a22'),st(-.25,-.6,y));return c,1-.8*st(-.2,-.55,y),0*x
    paw=lambda p,z:smin(ball(p,(0,-.785,z),(.085,.06,.12)),smin(ball(p,(-.04,-.8,z-.09),(.036,.04,.05)),ball(p,(.04,-.8,z-.09),(.036,.04,.05)),.01),.02)
    solid(lambda p:smin(chain(p,[(0,.02,0,.165),(0,-.28,.05,.105),(0,-.55,0,.06),(0,-.74,.01,.056)],.06),paw(p,-.04),.03),(-.2,-.87,-.26),(.2,.22,.22),.017,620,'WolfFore',legp)
    solid(lambda p:smin(chain(p,[(0,.02,0,.2),(0,-.25,-.09,.13),(0,-.47,.11,.065),(0,-.74,.06,.054)],.06),paw(p,0),.03),(-.24,-.87,-.26),(.24,.26,.26),.017,660,'WolfHind',legp)
    def tp(p,n):
        x,y,z=p.T;c=mix(np.tile(H('514450'),(len(p),1)),H('221e29'),st(-.2,.8,n[:,1]));return mix(c,H('14121a'),st(.55,.8,z)),1.+.5*st(.1,.4,z),0*x
    solid(lambda p:chain(p,[(0,.0,-.06,.09),(0,-.08,.2,.1),(0,-.25,.48,.13),(0,-.42,.72,.09),(0,-.53,.9,.015)],.1),(-.2,-.6,-.2),(.2,.15,.97),.02,600,'WolfTail',tp)
bpy.ops.wm.read_factory_settings(use_empty=True);fox();wolf()
bpy.ops.export_scene.gltf(filepath=os.environ.get('RICH','/home/claude/Echoes-of-the-Veil/assets/')+'characters/beasts.glb',export_format='GLB',export_vertex_color='ACTIVE',export_all_vertex_colors=True,export_materials='PLACEHOLDER')
