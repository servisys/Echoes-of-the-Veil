#!/usr/bin/env python3
"""The files of an installed game one after the other, so that an older one can
take only those that changed, and the signed words that say so. See
docs/ARCHITECTURE.md, "Updates in pieces".

usage: pieces.py KIND VERSION FULL-VERSION SHELL KEY INSTALLER CONTENT OUTPUT
  CONTENT is the .pck of Windows or the .apk of Android, KEY a private RSA key.

OUTPUT: the files, their list (gzip), the signed words, the length of these.
"""
import base64, gzip, hashlib, json, re, struct, subprocess, sys, tempfile
from pathlib import Path
from zipfile import ZipFile

def words(file):
    """The signed words at the end of an OUTPUT, for the page."""
    with open(file,'rb') as f:
        f.seek(-8,2)
        length,mark = struct.unpack('<I4s',f.read(8))
        assert mark==b'VEIL', f'{file} is not a file of pieces'
        f.seek(-8-length,2)
        return json.loads(f.read(length))

def pck(data):
    assert data[:4]==b'GDPC' and struct.unpack('<I',data[4:8])[0] in (3,4), 'Unknown kind of pack'
    base,at = struct.unpack('<QQ',data[24:40])
    count, = struct.unpack('<I',data[at:at+4]); at += 4
    for _ in range(count):
        long, = struct.unpack('<I',data[at:at+4]); at += 4
        name = data[at:at+long].rstrip(b'\0').decode(); at += long
        start,size = struct.unpack('<QQ',data[at:at+16]); at += 36
        yield name.removeprefix('res://'),data[base+start:base+start+size]

def apk(file):
    with ZipFile(file) as z:
        for name in z.namelist():
            if name.startswith('assets/') and not name.endswith('/'):
                yield name[7:],z.read(name)

def main(kind,version,full,shell,key,installer,content,output):
    # Read before any pack is laid over, or not part of the game.
    skip = re.compile(r'project\.binary|assets\.sparsepck|_cl_|dexopt/.*')
    files = {n:d for n,d in (pck(Path(content).read_bytes()) if content.endswith('.pck') else apk(content)) if not skip.fullmatch(n)}
    assert 'world.tscn.remap' in files and 'boot.gdc' in files and len(files)>500, 'This is not the game'
    rows,at = [],0
    with open(output,'wb') as out:
        for name in sorted(files):
            data = files[name]
            rows.append([name,at,len(data),hashlib.sha256(data).hexdigest()])
            at += out.write(data)
        table = gzip.compress(json.dumps(rows,separators=(',',':')).encode(),9,mtime=0)
        out.write(table)
        whole = Path(installer)
        text = json.dumps({'tipo':kind,'versione':version,'intera':full,'guscio':shell,
            'installatore':{'nome':whole.name,'peso':whole.stat().st_size,'sha256':hashlib.sha256(whole.read_bytes()).hexdigest()},
            'pezzi':{'nome':Path(output).name,'indice':at,'lungo':len(table),'sha256':hashlib.sha256(table).hexdigest()}})
        with tempfile.TemporaryDirectory() as folder:
            words_ = Path(folder)/'words'
            words_.write_bytes(text.encode())
            signed = subprocess.run(['openssl','dgst','-sha256','-sign',key,str(words_)],check=True,capture_output=True).stdout
        end = json.dumps({'testo':text,'firma':base64.b64encode(signed).decode()}).encode()
        out.write(end+struct.pack('<I4s',len(end),b'VEIL'))
    print(f'PASS {len(files)} pieces, {at/1e6:.0f} MB')

if __name__=='__main__':
    main(*sys.argv[1:])
