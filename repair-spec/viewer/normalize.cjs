const {brotliDecompressSync:bd,brotliCompressSync:bc,gunzipSync:gd,gzipSync:gc}=require('node:zlib'),fs=require('node:fs'),assert=require('node:assert')
const root="work/mf/vite"
for(const name of fs.readdirSync(root,{recursive:true}).sort()){
 const ext=name.endsWith('.br')?'br':name.endsWith('.gz')?'gz':null
 if(!ext)continue
 const file=root+'/'+name,raw=fs.readFileSync(file.slice(0,-3))
 const inflate=ext==='br'?bd:gd
 if(!inflate(fs.readFileSync(file)).equals(raw)){
  assert(/^\.vite\/manifest(-assets)?\.json\.(br|gz)$/.test(name))
  fs.writeFileSync(file,ext==='br'?bc(raw):gc(raw,{level:9}))
  console.log('refreshed',name)
 }
 assert(inflate(fs.readFileSync(file)).equals(raw))
}
