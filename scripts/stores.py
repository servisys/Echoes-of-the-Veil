"""Takes out of a pack of the page the files of stores.json, one small pack for
each store: the game asks for it when it needs it, see stores.gd.
usage, for the checks: stores.py PACK OUT-FOLDER"""
import hashlib, json, re, struct, sys
from pathlib import Path

LISTS = Path(__file__).resolve().parents[1]/'stores.json'

def read(data):
    """The head of a pack and its files: name, sum, flags, content."""
    assert data[:4]==b'GDPC' and struct.unpack('<I',data[4:8])[0] in (3,4), 'Unknown kind of pack'
    # 2: places are counted from the first file. No other mark is expected.
    assert struct.unpack('<I',data[20:24])[0]==2, 'Unknown marks of the pack'
    base,at = struct.unpack('<QQ',data[24:40])
    count, = struct.unpack('<I',data[at:at+4]); at += 4
    rows = []
    for _ in range(count):
        long, = struct.unpack('<I',data[at:at+4]); at += 4
        name = data[at:at+long].rstrip(b'\0').decode(); at += long
        start,size = struct.unpack('<QQ',data[at:at+16])
        rows.append((name,data[at+16:at+32],struct.unpack('<I',data[at+32:at+36])[0],data[base+start:base+start+size])); at += 36
    return data[:20],rows

def write(head,rows):
    body,table = bytearray(),bytearray(struct.pack('<I',len(rows)))
    for name,total,marks,content in rows:
        assert hashlib.md5(content).digest()==total, name
        body += bytes(-len(body)%32)
        label = name.encode(); label += bytes(-len(label)%4)
        table += struct.pack('<I',len(label))+label+struct.pack('<QQ',len(body),len(content))+total+struct.pack('<I',marks)
        body += content
    base = 128
    body += bytes(-len(body)%32)
    first = head+struct.pack('<IQQ',2,base,base+len(body))
    return first+bytes(base-len(first))+bytes(body)+bytes(table)

def divide(data,lists=None):
    """The pack without the stores, and the pack of each store."""
    lists = lists or json.loads(LISTS.read_text())
    head,rows = read(data)
    files = {name.removeprefix('res://'):content for name,_,_,content in rows}
    owner = {}
    for store,names in lists.items():
        for name in names:
            # The file itself stays at home: the pack has where its converted
            # form is, and that form.
            note = files[name+'.import']
            forms = re.findall(rb'^path(?:\.\w+)?="res://([^"]+)"',note,re.M)
            assert forms, name
            for one in [name+'.import']+[f.decode() for f in forms]:
                assert one in files and one not in owner, one
                owner[one] = store
    apart = {store:[] for store in lists}
    main = []
    for row in rows:
        store = owner.get(row[0].removeprefix('res://'))
        (apart[store] if store else main).append(row)
    return write(head,main),{store:write(head,part) for store,part in apart.items()}

if __name__=='__main__':
    out = Path(sys.argv[2])
    main,parts = divide(Path(sys.argv[1]).read_bytes())
    (out/'main.pck').write_bytes(main)
    for store,data in parts.items():
        (out/f'{store}.pck').write_bytes(data)
    print(f'PASS {len(parts)} stores, {sum(map(len,parts.values()))/1e6:.1f} MB apart, {len(main)/1e6:.1f} MB stay')
