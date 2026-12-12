import base64, re, struct

P = "main.tscn"
data_old = open(P, encoding="utf-8").read()
L = data_old.split("\n")

def block(pred):
    for i, l in enumerate(L):
        if pred(l):
            j = i + 1
            while j < len(L) and not L[j].startswith("["):
                j += 1
            return i, j
    return -1, -1

def prop(a, b, pat):
    for l in L[a:b]:
        m = re.search(pat, l)
        if m:
            return m
    return None

def layer_tiles(name):
    a, b = block(lambda l: l.startswith('[node name="%s"' % name))
    if a < 0:
        return set()
    m = prop(a, b, r'tile_map_data = PackedByteArray\("([^"]+)"\)')
    if not m:
        return set()
    d = base64.b64decode(m.group(1))
    out = set()
    for off in range(2, len(d) - 11, 12):
        _, _, src, ax, ay, _ = struct.unpack_from("<hhHHHH", d, off)
        out.add((src, ax, ay))
    return out

# --- узел island ---
ia, ib = block(lambda l: l.startswith('[node name="island"'))
assert ia >= 0, "узел island не найден"
m = prop(ia, ib, r'tile_map_data = PackedByteArray\("([^"]+)"\)')
s = prop(ia, ib, r'tile_set = SubResource\("([^"]+)"\)')
assert m and s, "у island нет tile_map_data / tile_set"
iset = s.group(1)

island = set()
d = base64.b64decode(m.group(1))
n = (len(d) - 2) // 12
for off in range(2, len(d) - 11, 12):
    _, _, src, ax, ay, _ = struct.unpack_from("<hhHHHH", d, off)
    island.add((src, ax, ay))
print("island: клеток %d, типов тайлов %d, TileSet=%s" % (n, len(island), iset))

# --- TileSet острова и его атласы ---
ta, tb = block(lambda l: l.startswith("[sub_resource") and iset in l)
assert ta >= 0, "TileSet %s не найден" % iset
sources = {}
for l in L[ta:tb]:
    mm = re.search(r'sources/(\d+) = SubResource\("([^"]+)"\)', l)
    if mm:
        sources[int(mm.group(1))] = mm.group(2)
print("источники TileSet:", sources)

solid = {(src, ax, ay) for (src, ax, ay) in island if src in sources}
wet = layer_tiles("water") | layer_tiles("seadecor") | layer_tiles("Pier")
overlap = solid & wet
if overlap:
    print("пропускаю тайлы, которые встречаются в воде/декоре:", sorted(overlap))
    solid -= overlap
print("твёрдых типов тайлов:", len(solid))

by_src = {}
for key in solid:
    by_src.setdefault(key[0], set()).add((key[1], key[2]))

edits = []
total = 0
if not any("physics_layer_0/collision_layer" in l for l in L[ta:tb]):
    edits.append((ta + 1, ["physics_layer_0/collision_layer = 1"]))

for src, coords in by_src.items():
    aid = sources[src]
    aa, ab = block(lambda l: l.startswith("[sub_resource") and aid in l)
    assert aa >= 0, "атлас %s не найден" % aid
    mm = prop(aa, ab, r"texture_region_size = Vector2i\((-?\d+), (-?\d+)\)")
    w, h = (int(mm.group(1)), int(mm.group(2))) if mm else (16, 16)
    print("атлас %s: размер клетки %dx%d px" % (aid, w, h))
    rx, ry = w // 2, h // 2
    poly = "PackedVector2Array(%d, %d, %d, %d, %d, %d, %d, %d)" % (-rx, -ry, rx, -ry, rx, ry, -rx, ry)
    i = aa + 1
    while i < ab:
        mm2 = re.match(r"^(\d+):(\d+)/0 = 0$", L[i])
        if mm2 and (int(mm2.group(1)), int(mm2.group(2))) in coords:
            total += 1
            key = "%s:%s/0/physics_layer_0/polygon_0/points" % mm2.groups()
            edits.append((i + 1, ["%s = %s" % (key, poly)]))
            coords.discard((int(mm2.group(1)), int(mm2.group(2))))
        i += 1

edits.sort(key=lambda e: -e[0])
for idx, ins in edits:
    L[idx:idx] = ins

open(P + ".bak2", "w", encoding="utf-8").write(data_old)
open(P, "w", encoding="utf-8").write("\n".join(L))
print("ЗАПИСАНО: полигоны на %d тайлах" % total)
print("проверка: grep -c physics_layer_0/polygon main.tscn")
