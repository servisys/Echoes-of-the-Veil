from kit import *
bpy.ops.wm.open_mainfile(filepath='/tmp/art/mira.blend')
from PIL import Image
D='/home/claude/Echoes-of-the-Veil/assets/characters/'
for o in list(bpy.data.objects):
    k={'hair':'Hair','brows':'Brows','eyes':'Eyes'}.get(o.name.split('.')[0])
    if k and o.type=='MESH':
        m=o.data.materials[0];im=[n.image for n in m.node_tree.nodes if n.type=='TEX_IMAGE'][0]
        im.filepath_raw='/tmp/art/x.png';im.file_format='PNG';im.save()
        p=Image.open('/tmp/art/x.png').convert('RGBA');print('INFO:x',k,p.size,m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value[:]);p.thumbnail((1024,1024));p.save(D+'mira_%s.webp'%k.lower(),quality=88);o.name=k
bpy.ops.wm.save_as_mainfile(filepath='/tmp/art/mira.blend')
