// Run offline on verified upstream sources only. Never evaluate the inputs here.
const fs=require('node:fs'),assert=require('node:assert/strict'),crypto=require('node:crypto')
const sha=x=>crypto.createHash('sha256').update(x).digest('hex')
const base=process.argv[2],read=p=>fs.readFileSync(base+'/'+p,'utf8')
const clip=read('grid-clip.js'),zip=read('zip.js')
assert.equal(read('clipper.js').replace('if (typeof module','if (false && typeof module'),clip)
const patches={
 'kiri.js':[[1157638,1258947],[1470321,1572116]],
 'run/minion.js':[[107345,207637]],
 'run/engine.js':[[1117287,1218594],[1429943,1531685]],
 'run/worker.js':[[30106,131409],[193482,295305]]
}
const receipts={clip:sha(clip),zip:sha(zip),outputs:{}}
for(const [name,[[a,b],pos]] of Object.entries(patches)){
 let s=read('kiri/'+name)
 const receipt=receipts.outputs[name]={start:sha(s)}
 let cut=s.slice(a,b)
 assert(cut.replace("var n={};n.version","var t={};t.version").startsWith('(function(){"use strict";var t={};t.version="6.4.2.2"')&&/\}\)\(\);?$/.test(cut))
 receipt.clipper=sha(cut)
 if(pos){
  const [i,j]=pos
  const z=s.slice(i,j)
  assert(/^\(function\(\w\)\{if\(1\)t.exports=/.test(z)&&z.includes('3.10.2')&&s.slice(i-13,i).includes('t,A,e'))
  receipt.jszip=sha(z)
  s=s.slice(0,i)+'(function(module,exports){\n'+zip+'\n})(t,t.exports);'+s.slice(j)
 }
 s=s.slice(0,a)+clip+'\n;'+s.slice(b)
 receipt.final=sha(s)
 fs.writeFileSync(base+'/complete/'+name,s)
}
console.log(JSON.stringify(receipts,null,2))
