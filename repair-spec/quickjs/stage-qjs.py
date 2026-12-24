from pathlib import Path as P
import os,tarfile,json,hashlib,base64,re,io
w=P('work/quick');w.mkdir(exist_ok=True)
def raw(tag,k):
 r=json.load(open('evidence/'+tag+'.json'))['results'][k]
 f=P(os.environ['O'])/r['sha'];b=f.read_bytes();assert f.name==hashlib.sha256(b).hexdigest() and not f.is_symlink() and len(b)==r['n'];return b
def stage(tag,k,base,target,pick):
 t=tarfile.open(fileobj=io.BytesIO(raw(tag,k)))
 for path in t:
  if not path.isfile():continue
  pth=path.name.removeprefix(base)
  if not pick(pth):continue
  assert '..' not in P(pth).parts and not P(pth).is_absolute()
  path2=w/target/pth;path2.parent.mkdir(parents=True,exist_ok=True)
  path2.write_bytes(t.extractfile(path).read())
ref=json.loads(raw('quick-current','ref'))['tree']['sha']
stage('quick-current','src','quickjs-6daaa0f12ac4614ffe81376f6f86cc962d4693e7/','vendor/quickjs',lambda n:'/' not in n and (n.endswith(('.c','.h')) or n in ['LICENSE','VERSION','Changelog']))
stage('qjs-next','em32','quickjs-emscripten-0.32.0/','',lambda n:n in ['exportedRuntimeMethods.json','templates/pre-extension.js','templates/pre-wasmMemory.js','c/interface.c','LICENSE','scripts/generate.ts'])
assert (w/'vendor/quickjs/VERSION').read_bytes()==raw('quick-current','release')
s=(w/'c/interface.c').read_text()
syms=['_'+n for t,n,_,_ in re.findall(r'^([\w()* ]+[\s*]+)(QTS_\w+)(\((.*?)\)) ?{$',s,re.M) if 'DebugOnly' not in t and 'AsyncifyOnly' not in t]
assert len(syms)>60
(w/'symbols.json').write_text(json.dumps(syms+['_malloc','_free']))
for pkg,tar,folder in [('core','ct','quickjs-emscripten-core'),('quickjs-singlefile-cjs-release-sync','quickjs-singlefile-cjs-release-sync-tgz','@jitl/quickjs-singlefile-cjs-release-sync'),('quickjs-ffi-types','quickjs-ffi-types-tgz','@jitl/quickjs-ffi-types')]:
 p=json.loads(raw('qjs-next',pkg))
 assert p['version']=='0.32.0' and p['name']==folder
 assert p['dist']['integrity']=='sha512-'+base64.b64encode(hashlib.sha512(raw('qjs-next',tar)).digest()).decode()
 stage('qjs-next',tar,'package/','lib/'+folder,lambda n:n in ['package.json','LICENSE','LICENSE.md'] or (n.startswith('dist/') and n.endswith(('.js','.mjs','.cjs')) and 'emscripten-module' not in n))
print('Verified pinned npm tarballs, C revision,',len(syms),'API exports')
