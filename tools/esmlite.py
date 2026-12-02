"""Minimal FO76 ESM + .strings reader (enough for OMOD/MISC names)."""
import struct, zlib, sys, os
sys.path.insert(0, os.path.dirname(__file__))


def records(path, want):
    """Yield (type, formid, {subtype: [bytes,...]}) for record types in `want`."""
    data = open(path, 'rb').read()
    want = {w.encode() for w in want}

    def walk(off, end):
        while off < end:
            typ = data[off:off + 4]
            size, = struct.unpack_from('<I', data, off + 4)
            if typ == b'GRUP':
                yield from walk(off + 24, off + size)
                off += size
                continue
            flags, fid = struct.unpack_from('<II', data, off + 8)
            body = data[off + 24:off + 24 + size]
            off += 24 + size
            if typ not in want:
                continue
            if flags & 0x40000:
                body = zlib.decompress(body[4:])
            subs = {}
            p = 0
            big = None
            while p < len(body):
                st = body[p:p + 4].decode('latin1')
                sz, = struct.unpack_from('<H', body, p + 4)
                p += 6
                if st == 'XXXX':
                    big, = struct.unpack_from('<I', body, p)
                    p += sz
                    continue
                if big is not None:
                    sz, big = big, None
                subs.setdefault(st, []).append(body[p:p + sz])
                p += sz
            yield typ.decode(), fid, subs

    # skip TES4 header
    hsize, = struct.unpack_from('<I', data, 4)
    yield from walk(24 + hsize, len(data))


def strings(blob, enc='utf-8'):
    n, _ = struct.unpack_from('<II', blob, 0)
    base = 8 + 8 * n
    out = {}
    for i in range(n):
        sid, off = struct.unpack_from('<II', blob, 8 + 8 * i)
        s = base + off
        e = blob.index(b'\0', s)
        out[sid] = blob[s:e].decode(enc, 'replace')
    return out
