# Finishing blows and the deaths that answer them. python combat.py  (writes combat.glb: skeleton and clips only)
from pose import *
import os,sys
D=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','characters','')
bpy.ops.wm.open_mainfile(filepath='/tmp/art/hero.blend')
arm=[o for o in bpy.data.objects if o.type=='ARMATURE'][0]
if arm.animation_data:
    arm.animation_data.action=None
    for t in list(arm.animation_data.nla_tracks):arm.animation_data.nla_tracks.remove(t)
for a in list(bpy.data.actions):bpy.data.actions.remove(a)
arm.data.pose_position='POSE';r=Rig(arm);bpy.context.scene.render.fps=30
G=dict(pel=(0,.02,-.10),prot=(4,-24,0),spine=(8,-10,0),head=(-8,30,0),R=(-.30,-.22,1.02),RE=(-.8,.5,-.5),blade=(.28,-.75,.62),L=(.24,-.34,1.18),LE=(.8,.3,-.6),lpalm=(0,-.3,-1),RF=(-.17,.24),LF=(.13,-.22),rt=-42,lt=6)
# the point goes in at frame 7, stays, and is torn out
r.clip('Thrust',[(0,G),
    (4,dict(pel=(-.02,.12,-.17),prot=(4,-50,0),spine=(4,-26,0),head=(-4,70,0),R=(-.40,.16,.98),RE=(-.7,.6,.2),blade=(.10,-.99,.08),L=(.18,-.46,1.26))),
    (7,dict(pel=(0,-.22,-.24),prot=(10,4,0),spine=(16,14,0),head=(-14,-14,0),R=(-.06,-.72,1.02),RE=(-.8,.1,-.5),blade=(.03,-1,.06),L=(.40,.02,1.16),LF=(.12,-.52))),
    (12,dict(pel=(0,-.24,-.25),spine=(18,16,0),R=(-.05,-.75,1.05),blade=(.03,-1,.10))),
    (16,dict(pel=(-.01,-.06,-.17),prot=(6,-34,0),spine=(4,-26,0),head=(-4,52,0),R=(-.46,.00,1.02),RE=(-.7,.6,.1),blade=(.02,-.98,.10),L=(.24,-.34,1.18))),
    (26,G)])
# a flat cut at the height of the neck, from right to left
r.clip('Reap',[(0,G),
    (4,dict(pel=(-.03,.07,-.09),prot=(0,-52,0),spine=(-4,-40,-4),head=(0,78,0),R=(-.58,.06,1.42),RE=(-.6,.5,-.1),blade=(-.70,.62,.25),L=(.2,-.36,1.24))),
    (7,dict(pel=(0,-.08,-.12),prot=(4,-4,0),spine=(4,4,0),head=(-2,4,0),R=(-.30,-.54,1.37),RE=(-.8,.1,-.3),blade=(-.42,-.90,.03),L=(.38,-.10,1.12),LF=(.13,-.36))),
    (9,dict(pel=(.03,-.12,-.15),prot=(6,26,0),spine=(6,30,3),head=(-2,-36,0),R=(.12,-.56,1.35),blade=(.75,-.66,.0),L=(.46,.08,1.06))),
    (13,dict(pel=(.04,-.12,-.16),prot=(6,46,0),spine=(6,50,5),head=(-2,-74,0),R=(.46,-.20,1.28),RE=(-.4,-.2,-.8),blade=(.70,.70,.05),L=(.40,.16,1.02))),
    (24,G)])
S=dict(G,prot=(0,0,0),spine=(0,0,0),head=(0,0,0),RF=(-.14,.05),LF=(.14,-.02),rt=-16,lt=14)
FL=dict(open_l=.7)
# headless: the arms fall, the knees give way, the trunk tips over
r.clip('Topple',[(0,S),(5,dict(pel=(0,.05,-.10),spine=(-10,6,4),R=(-.40,-.08,.92),blade=(-.1,-.5,-.8),L=(.40,-.06,.92),LE=(.8,.3,-.4))),
    (13,dict(pel=(.02,-.02,-.30),prot=(8,4,0),spine=(6,-4,-4),R=(-.36,-.12,.74),L=(.36,-.12,.74),RF=(-.15,.16),LF=(.15,.08))),
    (20,dict(pel=(.02,-.04,-.52),prot=(4,6,0),spine=(14,4,3),R=(-.34,-.18,.50),L=(.36,-.14,.50),RF=(-.15,.40),LF=(.15,.36),rp=60,lp=60)),
    (28,dict(pel=(.02,-.10,-.56),prot=(26,8,0),spine=(24,6,4),R=(-.36,-.40,.34),L=(.38,-.36,.34),RF=(-.15,.46),LF=(.15,.42),rp=80,lp=80)),
    (36,dict(pel=(.03,-.30,-.78),prot=(74,10,4),spine=(12,6,2),head=(-10,30,0),R=(-.52,-.82,.10),RE=(-.8,.2,.4),blade=(-.7,-.7,.02),L=(.44,-1.00,.10),LE=(.8,.2,.4),RF=(-.16,.52),LF=(.18,.50),rp=88,lp=88)),
    (40,dict(pel=(.03,-.32,-.83),prot=(84,10,4),spine=(6,4,2),R=(-.54,-.84,.07),L=(.45,-1.02,.07))),
    (44,dict(pel=(.03,-.32,-.82),prot=(82,10,4)))])
# opened belly: folds over the wound, kneels, goes down on the side
r.clip('Clutch',[(0,S),(4,dict(pel=(0,.12,-.12),prot=(6,0,0),spine=(36,0,0),head=(20,0,0),R=(-.24,-.34,1.02),RE=(-.9,.2,-.2),blade=(-.3,-.5,-.8),L=(.10,-.26,1.02),LE=(.9,.2,-.3),lpalm=(0,1,0))),
    (14,dict(pel=(.02,.10,-.20),spine=(42,6,4),head=(26,6,0),R=(-.30,-.30,.86),L=(.06,-.27,.98))),
    (24,dict(pel=(.02,.06,-.52),prot=(6,4,0),spine=(38,4,6),head=(10,-8,0),R=(-.36,-.26,.44),blade=(-.6,-.7,-.3),L=(.05,-.24,.70),RF=(-.15,.44),LF=(.15,.40),rp=70,lp=70)),
    (36,dict(pel=(.03,.04,-.55),spine=(48,8,8),head=(24,4,0),L=(.05,-.28,.62))),
    (46,dict(pel=(.14,-.04,-.72),prot=(30,24,38),spine=(36,8,16),head=(20,8,10),R=(-.18,-.66,.14),RE=(-.5,.2,.8),blade=(-.4,-.9,0),L=(.26,-.44,.22),RF=(-.02,.42),LF=(.24,.36))),
    (52,dict(pel=(.20,-.10,-.83),prot=(34,30,72),spine=(30,6,10),head=(16,8,6),R=(.02,-.72,.09),L=(.30,-.48,.12),RF=(.10,.40),LF=(.30,.34))),
    (58,dict(pel=(.20,-.10,-.82)))])
# thrown on the back
r.clip('Backfall',[(0,S),(3,dict(pel=(0,.16,-.10),prot=(-10,0,0),spine=(-20,8,0),head=(-24,0,0),R=(-.56,-.10,1.30),blade=(-.6,-.2,.7),L=(.56,-.12,1.34),LF=(.14,-.18))),
    (9,dict(pel=(0,.42,-.34),prot=(-40,4,0),spine=(-6,6,0),head=(20,0,0),R=(-.62,.10,1.10),L=(.60,.06,1.16),RF=(-.16,.10),LF=(.16,-.12),rp=-20,lp=-30)),
    (15,dict(pel=(0,.62,-.74),prot=(-74,4,0),spine=(4,4,0),head=(24,0,0),R=(-.66,.70,.30),RE=(-.6,-.2,.7),blade=(-.9,.3,.1),L=(.62,.72,.34),LE=(.6,-.2,.7),RF=(-.18,.02),LF=(.20,-.22),rz=.06,lz=.16,rp=-40,lp=-50)),
    (19,dict(pel=(0,.66,-.84),prot=(-88,4,0),spine=(-4,4,0),head=(-6,14,0),R=(-.70,.92,.08),L=(.66,1.02,.08),rz=.0,lz=.04)),
    (23,dict(pel=(0,.66,-.81),prot=(-84,4,0),head=(4,22,0))),(30,dict(pel=(0,.66,-.84),prot=(-88,4,0),head=(-4,30,0)))])
# a leg is gone: down on that side, propped on one arm, then still
r.clip('Collapse',[(0,S),(5,dict(pel=(-.12,.02,-.34),prot=(6,-8,-20),spine=(14,-4,-14),head=(-10,0,10),R=(-.52,-.20,.50),blade=(-.7,-.6,-.2),L=(.46,-.28,1.10),RF=(-.20,.24))),
    (12,dict(pel=(-.26,.0,-.76),prot=(14,-16,-58),spine=(10,-4,6),R=(-.86,-.24,.08),RE=(.2,.4,.9),blade=(-.9,-.4,.0),L=(.10,-.42,.60),RF=(-.10,.40),LF=(.26,.20),lp=30,rp=40)),
    (30,dict(pel=(-.26,-.02,-.78),spine=(4,-6,14),head=(-18,6,14),L=(-.06,-.40,.34))),
    (44,dict(pel=(-.30,-.02,-.84),prot=(30,-20,-80),spine=(8,-4,0),head=(6,4,-6),R=(-.90,-.34,.07),L=(-.12,-.52,.09))),(50,dict(pel=(-.30,-.02,-.83)))])
if '--look' in sys.argv:
    from forge import shot
ad=arm.animation_data;ad.action=None
for a in list(bpy.data.actions):
    t=ad.nla_tracks.new();t.name=a.name;t.strips.new(a.name,0,a)
bpy.ops.object.select_all(action='DESELECT');arm.name='Rig';arm.select_set(True)
bpy.ops.export_scene.gltf(filepath=D+'combat.glb',use_selection=True,export_animation_mode='NLA_TRACKS',export_yup=True,export_force_sampling=True,export_optimize_animation_size=True,export_def_bones=False)
