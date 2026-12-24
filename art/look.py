import bpy,sys,math
from mathutils import Vector
def reset(): bpy.ops.wm.read_factory_settings(use_empty=True)
def shot(path,cam=(0,-4.2,1.2),at=(0,0,.95),res=(500,700),samples=12,lens=55):
    s=bpy.context.scene
    if not s.camera:
        c=bpy.data.cameras.new('c');o=bpy.data.objects.new('c',c);s.collection.objects.link(o);s.camera=o
        for p,e,r in [((3,-3,4),260,2),((-3,-1,2.5),120,2),((1,3,3),220,1.5)]:
            l=bpy.data.lights.new('l','AREA');l.energy=e;l.size=r;lo=bpy.data.objects.new('l',l);lo.location=p;lo.rotation_euler=(Vector((0,0,1))-Vector(p)).to_track_quat('-Z','Y').to_euler();s.collection.objects.link(lo)
        w=bpy.data.worlds.new('w');s.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.05,.055,.07,1)
    s.camera.data.lens=lens;s.camera.location=cam;s.camera.rotation_euler=(Vector(at)-Vector(cam)).to_track_quat('-Z','Y').to_euler()
    s.render.engine='CYCLES';s.cycles.samples=samples;s.cycles.use_denoising=True;s.render.resolution_x,s.render.resolution_y=res;s.render.filepath=path;s.view_settings.view_transform='AgX'
    bpy.ops.render.render(write_still=True)
