cd /tmp/art; D=/home/claude/Echoes-of-the-Veil/assets/characters
/tmp/bl/bin/python - "$@" <<'P'
import sys
from PIL import Image
D='/home/claude/Echoes-of-the-Veil/assets/characters/'
for n in sys.argv[1:]:
    for k in('color','normal','orm'):
        im=Image.open(f'/tmp/art/out/{n}_{k}.png').convert('RGB');s=im.width
        if s>=2048 and k!='color':im=im.resize((1024,1024),Image.LANCZOS)
        im.save(D+f'{n}_{k}.webp',quality=90 if k=='color' else 92,method=6)
P
for g in glb/*.glb;do cp $g $D/;done;ls -la $D
