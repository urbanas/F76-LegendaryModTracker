import struct,zlib,sys,os
T=[]
for i in range(256):
    c=i
    for _ in range(8): c=(c>>1)^0xEDB88320 if c&1 else c>>1
    T.append(c)
def h(s):
    c=0
    for b in s.encode('latin1'): c=(c>>8)^T[(c^b)&0xff]
    return c
def hashes(path):
    B=chr(92); path=path.lower().replace('/',B); d,f=path.rsplit(B,1); stem,ext=f.rsplit('.',1)
    return h(stem), ext.encode()[:4].ljust(4,b'\0'), h(d)
if sys.argv[1]=='check':
    f=open(sys.argv[2],'rb'); magic,ver,typ,n,no=struct.unpack('<4sI4sIQ',f.read(24))
    recs=[struct.unpack('<I4sIIQIII',f.read(36)) for _ in range(n)]
    f.seek(no); names=[f.read(struct.unpack('<H',f.read(2))[0]).decode() for _ in range(n)]
    print('ver',ver,typ)
    for r,nm in zip(recs,names): print(nm, hashes(nm)==(r[0],r[1],r[2]))
else:
    out=sys.argv[2]; files=sys.argv[3:]  # pairs archivepath=localfile
    items=[a.split('=',1) for a in files]
    hdr=24+36*len(items); off=hdr; recs=b''; blobs=b''
    for ap,lp in items:
        data=open(lp,"rb").read(); comp=data
        a,e,d=hashes(ap)
        recs+=struct.pack("<I4sIIQIII",a,e,d,0x100100,off,0,len(data),0xBAADF00D)
        blobs+=comp; off+=len(comp)
    names=b''.join(struct.pack('<H',len(ap))+ap.replace('/',chr(92)).encode() for ap,_ in items)
    open(out,'wb').write(struct.pack('<4sI4sIQ',b'BTDX',1,b'GNRL',len(items),off)+recs+blobs+names)
    print('wrote',out,off)
