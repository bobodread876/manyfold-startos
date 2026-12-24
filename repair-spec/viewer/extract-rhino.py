from pathlib import Path as P
import os,io,hashlib,tarfile,sys,json
specs=[('rhino3dm','rh-src','rhino3dm-8.17.0/src/','',('CMakeLists.txt','bindings/')),('opennurbs','src','opennurbs-6c91d229ab561fe21c92ffdd97934c77ff945e0a/','lib/opennurbs/',())]
with tarfile.open(fileobj=sys.stdout.buffer,mode='w|') as out:
 for spec,key,prefix,add,inc in specs:
  f=P(spec+'.tar.gz');data=f.read_bytes();assert hashlib.sha256(data).hexdigest()==json.loads(P(__file__).with_name('local-inputs.json').read_bytes())[spec]['sha256']
  count=0
  with tarfile.open(fileobj=io.BytesIO(data)) as src:
   for file in src:
    if not file.isfile() or not file.name.startswith(prefix):continue
    n=file.name[len(prefix):]
    if (inc and not n.startswith(inc)) or (not inc and '/' in n and not n.startswith('android_uuid/')):continue
    assert '..' not in P(n).parts and not P(n).is_absolute()
    b=src.extractfile(file).read()
    i=tarfile.TarInfo(add+n);i.size=len(b);i.mode=0o644
    out.addfile(i,io.BytesIO(b));count+=1
  print(spec,count,file=sys.stderr)
