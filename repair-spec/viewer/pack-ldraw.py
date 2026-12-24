from pathlib import Path as P
import os,hashlib,tarfile,re,json,collections,io
p=P('ldraw.tar.gz');assert hashlib.sha256(p.read_bytes()).hexdigest()==json.loads(P(__file__).with_name('local-inputs.json').read_bytes())['ldraw']['sha256']
import gzip
dest=P('.')
paths=set();sizes=0
idx=hashlib.sha256()
with (dest/'parts.tgz').open('wb') as f,gzip.GzipFile(filename='',fileobj=f,mode='wb',mtime=0,compresslevel=6) as z,tarfile.open(fileobj=z,mode='w|',format=tarfile.USTAR_FORMAT) as out,tarfile.open(p,'r|gz') as t:
 for e in t:
  if not e.isfile():continue
  prefix='ldraw-parts-library-1f24cac1821b9a86a5a84cd3a40291aad24679b3/complete/ldraw/'
  if not e.name.startswith(prefix):continue
  n=e.name[len(prefix):]
  if n not in ['CAlicense.txt','CAreadme.txt','LDConfig.ldr'] and not (n.startswith(('p/','parts/')) and n.endswith('.dat')):continue
  assert re.fullmatch('[a-zA-Z0-9_./+~# -]+',n) and '..' not in n and n.lower() not in paths and len(n)<100 and e.size<2_000_000,n
  b=t.extractfile(e).read()
  if n.endswith('.dat'):
   assert b'0 !LICENSE Redistributable under CCAL version 2.0 : see CAreadme.txt' in b[:1500] or b'0 !LICENSE Licensed under CC BY 2.0 and CC BY 4.0 : see CAreadme.txt' in b[:1500]
  paths.add(n.lower());sizes+=len(b)
  idx.update(hashlib.sha256(b).digest()+n.encode()+b'\n')
  i=tarfile.TarInfo(n);i.size=len(b);i.mode=0o644;out.addfile(i,io.BytesIO(b))
assert len(paths)==29198
print('Approved data files',len(paths),sizes,idx.hexdigest())
print(hashlib.sha256((dest/'parts.tgz').read_bytes()).hexdigest(),(dest/'parts.tgz').stat().st_size)
