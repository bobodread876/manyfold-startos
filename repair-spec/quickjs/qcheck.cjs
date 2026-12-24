const fs=require('fs'),assert=require('node:assert/strict')
const {chromium}=require('playwright')
;(async()=>{
 const b=await chromium.launch({headless:true,channel:'chrome',args:['--disable-background-networking','--no-proxy-server','--host-resolver-rules=MAP * ~NOTFOUND']})
 try{
 const c=await b.newContext({offline:true})
 const p=await c.newPage()
 p.on('pageerror',e=>console.error(e.message.slice(0,140)))
 await p.addScriptTag({path:'work/quick/final/check.cjs'})
 const val=await p.evaluate(async()=>{
  let {getQuickJS} = globalThis.forTest
  const q=await getQuickJS(), vm=q.newContext()
  try{
   const output=vm.unwrapResult(vm.evalCode('JSON.stringify({volume: 8 * 5 * 2, date:typeof Date})'))
   const v=vm.getString(output);output.dispose();return JSON.parse(v)
  }finally{vm.dispose()}
 })
 assert.equal(val.volume,80)
 console.log('PASS Chromium isolated QuickJS initialization, evaluation, disposal')
 }finally{await b.close()}
})().catch(e=>{console.log(e.message.slice(0,215));process.exitCode=1})
