import sys,struct,zlib,os
def read(path):
    f=open(path,'rb');h=f.read(24)
    magic,ver,typ,n,nameoff=struct.unpack('<4sI4sIQ',h)
    recs=[]
    for i in range(n):
        d=struct.unpack('<IIIIQIII',f.read(36)); recs.append(d)
    f.seek(nameoff); names=[]
    for i in range(n):
        l=struct.unpack('<H',f.read(2))[0]; names.append(f.read(l).decode('latin1'))
    return f,recs,names
path=sys.argv[1]; pat=sys.argv[2].lower() if len(sys.argv)>2 else None; out=sys.argv[3] if len(sys.argv)>3 else None
f,recs,names=read(path)
for r,nm in zip(recs,names):
    if pat and pat not in nm.lower(): continue
    print(nm, r[6] or r[5])
    if out:
        f.seek(r[4]); data=f.read(r[5] or r[6])
        if r[5]: data=zlib.decompress(data)
        p=os.path.join(out,nm.replace(chr(92),'/')); os.makedirs(os.path.dirname(p),exist_ok=True); open(p,'wb').write(data)
