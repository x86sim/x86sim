#!/usr/bin/env python3
"""Writes tools/launcher/core/src/dev/ib/gen/keyorder.txt: each class's key order in Apple's ibtool archives.

Usage: keyorder.py DIR... > keyorder.txt
Every *.nib under the DIRs (Apple's ibtool compiles: this directory's golden/, the golden corpus, an app corpus
compiled on a Mac) contributes its objects' key sequences; a class swapper counts as the class it stands in for. The
order per class is a topological sort of the pairs seen (ties by mean position); "*" merges every class, for keys a
class was never seen with.
"""
import collections
import pathlib
import struct
import sys


def vint(b, i):
    r = s = 0
    while True:
        c = b[i]
        i += 1
        r |= (c & 0x7F) << s
        s += 7
        if c & 0x80:
            return r, i


def parse(b):
    """(objects [(class, first value, count)], values [(key, type, value)], classes)"""
    _, _, no, oo, nk, ko, nv, vo, nc, co = struct.unpack('<10I', b[10:50])
    objs, i = [], oo
    for _ in range(no):
        c, i = vint(b, i)
        v0, i = vint(b, i)
        vn, i = vint(b, i)
        objs.append((c, v0, vn))
    keys, i = [], ko
    for _ in range(nk):
        n, i = vint(b, i)
        keys.append(b[i:i + n].decode())
        i += n
    sizes = {0: 1, 1: 2, 2: 4, 3: 8, 4: 0, 5: 0, 6: 4, 7: 8, 9: 0, 10: 4}
    vals, i = [], vo
    for _ in range(nv):
        k, i = vint(b, i)
        t = b[i]
        i += 1
        if t == 8:
            n, i = vint(b, i)
            v = b[i:i + n]
            i += n
        else:
            v = b[i:i + sizes[t]]
            i += sizes[t]
        vals.append((keys[k], t, v))
    classes, i = [], co
    for _ in range(nc):
        n, i = vint(b, i)
        ne, i = vint(b, i)
        i += 4 * ne
        classes.append(b[i:i + n].rstrip(b'\0').decode())
        i += n
    return objs, vals, classes


def sequences(paths):
    seqs = collections.defaultdict(list)
    for p in paths:
        b = p.read_bytes()
        if not b.startswith(b'NIBArchive'):
            continue
        objs, vals, classes = parse(b)
        for c, v0, vn in objs:
            cn = classes[c]
            mine = vals[v0:v0 + vn]
            ks = [k for k, _, _ in mine if k != 'UINibEncoderEmptyKey' and not k.startswith('NS.object.')]
            if cn == 'UIClassSwapper':
                orig = [v for k, t, v in mine if k == 'UIOriginalClassName' and t == 10]
                if orig:
                    o = struct.unpack('<I', orig[0])[0]
                    oc, ov0, ovn = objs[o]
                    cn = vals[ov0][2].decode()
                ks = [k for k in ks if k not in ('UIClassName', 'UIOriginalClassName')]
            seqs[cn].append(ks)
            # embedded nibs (prototype cells)
            for k, t, v in mine:
                if t == 8 and v.startswith(b'NIBArchive'):
                    for kk, s in sequences_bytes(v).items():
                        seqs[kk].extend(s)
    return seqs


def sequences_bytes(b):
    seqs = collections.defaultdict(list)
    objs, vals, classes = parse(b)
    for c, v0, vn in objs:
        seqs[classes[c]].append([k for k, _, _ in vals[v0:v0 + vn] if k != 'UINibEncoderEmptyKey' and not k.startswith('NS.object.')])
    return seqs


def order(seqlist):
    after = collections.defaultdict(set)
    keys, pos = [], collections.defaultdict(list)
    for s in seqlist:
        for i, k in enumerate(s):
            if k not in keys:
                keys.append(k)
            pos[k].append(i / max(len(s), 1))
            for k2 in s[i + 1:]:
                after[k].add(k2)
    indeg = {k: 0 for k in keys}
    for a in keys:
        for b in after[a]:
            if a not in after[b]:
                indeg[b] += 1
    out, ready = [], [k for k in keys if indeg[k] == 0]
    mean = lambda k: sum(pos[k]) / len(pos[k])
    while ready:
        ready.sort(key=mean)
        k = ready.pop(0)
        out.append(k)
        for b in after[k]:
            if k in after[b]:
                continue
            indeg[b] -= 1
            if indeg[b] == 0:
                ready.append(b)
    return out + sorted((k for k in keys if k not in out), key=mean)


def main():
    paths = [p for d in sys.argv[1:] for p in sorted(pathlib.Path(d).rglob('*.nib')) if p.is_file()]
    seqs = sequences(paths)
    print('# Apple ibtool 27 key order per class (a class swapper: the class it stands in for), learned from its archives;')
    print('# "*" is every class merged, for keys a class was not seen with. Made by tests/dev/fixtures/ibtool/gen/keyorder.py.')
    print('* ' + ','.join(order([s for c in seqs for s in seqs[c]])))
    for cn in sorted(seqs):
        o = order(seqs[cn])
        if len(o) > 1:
            print(f'{cn} {",".join(o)}')


if __name__ == '__main__':
    main()
