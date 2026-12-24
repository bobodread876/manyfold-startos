from pathlib import Path as P
import re,hashlib,json
w=P('work/quick/lib')
def js(f):return f.read_text().split('//# sourceMappingURL=')[0].strip()
def load(p):return js(w/p/'dist/index.js')
def wrap(s):return '(function(){const module={exports:{}};const exports=module.exports;'+s+'\nreturn module.exports})()'
p='@jitl/quickjs-singlefile-cjs-release-sync'
s=load(p);start=s.index('var require_emscripten_module=');end=s.index('var src_exports=',start)
compiled=js(w/p/'dist/emscripten-module.cjs')
assert 'QuickJSRaw' in compiled and 'AGFzbQE' in compiled
variant=s[:start]+'var require_emscripten_module=()=>'+wrap(compiled)+';'+s[end:]
core=load('quickjs-emscripten-core').replace('require("@jitl/quickjs-ffi-types")','ffi')
assert all('require(' not in q for q in (variant,core))
module=('''(function(module){
 const ffi='''+wrap(load('@jitl/quickjs-ffi-types'))+''';
 const core='''+wrap(core)+''';
 const variant='''+wrap(variant)+'''.default;
 let instance,pending;
 async function getQuickJS(){
   pending ||= core.newQuickJSWASMModuleFromVariant(variant);
   instance=await pending;
   return instance;
 }
 module.exports={...core,getQuickJS,getQuickJSSync:()=>{if(!instance)throw Error("QuickJS is loading");return instance}};
})''')
out=P('work/quick/final');out.mkdir(exist_ok=True)
(out/'check.cjs').write_text('let q={};'+module+'(q);globalThis.forTest=q.exports;')
pins={}
def digest(s):return hashlib.sha256(s.encode()).hexdigest()
def root(arch):return P('scan/scratch')/((P('evidence/mf')/arch).read_text().strip()+'-'+arch)/'usr/src/app/vendor/kiri_moto'
for f in ('kiri.js','run/engine.js','run/worker.js'):
 s=(root('aarch64')/f).read_bytes().decode()
 assert s==(root('x86_64')/f).read_bytes().decode()
 assert s.count('AGFzbQE')==2
 start=s.rfind('{6:((',0,s.index('TestQuickJSWASMModule=void'))
 assert start>0
 ends=list(re.finditer(r'\bt\.exports=[a-zA-Z$]\}\)\},[A-Za-z$]{2}=\{\};',s[start:]))
 assert len(ends)==1
 end=start+ends[0].start()+ends[0].group().index('},')+1
 part=s[start:end]
 assert part.count('AGFzbQE')==2 and '349:' in part and 'getQuickJS' in part
 result=s[:start]+'{349:'+module+'}'+s[end:]
 assert result.count('AGFzbQE')==1
 dest=out/'kiri'/f;dest.parent.mkdir(parents=True,exist_ok=True);dest.write_bytes(result.encode())
 pins[f]={'original':digest(s),'moduleTable':digest(part),'replacement':digest(result)}
(out/'pins.json').write_text(json.dumps(pins,indent=2))
print('Replaced three private module tables and all embedded QuickJS bytecode')
