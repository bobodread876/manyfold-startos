const fs=require('fs'),path=require('path'),assert=require('node:assert/strict')
const {chromium}=require('playwright')
;(async()=>{
const dir=path.resolve(process.env.KD)
const b=await chromium.launch({headless:true,channel:'chrome',args:['--disable-background-networking','--disable-extensions','--no-proxy-server','--use-angle=swiftshader','--host-resolver-rules=MAP * ~NOTFOUND, EXCLUDE 127.0.0.1']})
try{
 const c=await b.newContext({serviceWorkers:'block'})
 let errors=[],files=new Set(),workers=0
 const server=require('node:http').createServer((req,res)=>{
   let u=new URL(req.url,'http://127.0.0.1')
   if(req.headers.host!=='127.0.0.1:'+server.address().port){res.writeHead(403);res.end();return}
   if(u.pathname==='/host'){res.setHeader('Content-Type','text/html');res.end('<iframe width=980 height=690 src=/applications/kiri></iframe>');return}
   let f=u.pathname.replace(/^\/(applications|lib)\/kiri/,'').replace(/^\//,'')||'index.html'
   if(!/^[a-z\d\-./_]+$/i.test(f)||f.includes('..')){res.writeHead(403);res.end();return}
   let src=f==='Spacer.stl'?process.env.STL:path.join(dir,f)
   if(f!=='Spacer.stl'&&fs.existsSync(src)&&!fs.realpathSync(src).startsWith(fs.realpathSync(dir)+path.sep)){res.writeHead(403);res.end();return}
   if(!fs.existsSync(src)||!fs.lstatSync(src).isFile()){if(f!=='favicon.ico')console.log('missing',f);res.writeHead(404);res.end();return}
   if(!files.has(f)) console.log('200',f)
   files.add(f)
   res.setHeader('Content-Type',({js:'text/javascript',stl:'application/octet-stream',wasm:'application/wasm',css:'text/css',html:'text/html',woff2:'font/woff2'})[f.split('.').pop()]||'application/octet-stream')
   fs.createReadStream(src).pipe(res)
 })
 await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve))
 const site='http://127.0.0.1:'+server.address().port
 server.unref()
 const p=await c.newPage()
 p.on('pageerror',e=>{errors.push(e.message.slice(0,112));console.log('exception',e.message.slice(0,135))})
 p.on('worker',()=>workers++);p.on('console',e=>{if(!e.text().includes('WebGL'))console.log(e.type(),e.text().slice(0,150))});p.on('response',r=>{if(r.status()>399)console.log(r.status(),new URL(r.url()).pathname)})
 await p.goto(site+'/host')
 await p.waitForTimeout(4500)
 const frame=p.frames()[1]
 console.log([...files].filter(x=>x.endsWith('.js')||x.endsWith('.wasm')),workers,errors.slice(0,3))
 console.log(await frame.evaluate(()=>[document.querySelectorAll('canvas').length,!!window.kiri,!!window.kiri?.api,document.body.innerText.slice(0,120)]))
 if(process.env.PROBE==='1') console.log(await frame.evaluate(()=>Object.keys(window.kiri?.api||{})))
 assert(files.has('kiri.js') && files.has('run/worker.js') && files.has('wasm/manifold.wasm'))
 await p.evaluate(()=>{
  window.seen=[]
  window.addEventListener('message', ev=>{
    window.seen.push(ev.data?.event)
    if(ev.data?.event==='connected')frames[0].postMessage({load:location.origin+'/Spacer.stl',message:'loading'},location.origin)
  })
  frames[0].postMessage({connect:location.origin},location.origin)
 })
 await p.waitForFunction(()=>window.seen.includes('loaded'),null,{timeout:16000}).catch(async e=>{console.log(await p.evaluate(()=>window.seen.slice(-6)),errors);throw e})
 await frame.waitForFunction(()=>window.kiri.api.widgets.all().length===1,null,{timeout:15000})
 console.log('PASS loaded One synthetic STL into Kiri')
const stats=await frame.evaluate(async()=>{
 const app=window.kiri.api,trace=[];
 function run(name,invoke){
   return new Promise((resolve,reject)=>{
    console.log(name,'starting');const timer=setTimeout(()=>reject(Error(name+' timeout '+trace.join(','))),45000);
    for(const msg of ['slice.error','preview.error'])app.event.on(msg,e=>{clearTimeout(timer);reject(Error(msg+' '+String(e).slice(0,95)))})
    invoke(v=>{clearTimeout(timer);resolve(v)})
   })
 }
 for(const msg of ['slice.begin','slice.end','preview.begin','preview.end','function.export','export','code.load','code.loaded'])app.event.on(msg,()=>{trace.push(msg);console.log('event',msg)})
 if(app.widgets.all().length!==1||app.mode.get()!=='FDM')throw Error('expected one FDM object')
 await run('slice',cb=>app.function.slice(cb))
 const layers=app.widgets.all()[0].slices?.length
 await run('prepare',cb=>app.function.prepare(cb))
 const result=await run('export',cb=>app.function.export(cb))
 if(!result||result.format!=='gcode'||typeof result.file!=='string')throw Error('missing gcode')
 const code=result.file
 const moves=code.split(/\r?\n/).filter(s=>/^G[01] /.test(s))
 const extrude=moves.filter(s=>/ E-?[0-9]/.test(s))
 if(/\b(?:NaN|Infinity|undefined)\b/.test(code))throw Error('invalid number in output')
 let codeReceived=false
 await run('reopen',cb=>{app.event.on('code.loaded',()=>{codeReceived=true;cb()});app.function.parse(code,'gcode')})
 return {layers,size:code.length,moves:moves.length,extrusions:extrude.length,trace,codeReceived,preview:app.view.is_preview()}
})
console.log('Slicer result',JSON.stringify(stats))
for(const state of ['slice.end','preview.end','export','code.loaded'])assert(stats.trace.includes(state))
assert(stats.layers>=2 && stats.size>1000 && stats.moves>10 && stats.extrusions>5 && stats.codeReceived && stats.preview)
assert.equal(errors.length,0,errors.join(' '))
console.log('PASS simulated FDM, preview, G-code export and local reload')
 assert(!errors.length)
 assert(await frame.locator('canvas').count()>0)
 console.log('PASS offline startup')
}finally{await b.close()}
})().catch(e=>{console.log(e.message.slice(0,190));process.exitCode=1})
