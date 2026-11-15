import sys,zlib,re,lzma
d=open(sys.argv[1],'rb').read()
if d[:3]==b'CWS': d=d[:8]+zlib.decompress(d[8:])
elif d[:3]==b'ZWS': d=d[:8]+lzma.LZMADecompressor(lzma.FORMAT_RAW,filters=[lzma._decode_filter_properties(lzma.FILTER_LZMA1,d[12:17])]).decompress(d[17:])
open(sys.argv[1]+'.raw','wb').write(d)
s=set(m.decode() for m in re.findall(rb'[A-Za-z_][A-Za-z0-9_]{3,40}',d))
pat=re.compile(sys.argv[2],re.I)
print(' '.join(sorted(x for x in s if pat.search(x))))
