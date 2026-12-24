D=/home/claude/Echoes-of-the-Veil/assets/characters
/tmp/bl/bin/python - "$@" <<'P'
import sys
from PIL import Image
D='/home/claude/Echoes-of-the-Veil/assets/characters/'
for n in sys.argv[1:]:
    for k in('color','normal','orm'):
        im=Image.open(f'/tmp/art/out/{n}_{k}.png').convert('RGB')
        if k!='color':im=im.resize((1024,1024),Image.LANCZOS)
        im.save(D+f'{n}_{k}.webp',quality=82 if k=='color' else 86,method=6)
P
cd $D
for n in "$@"; do cp /tmp/art/glb/$n.glb /tmp/art/glb/${n}_props.glb . 2>/dev/null
for k in color normal orm; do sed -e '/^uid=/d' -e '/^path=/d' -e '/^dest_files=/d' -e "s/staff_$k/${n}_$k/" staff_$k.webp.import > ${n}_$k.webp.import; done; done
du -ch $(for n in "$@"; do ls ${n}[_.]*webp $n*.glb; done) | tail -1
