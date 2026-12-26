# Turns the baked pictures of garb.py into the webp files of the game.
import os
from PIL import Image
D=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','characters','')
for g in('garb','gear'):
    for k in('color','normal','orm'):
        im=Image.open('/tmp/garb/%s_%s.png'%(g,k)).convert('RGB')
        if k!='color' and im.size[0]>1024:im=im.resize((1024,1024),Image.LANCZOS)
        im.save(D+'%s_%s.webp'%(g,k),quality=86,method=6)
