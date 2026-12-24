# The valley's other guardians. python foes.py rune|bell|name|dusk
import sys
from forge import *
HIP=.943;who=sys.argv[1];reset();random.seed(5);G=[];P=[]
def limbs(d):return any(b.startswith(('hand','index','middle','ring','pinky','thumb')) for b in d)
steel=mat('steel',(.10,.115,.14),(.6,.62,.66),.38,1.,grain=60,spots=(.05,.05,.07),wear=.9)
bronze=mat('bronze',(.20,.115,.05),(.72,.5,.24),.42,1.,grain=40,wear=.85,spots=(.05,.13,.10))
iron=mat('iron',(.06,.055,.055),(.4,.36,.33),.55,1.,grain=50,wear=.8,spots=(.13,.05,.025))
void=mat('void',(.004,.004,.005),(.006,.006,.006),1.,0,wear=0)
bone=mat('bone',(.40,.35,.27),(.7,.65,.53),.55,0,grain=50,bump=.3,wear=.6,spots=(.2,.13,.08))
wood=mat('wood',(.06,.032,.018),(.2,.13,.08),.75,0,grain=90,bump=.8,wear=.7)
leather=mat('leather',(.032,.018,.012),(.13,.08,.05),.72,0,grain=120,bump=.6,wear=.6)
gl=flat('Glow')
def common(cloth,file='clothed-casual.glb'):
    arm,body=load(file,['garment_sh','hair','brows','eyes'],wear=['garment_male'])
    P.append(shell(body,'under',lambda c,d:c.z<1.5 and not(d<={'Head'}) and not limbs(d),.007,0,cloth))
    return arm,body
def finish(body,tops):
    o=join(P,'Body');bpy.data.objects.remove(body);slim(o,tops);g=join(G,'Glow');slim(g,3000);return o,g
if who=='rune':
    cloth=mat('cloth',(.030,.022,.052),(.12,.09,.17),.95,0,grain=140,weave=80,bump=.7,wear=.35,spots=(.012,.010,.02))
    veil=mat('veil',(.075,.060,.095),(.2,.17,.24),.95,0,grain=150,weave=90,bump=.7,wear=.3)
    skn=mat('skin',(.16,.165,.19),(.24,.24,.27),.6,0,grain=120,bump=.3,wear=.1)
    arm,body=common(cloth)
    P.append(shell(body,'hands',lambda c,d:limbs(d),0,0,skn))
    P.append(robe(1.03,.02,.165,.36,cloth,folds=13,depth=.034,rag=.09,seed=2))
    P.append(robe(1.02,.34,.185,.33,veil,folds=9,depth=.03,rag=.14,arc=(.55,math.tau-.55),seed=5))
    for s in(1,-1):P.append(sleeve(s,cloth,.2,.74,.075,.15,.36,rag=.08));P.append(sleeve(s,veil,.18,.5,.088,.13,.16,rag=.07))
    P.append(cowl(1.52,1.24,.085,.27,veil,rag=.07,folds=11,drop=.05));P.append(cowl(1.53,1.36,.085,.225,cloth,rag=.03,folds=13,seed=2))
    drape(P,[liner(void)]+hood(veil,g=.68,peak=.07),Head=1.)
    # a blank mask with three burning slits
    drape(P,[loft('mask',H((1.475,.02,.08,hy-.045),(1.50,.045,.092,hy-.04),(1.55,.068,.105,hy-.03),(1.62,.078,.112,hy-.025),(1.68,.076,.112,hy-.022),(1.725,.055,.095,hy-.022)),bone,count=22,arc=(-1.15,1.15),thick=.007)],Head=1.)
    for x,a,b in((0,1.525,1.70),(.034,1.60,1.665),(-.034,1.60,1.665)):
        y=hy-.142+.011*(x!=0);drape(G,[tube([(x,y+.012*abs(t-.5),a+(b-a)*t) for t in[i/6 for i in range(7)]],[.0045*math.sin(math.pi*(.08+.84*i/6)) for i in range(7)],gl,6)],Head=1.)
    drape(P,[loft('collar',[(1.445,.155,.128,0,-.012),(1.475,.135,.116,0,-.014),(1.505,.118,.108,0,-.018)],bronze,count=30,thick=.006)],spine_03=.9,neck_01=.1)
    P.append(rigid(loft('belt',[(1.0,.18,.155,0,0),(1.03,.187,.16,0,0),(1.07,.176,.152,0,0)],bronze,thick=.006),pelvis=.6,spine_01=.4))
    # rune strips from belt and shoulders
    for i,x in enumerate((-.075,0,.075)):
        l=.62-.1*abs(i-1);y=-.178+.012*abs(i-1);o=strip([(x*(1+.5*t),y-.10*t,1.0-l*t) for t in[k/7 for k in range(8)]],.030,veil,rag=.05);P.append(rigid(o,pelvis=.75,thigh_r=.125,thigh_l=.125))
        for k in range(4 if i==1 else 3):t=(k+.7)/(4.6 if i==1 else 4);drape(G,[glyph(.022,gl,k+i*2,T((x*(1+.5*t),y-.10*t-.008,1.0-l*t)))],pelvis=.75,thigh_r=.125,thigh_l=.125)
    for s,k in((1,'l'),(-1,'r')):
        for j in(0,1):
            x=s*(.13+.07*j);o=strip([(x*(1+.1*t),.135+.05*t-.02*j,1.40-.03*j-(.75-.2*j)*t) for t in[q/6 for q in range(7)]],.028,cloth,rag=.06);P.append(rigid(o,spine_03=.8,spine_01=.2))
            for q in range(3):t=(q+.8)/4;drape(G,[glyph(.02,gl,q+j*3,T((x*(1+.1*t),.144+.05*t-.02*j,1.40-.03*j-(.75-.2*j)*t)))],spine_03=.8,spine_01=.2)
    # needle staff
    w=[tube([(0,0,-.75+.1*i) for i in range(17)],[.0125+.002*(i%2) for i in range(17)],wood,8),tube([(0,0,.85),(0,0,1.0),(0,0,1.32)],[.02,.016,.0008],steel,8),tube([(0,.0+.09*math.sin(a),.98-.09*math.cos(a)) for a in[math.radians(-150+300*i/16) for i in range(17)]],[.004+.009*math.sin(math.pi*i/16) for i in range(17)],bronze,8)]
    for z in(-.7,.2,.82):w.append(loft('b',[(z-.03,.017,.017,0,0),(z,.024,.024,0,0),(z+.03,.017,.017,0,0)],bronze,count=10,thick=0))
    wg=[tube([(.019*math.sin(t*22),.019*math.cos(t*22),.24+.56*t) for t in[i/60 for i in range(61)]],.0042,gl,4)]
    halo=[tube([(.66*math.cos(a),0,.66*math.sin(a)) for a in[i/64*math.tau for i in range(65)]],.011,bronze,6)];hg=[]
    for i in range(8):
        a=i*math.tau/8;m=R(-math.degrees(a),'Y')@T((0,0,.69));l=.13 if i%2 else .19
        b=loft('stone',[(-l*.8,.012,.01,0,0),(-l*.6,.05,.022,0,0),(l*.6,.062,.026,0,0),(l,.012,.01,0,0)],steel,count=6,thick=0,place=m);halo.append(b);hg.append(glyph(.035,gl,i,m@T((0,-.027,.0))));hg.append(glyph(.035,gl,i,m@T((0,.027,.0))))
    sc=[tube([(0,.03*math.sin(i*.35),-.85+.1*i) for i in range(20)],[.015+.002*(i%2) for i in range(20)],wood,8)]
    bl=[]
    for i in range(15):t=i/14;a=t*1.75;bl.append(((-.10-.86*math.sin(a),1.02+.16*math.sin(a*1.5)-.42*(1-math.cos(a))),.085*(1-t)**.6+.002))
    out=[(y,z+w) for(y,z),w in bl]+[(y+.02,z-w) for(y,z),w in reversed(bl)];bm=bmesh.new()
    U=[[bm.verts.new((x,y,z)) for x,y,z in((0,y,z+w),(.011*(1-i/15),y,z+w*.4),(0,y+.02,z-w),(-.011*(1-i/15),y,z+w*.4))] for i,((y,z),w) in enumerate(bl)]
    for a,b in zip(U,U[1:]):
        for k in range(4):bm.faces.new((a[k],a[(k+1)%4],b[(k+1)%4],b[k]))
    sc.append(raw('bl',bm,steel));sc.append(loft('sk',[(.93,.022,.024,0,0),(.96,.04,.05,0,0),(1.06,.04,.05,0,0),(1.10,.018,.02,0,0),(1.2,.001,.001,0,0)],bronze,count=10,thick=0))
    body,g=finish(body,21000)
    ship(who,arm,body,g,join(w,'Weapon'),[join(halo,'Halo'),join(sc,'Scythe')],glowing=[join(wg,'WeaponGlow') if len(wg)>1 else wg[0],join(hg,'HaloGlow')])
elif who=='bell':
    rag=mat('rag',(.045,.034,.026),(.13,.10,.08),1.,0,grain=140,weave=70,bump=.8,wear=.3,spots=(.02,.015,.012))
    skn=mat('skin',(.21,.165,.15),(.33,.26,.23),.62,0,grain=60,bump=.5,wear=.25,spots=(.14,.06,.055),dirt=(.05,.03,.028))
    apron=mat('apron',(.055,.028,.017),(.18,.11,.07),.75,0,grain=80,bump=.8,wear=.7,spots=(.02,.012,.01))
    arm,body=load('extreme-heavy.glb',['garment_sh','hair','brows','eyes'],wear=['garment_male'])
    # Bring the big skeleton to the hero's hip height, so that it can share his clips.
    k=HIP/arm.data.bones["pelvis"].head_local.z;print('INFO:x hip',arm.data.bones['pelvis'].head_local.z,k)
    arm.data.transform(S((k,k,k,1)));body.data.transform(S((k,k,k,1)));B=arm.data.bones;sh=B['upperarm_l'].head_local;el=B['lowerarm_l'].head_local;ha=B['hand_l'].head_local;hd=B['Head'].head_local;nk=B['neck_01'].head_local
    print('INFO:x',sh[:],el[:],ha[:],hd[:],nk[:],max(v.co.z for v in body.data.vertices))
    P.append(shell(body,'skin',lambda c,d:c.z>.96 and not d<={'Head'},lambda p:(.03+.03*max(0,1-abs(p.z-1.10)/.16) if abs(p.x)<.17 else (.024 if abs(p.x)<ha.x-.03 else .006)),0,skn,smooth=1));P.append(shell(body,'legs',lambda c,d:c.z<1.02 and not limbs(d),.012,0,rag,smooth=1))
    P.append(shell(body,'boot',lambda c,d:any(b.startswith(('foot','ball','calf')) for b in d) and c.z<.30,.024,.005,leather,smooth=2))
    f=lambda x,z:1
    P.append(shell(body,'apron',lambda c,d:.92<c.z<nk.z-.14 and c.y<.0 and abs(c.x)<.23-.10*max(0,(c.z-1.15)/.3) and not d<={'upperarm_l'} and not d<={'upperarm_r'},lambda p:.045+.03*max(0,1-abs(p.z-1.10)/.16),.007,apron,smooth=4))
    P.append(robe(1.0,.36,.205,.30,apron,folds=6,depth=.016,rag=.06,arc=(-1.15,1.15),seed=3,flat=.95,n=40));P.append(robe(.99,.30,.195,.29,rag,folds=11,depth=.03,rag=.12,arc=(1.0,math.tau-1.0),seed=8,flat=.95,n=50))
    P.append(rigid(loft('belt',[(.95,.213,.203,0,0),(.965,.222,.212,0,0),(1.02,.222,.212,0,0),(1.035,.212,.202,0,0)],iron,thick=.01),pelvis=1.))
    def link_ring(p,d,up,s,mt=iron):
        d=d.normalized();x=d.cross(up).normalized();pts=[p+d*s*1.35*math.cos(a)+x*s*.8*math.sin(a) for a in[i/10*math.tau for i in range(11)]];return tube(pts,s*.24,mt,5)
    def chain(pts,s):
        pts=[V(p) for p in pts];out=[];L=0;nxt=0
        for a,b in zip(pts,pts[1:]):
            d=b-a
            while nxt<=L+d.length:
                q=a+d*((nxt-L)/d.length);u=V((q.x*.6,q.y,0)).normalized() if abs(q.x)<.35 else V((0,q.y-sh.y,q.z-sh.z)).normalized();r=d.normalized().cross(u);out.append(link_ring(q,d,u if len(out)%2 else (u+r).normalized(),s));nxt+=s*2.05
            L+=d.length
        return out
    import mathutils
    tr=mathutils.bvhtree.BVHTree.FromPolygons([v.co for v in body.data.vertices],[p.vertices[:] for p in body.data.polygons])
    def on(a,z,l):h=tr.ray_cast(V((math.sin(a)*1.0,-math.cos(a)*1.0,z)),V((-math.sin(a),math.cos(a),0)));return h[0]+V((math.sin(a),-math.cos(a),0))*l if h[0] else V((.2*math.sin(a),-.2*math.cos(a),z))
    ph=[on(-.62+1.24*t,nk.z-.10-.42*t,.085) for t in[i/12 for i in range(13)]];pb=[on(math.pi+.62-1.24*t,nk.z-.10-.42*(1-t),.065) for t in[i/12 for i in range(13)]]
    drape(P,chain(ph,.026)+chain(pb,.026),spine_03=.7,spine_01=.3)
    for s,kk in((1,'l'),(-1,'r')):
        c=(el+ha)/2;l=(ha-el).length;co=[V((s*(el.x+l*(.25+.6*t)),c.y+.082*math.cos(t*19),c.z+.082*math.sin(t*19))) for t in[i/46 for i in range(47)]];drape(P,chain(co,.017),**{'lowerarm_'+kk:1.})
        drape(P,[loft('cuff',[(-.03,.076,.076,0,0),(0,.086,.086,0,0),(.03,.080,.080,0,0)],iron,count=18,place=T((s*(ha.x-.03),ha.y,ha.z))@R(90,'Y'))],**{'lowerarm_'+kk:1.})
        # shoulder: half a cracked bell
        prof=[(.0,.17),(.02,.165),(.05,.145),(.11,.128),(.16,.105),(.19,.06),(.2,.004)]
        drape(P,[loft('paul',[(z,r,r,0,0) for z,r in prof],bronze,count=26,thick=.009,place=T((s*(sh.x+.035),sh.y,sh.z-.02))@R(s*32,'Y')@S((1.05,1.12,1.,1)))],**{'clavicle_'+kk:.4,'upperarm_'+kk:.6})
        drape(P,[loft('lip',[(-.012,.176,.176,0,0),(.004,.182,.182,0,0),(.02,.172,.172,0,0)],bronze,count=26,thick=.008,place=T((s*(sh.x+.035),sh.y,sh.z-.02))@R(s*32,'Y')@S((1.05,1.12,1.,1)))],**{'clavicle_'+kk:.4,'upperarm_'+kk:.6})
    # the bell he wears instead of a face
    z0=nk.z-.045;cy=hd.y-.01;prof=[(.0,.205),(.018,.21),(.035,.197),(.075,.172),(.15,.150),(.24,.138),(.305,.126),(.345,.098),(.365,.055),(.372,.004)]
    drape(P,[loft('bell',[(z0+z,r,r*1.04,0,cy) for z,r in prof],bronze,count=44,thick=.010)]+[loft('r%d'%i,[(z0+z-.008,r+.004,(r+.004)*1.04,0,cy),(z0+z,r+.010,(r+.010)*1.04,0,cy),(z0+z+.008,r+.004,(r+.004)*1.04,0,cy)],bronze,count=44,thick=0) for i,(z,r) in enumerate(((.085,.169),(.10,.164),(.262,.136),(.02,.21)))],Head=1.)
    drape(P,[tube([(.05*math.cos(a),cy,z0+.375+.055*math.sin(a)) for a in[i/14*math.pi for i in range(15)]],.014,bronze,8),tube([(0,cy+.05*math.cos(a),z0+.375+.055*math.sin(a)) for a in[i/14*math.pi for i in range(15)]],.012,bronze,8)],Head=1.)
    bf=lambda x,z:V((x,cy-1.04*math.sqrt(max(0,(lambda q:q*q)(next(r0+(r1-r0)*(z-a)/(b-a) for (a,r0),(b,r1) in zip(prof,prof[1:]) if a<=z<=b))-x*x))-.012,z0+z))
    for s in(1,-1):drape(G,[tube([bf(s*(.03+.05*t),.195+.012*t) for t in[i/5 for i in range(6)]],[.002,.008,.010,.010,.007,.001],gl,6)],Head=1.)
    cr=[(.0,.175),(.012,.15),(-.008,.125),(.01,.098),(-.012,.07),(.004,.036)];drape(G,[tube([bf(x+.095*0,z) for x,z in cr],[.001,.004,.005,.005,.006,.007],gl,5),tube([bf(x,z) for x,z in((.01,.098),(.04,.088),(.052,.066))],[.004,.003,.001],gl,5)],Head=1.)
    # maul with a bell for a head
    w=[tube([(0,0,-.55+.1*i) for i in range(16)],[.019+.002*(i%2) for i in range(16)],wood,8)]
    Y=T((0,0,.93))@R(90,'X');q=[(-.24,.15),(-.225,.155),(-.20,.142),(-.14,.118),(-.02,.098),(.08,.092),(.12,.075),(.135,.05)]
    w.append(loft('b',[(z,r,r,0,0) for z,r in q],bronze,count=26,thick=.012,place=Y));w.append(loft('in',[(-.225,.13,.13,0,0),(-.10,.10,.10,0,0),(-.09,.001,.001,0,0)],void,count=20,thick=0,place=Y))
    w.append(loft('peen',[(.10,.055,.055,0,0),(.16,.06,.06,0,0),(.26,.075,.075,0,0),(.275,.06,.06,0,0),(.278,.001,.001,0,0)],iron,count=8,thick=0,place=Y))
    for z in(.70,1.04):w.append(loft('k',[(z-.03,.028,.028,0,0),(z,.036,.036,0,0),(z+.03,.028,.028,0,0)],iron,count=10,thick=0))
    wg=[loft('cl',[(-.25,.001,.001,0,0),(-.235,.03,.03,0,0),(-.20,.038,.038,0,0),(-.16,.02,.02,0,0),(-.10,.008,.008,0,0)],gl,count=10,thick=0,place=Y)];wg[0].name='WeaponGlow'
    body,g=finish(body,23000);ship(who,arm,body,g,join(w,'Weapon'),glowing=wg)
elif who=='name':
    robeM=mat('robe',(.075,.012,.022),(.2,.06,.07),.9,0,grain=140,weave=85,bump=.6,wear=.35,spots=(.03,.006,.012))
    dark=mat('dark',(.020,.016,.022),(.09,.07,.09),.92,0,grain=140,weave=80,bump=.6,wear=.35)
    gold=mat('gold',(.42,.25,.08),(.95,.72,.36),.32,1.,grain=60,wear=.8,spots=(.13,.07,.03));page=mat('page',(.42,.35,.23),(.55,.47,.33),.9,0,grain=100,bump=.4,wear=.2)
    skn=mat('skin',(.24,.20,.18),(.32,.27,.24),.6,0,grain=120,bump=.3,wear=.1);arm,body=common(dark)
    P.append(shell(body,'hands',lambda c,d:limbs(d),.003,0,leather))
    P.append(robe(1.05,.03,.165,.33,robeM,folds=12,depth=.026,rag=.03,arc=(.32,math.tau-.32),seed=2,n=76));P.append(robe(1.04,.05,.155,.28,dark,folds=9,depth=.02,rag=.03,seed=4))
    P.append(shell(body,'coat',lambda c,d:1.0<c.z<1.47 and not limbs(d) and abs(c.x)<.21,.02,.006,robeM,smooth=3))
    for s in(1,-1):P.append(sleeve(s,robeM,.18,.70,.078,.125,.20,rag=.02))
    P.append(cowl(1.50,1.30,.10,.265,robeM,rag=.0,folds=7,ry=.8))
    P.append(rigid(loft('stole',[(1.292,.281,.226,0,-.01),(1.305,.286,.231,0,-.01),(1.325,.28,.226,0,-.01)],gold,count=48,thick=.004),spine_03=.8,upperarm_l=.1,upperarm_r=.1))
    # tall collar behind the head
    P.append(rigid(loft('col',[(1.44,.15,.125,0,.0),(1.53,.155,.14,0,.005),(1.64,.185,.175,0,.012),(1.74,.225,.215,0,.03)],robeM,count=32,arc=(1.15,math.tau-1.15),thick=.008),spine_03=1.))
    P.append(rigid(tube([((.228-.0*abs(i))*math.sin(a),.03-.218*math.cos(a),1.742) for i,a in enumerate([1.15+(math.tau-2.3)*j/28 for j in range(29)])],.008,gold,6),spine_03=1.))
    drape(P,[liner(void),loft('cap',H((1.60,.10,.123,hy),(1.68,.102,.125,hy),(1.74,.09,.112,hy),(1.785,.06,.08,hy+.004),(1.805,.004,.006,hy+.008)),dark,count=30,thick=.005)],Head=1.)
    drape(P,[loft('mask',H((1.465,.012,.085,hy-.045),(1.49,.04,.098,hy-.04),(1.54,.064,.112,hy-.03),(1.60,.078,.118,hy-.026),(1.67,.084,.118,hy-.022),(1.725,.075,.105,hy-.018)),gold,count=26,arc=(-1.2,1.2),thick=.006)],Head=1.)
    drape(P,[loft('socket',[(-.006,.041,.030,0,0),(.004,.043,.032,0,0),(.010,.034,.023,0,0)],gold,count=18,thick=.004,bevel=0,place=T((0,hy-.143,1.645))@R(86,'X'))],Head=1.)
    drape(G,[loft('eye',[(-.004,.031,.020,0,0),(.006,.028,.018,0,0),(.012,.012,.008,0,0),(.0125,.001,.001,0,0)],gl,count=16,thick=0,place=T((0,hy-.143,1.645))@R(86,'X'))],Head=1.)
    for s in(1,-1):drape(P,[tube(curve((s*.075,hy+.0,1.735),(s*.33,hy-.02,1.80),(s*.17,hy-.05,2.09),14),[.021*(1-i/13)**.7+.001 for i in range(14)],gold,9),tube([(s*.02,hy-.148,1.575),(s*.035,hy-.140,1.54)],[.003,.001],void,5)],Head=1.)
    drape(P,[tube([(0,hy-.10,1.76),(0,hy-.09,1.86),(0,hy-.06,1.95)],[.012,.010,.001],gold,8)],Head=1.)
    # name plates on chains, ledger and keys
    for i in range(9):
        a=-1.25+2.5*i/8;x=.205*math.sin(a);y=-.18*math.cos(a);l=.12+.09*(i*7%3)
        for q in range(int(l/.022)):P.append(rigid(tube([(x+.006*math.cos(b),y-.012+.006*math.sin(b)*(q%2),1.0-.022*q+.010*math.sin(b)) for b in[k/6*math.tau for k in range(7)]],.0022,gold,4),pelvis=.7,**{'thigh_l' if x>0 else 'thigh_r':.3}))
        P.append(rigid(loft('tag',[(-.05,.020,.003,0,0),(-.045,.024,.004,0,0),(.03,.024,.004,0,0),(.045,.012,.003,0,0)],gold,count=6,thick=0,place=T((x*1.04,y*1.05-.015,.985-l))@R(-math.degrees(a)*.8,'Z')),pelvis=.7,**{'thigh_l' if x>0 else 'thigh_r':.3}))
    P.append(rigid(loft('belt',[(.99,.182,.158,0,0),(1.01,.19,.165,0,0),(1.05,.18,.156,0,0)],leather,thick=.007),pelvis=1.))
    for m,sx,sz,mt in((0,.085,.115,leather),(1,.078,.108,page)):
        bm=bmesh.new();bmesh.ops.create_cube(bm,size=1.);o=raw('book',bm,mt,False);o.data.transform(T((.235,.0,.86))@R(8,'Z')@S((.055 if m==0 else .046,sx*2 if m==0 else sx*2.05,sz*2,1)));mods(o,('BEVEL',dict(width=.005,segments=1)));P.append(rigid(o,pelvis=.7,thigh_l=.3))
    # hooked lantern pole
    w=[tube([(0,0,-.75+.1*i) for i in range(19)],[.013+.002*(i%2) for i in range(19)],wood,8),tube(curve((0,0,1.04),(0,.02,1.42),(0,-.24,1.30),12),[.016*(1-i/14) for i in range(12)],gold,8)]
    def lamp(m,k=1.):
        o=[loft('t',[(.115,.075,.075,0,0),(.13,.07,.07,0,0),(.19,.025,.025,0,0),(.21,.012,.012,0,0)],iron,count=6,thick=0),loft('d',[(-.15,.012,.012,0,0),(-.13,.03,.03,0,0),(-.115,.07,.07,0,0),(-.10,.072,.072,0,0)],iron,count=6,thick=0),tube([(.02*math.cos(a),0,.225+.02*math.sin(a)) for a in[i/10*math.tau for i in range(11)]],.005,gold,5)]
        for i in range(6):a=(i+.5)*math.tau/6;o.append(tube([(.062*math.sin(a),.062*math.cos(a),-.11),(.07*math.sin(a),.07*math.cos(a),0),(.062*math.sin(a),.062*math.cos(a),.12)],.006,gold if i%2 else iron,5))
        c=[loft('c',[(-.10,.002,.002,0,0),(-.07,.034,.034,0,0),(0,.046,.046,0,0),(.06,.026,.026,0,0),(.11,.001,.001,0,0)],gl,count=8,thick=0)]
        for q in o+c:q.data.transform(m@S((k,k,k,1)))
        return o,c
    a,c=lamp(T((0,-.24,1.06)),1.);w+=a;c[0].name='WeaponGlow';L,lc=lamp(Matrix(),2.);lc[0].name='LampGlow'
    body,g=finish(body,22000);ship(who,arm,body,g,join(w,'Weapon'),[join(L,'Lamp')],glowing=c+lc)
elif who=='dusk':
    cloth=mat('cloth',(.028,.030,.070),(.10,.12,.2),.9,0,grain=150,weave=90,bump=.6,wear=.3);gold=mat('gold',(.40,.26,.10),(.95,.75,.4),.34,1.,grain=60,wear=.8,spots=(.12,.07,.03))
    plume=mat('plume',(.030,.036,.075),(.24,.27,.38),.7,0,grain=60,bump=.4,wear=.9);pale=mat('pale',(.20,.22,.31),(.5,.54,.64),.7,0,grain=60,bump=.4,wear=.7)
    arm,body=common(cloth);side=lambda o:P.extend([o,mirror(o)])
    P.append(shell(body,'glove',lambda c,d:limbs(d),.005,0,leather))
    P.append(shell(body,'cuirass',lambda c,d:1.06<c.z<1.43 and abs(c.x)<.165 and not(d<={'upperarm_l'} or d<={'upperarm_r'}) and not(c.z>1.36 and abs(c.x)<.07),lambda p:.02+.026*max(0,1-abs(p.x)/.10)*(1 if p.y<0 else .2),.007,steel,smooth=4))
    P.append(shell(body,'plack',lambda c,d:1.04<c.z<1.22-.35*abs(c.x) and abs(c.x)<.17 and c.y<0,lambda p:.035+.02*max(0,1-abs(p.x)/.09),.006,gold,smooth=3))
    P.append(rigid(loft('belt',[(.98,.187,.16,0,0),(1.0,.195,.168,0,0),(1.04,.187,.16,0,0)],gold,thick=.006),pelvis=1.))
    P.append(robe(.99,.12,.175,.34,cloth,folds=11,depth=.034,rag=.10,arc=(.5,math.tau-.5),seed=3))
    def feather(l,w,mt,bend=.12,n=7):
        """Root at the origin, tip along -Z, face along Y."""
        bm=bmesh.new();rows=[]
        for j in range(n+1):
            t=j/n;q=w*(math.sin(math.pi*min(1,t*.93+.05))**.55)*(1-.25*t) if j<n else .001;y=bend*l*t*t
            rows.append([bm.verts.new((-q,y+.010*w/.05,-l*t+.02*w)),bm.verts.new((0,y-.008*w/.05,-l*t)),bm.verts.new((q,y+.010*w/.05,-l*t+.02*w))])
        for a,b in zip(rows,rows[1:]):
            for i in(0,1):bm.faces.new((a[i],a[i+1],b[i+1],b[i]))
        o=raw('f',bm,mt);return o
    for i in range(16): # feathered tassets
        for row in range(2):
            a=-1.9+3.8*(i+.5*row)/15.5
            if abs(a)>1.95:continue
            o=feather(.26+.05*(row==0),.034,steel if row else plume,-.10);o.data.transform(T(((.19+.012*row)*math.sin(a),-(.165+.012*row)*math.cos(a),.985+.02*row))@R(math.degrees(a),'Z')@R(-14,'X'));P.append(rigid(o,pelvis=.55,**{'thigh_l' if a>0 else 'thigh_r':.45}))
    side(shell(body,'greave',lambda c,d:d<={'calf_l'} and .13<c.z<.46,lambda p:.02+(.012 if p.y<-.01 else 0),.005,steel,smooth=3))
    side(rigid(loft('knee',[(.44,.07,.085,.108,.0),(.49,.084,.115,.108,.0),(.54,.08,.106,.108,.0),(.60,.05,.07,.108,-.02)],gold,count=16,arc=(-1.4,1.4)),calf_l=.5,thigh_l=.5))
    side(shell(body,'boot',lambda c,d:any(b in('foot_l','ball_l') for b in d) and c.x>0,.014,.004,steel,smooth=2))
    side(shell(body,'cuisse',lambda c,d:d<={'thigh_l'} and .56<c.z<.86,.018,.005,steel,smooth=3))
    AX=lambda x,y=-.012,z=1.384:T((x,y,z))@R(90,'Y')@R(90,'Z')
    side(shell(body,'vamb',lambda c,d:d<={'lowerarm_l'} and .47<c.x<.69,lambda p:.014+.012*max(0,1-abs(p.x-.49)/.12),.005,steel,smooth=2));side(shell(body,'rere',lambda c,d:d<={'upperarm_l'} and .27<c.x<.41,.017,.005,steel,smooth=2))
    side(rigid(loft('elbow',[(-.055,.055,.055,0,0),(0,.075,.075,0,0),(.05,.058,.058,0,0)],gold,count=16,place=AX(.438)),upperarm_l=.5,lowerarm_l=.5))
    for i in range(4): # wing-shaped pauldrons
        for j in range(3):
            o=feather(.21-.02*i,.05,steel if (i+j)%2 else gold,.25);o.data.transform(T((.155+.045*i,-.012+(j-1)*.06,1.475-.022*i))@R(90+(j-1)*28,'Z')@R(-58+8*i,'X'));side(rigid(o,clavicle_l=max(.1,.8-.2*i),upperarm_l=min(.9,.2+.2*i)))
    drape(P,[loft('gorget',[(1.41,.16,.135,0,-.01),(1.45,.13,.118,0,-.015),(1.50,.095,.10,0,-.025),(1.535,.092,.10,0,-.03)],gold,count=30,thick=.006)],spine_03=.8,neck_01=.2)
    # closed helm: smooth face, a burning slit, wings at the temples
    drape(P,[liner(void),loft('sk',H((1.50,.078,.105,hy-.006),(1.54,.088,.122,hy-.006),(1.60,.096,.13,hy),(1.632,.098,.131,hy)),steel,count=36,thick=.006),loft('sk2',H((1.652,.099,.132,hy),(1.70,.098,.127,hy),(1.75,.086,.112,hy),(1.79,.06,.082,hy+.004),(1.815,.03,.04,hy+.01),(1.822,.002,.003,hy+.012)),steel,count=36,thick=.006),
      loft('br',H((1.655,.102,.137,hy),(1.668,.108,.142,hy),(1.68,.103,.137,hy)),gold,count=36,thick=.005),tube([(0,hy-.137,1.50),(0,hy-.150,1.56),(0,hy-.140,1.632)],[.004,.008,.007],gold,6),loft('back',H((1.62,.099,.13,hy),(1.665,.1,.131,hy)),steel,count=26,arc=(1.05,math.tau-1.05),thick=.006)],Head=1.)
    drape(G,[tube([(.099*math.sin(a),hy-.129*math.cos(a),1.642) for a in[-1.0+2.0*i/16 for i in range(17)]],[.001]+[.0065]*15+[.001],gl,6)],Head=1.)
    for s in(1,-1):
        for i in range(5):o=feather(.20+.035*i,.026,gold if i%2 else pale,.1);o.data.transform(T((s*.098,hy+.0+.012*i,1.66+.012*i))@R(s*8,'Y')@R(180-(62-14*i),'X')@R(90,'Z'));P.append(rigid(o,Head=1.))
    # halo of thin rays
    drape(P,[tube([(.20*math.cos(a),hy+.12,1.70+.20*math.sin(a)) for a in[i/40*math.tau for i in range(41)]],.006,gold,6)],Head=1.)
    for i in range(16):a=i/16*math.tau;l=.12 if i%2 else .065;drape(G if i%2 else P,[tube([(.207*math.cos(a),hy+.12,1.70+.207*math.sin(a)),((.21+l)*math.cos(a),hy+.12,1.70+(.21+l)*math.sin(a))],[.0055,.0008],gl if i%2 else gold,5)],Head=1.)
    # wing for the +X side, hinge at the origin; mirrored in the game
    W=[];bone_=curve((0,0,0),(.42,.02,.62),(1.12,.10,.62),24);W.append(tube(bone_,[.045*(1-.75*i/23) for i in range(24)],steel,8))
    for layer,(n,l0,l1,w0,mt,dy) in enumerate(((15,1.05,1.30,.080,plume,.05),(14,.62,.80,.068,plume,.022),(13,.34,.44,.055,pale,-.004),(11,.17,.22,.042,gold,-.024))):
        for i in range(n):
            t=(i+.4)/n;p=bone_[min(23,int(t*23))];ang=8+78*t**1.25;l=l0+(l1-l0)*t;o=feather(l,w0,mt,.10);o.data.transform(T((p.x,p.y+dy+.004*(i%2),p.z))@R(-ang,'Y')@R(random.uniform(-4,4),'Z'));W.append(o)
    w=[tube([(0,0,-.85+.1*i) for i in range(20)],[.0125+.0015*(i%2) for i in range(20)],steel,8),ribbon([(0,.02,1.02,.012),(0,.055,1.12,.011),(0,.04,1.28,.009),(0,.022,1.45,.006),(0,.001,1.60,.001)],steel),loft('c',[(.98,.018,.018,0,0),(1.0,.032,.032,0,0),(1.04,.02,.02,0,0)],gold,count=10,thick=0)]
    for s in(1,-1):w.append(tube(curve((0,0,1.0),(0,s*.13,.98),(0,s*.13,1.20),9),[.014*(1-i/9)+.001 for i in range(9)],gold,7))
    wg=[tube([(0,0,1.08),(0,0,1.2),(0,0,1.46)],[.006,.013,.001],gl,6)];wg[0].name='WeaponGlow'
    body,g=finish(body,24000);ship(who,arm,body,g,join(w,'Weapon'),[slim(join(W,'Wing'),6000)],glowing=wg)
