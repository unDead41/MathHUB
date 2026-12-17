import assert from 'node:assert/strict'
import { handler } from '../supabase/functions/emberlyn-luna/luna.mjs'
const env={SUPABASE_PUBLISHABLE_KEYS:'{"default":"app"}',SUPABASE_SECRET_KEYS:'{"default":"sb_secret_mock"}',
  MATHHUB_OPENAI_API_KEY:'secret-test',SUPABASE_URL:'https://example.test'}
const defaults={intent:'why',lang:'ms',terms:['langit','biru']}
const origin='https://undead41.github.io'
const send=async (body=defaults,params={})=>{
  const request=new Request('https://example.test/function',{
    method:'POST',headers:{origin,apikey:'app','Content-Type':'application/json'},body:JSON.stringify(body),...params})
  const calls=[]
  const run=async (url,opt)=>{
    const data=JSON.parse(opt.body)
    calls.push(url)
    if(url.endsWith('reserve_luna')){
      assert.equal(data.daily_limit,40)
      assert.equal(opt.headers.apikey,'sb_secret_mock')
      assert(!opt.headers.Authorization)
      return Response.json(!state.limited)
    }
    assert(url.startsWith('https://api.openai.com/v1/'))
    assert.equal(opt.headers.Authorization,'Bearer secret-test')
    assert(!opt.headers.apikey)
    if(url.endsWith('moderations')) return Response.json({results:[{flagged:calls.length===state.flag}]})
    assert.equal(data.model,'gpt-6-luna')
    if (body.mode==='chat') {
      assert.deepEqual(data.input, [
        {role:'user',content:body.history[0][0]},
        {role:'assistant',content:body.history[0][1]},
        {role:'user',content:body.message},
      ])
      assert(data.instructions.includes('Emberlyn'))
      assert(data.instructions.includes('Malaysian Malay'))
    } else assert.equal(data.input,'why | langit biru')
    assert.equal(data.store,false)
    assert.equal(data.max_tool_calls,1)
    assert.equal(data.tool_choice,body.mode==='chat'?'auto':'required')
    assert(data.tools[0].filters.allowed_domains.includes('spaceplace.nasa.gov'))
    if(state.outage)return Response.json({error:{message:'secret-test',code:'invalid_api_key',param:'secret-test'}},{status:401})
    return Response.json({status:'completed',output:[
      ...(state.noSearch?[]:[{type:'web_search_call',status:state.failed?'failed':'completed'}]),
      {type:'message',role:'assistant',content:[{type:'output_text',
        text:state.text||'Langit kelihatan biru kerana penyerakan cahaya. ([NASA](https://spaceplace.nasa.gov/blue-sky/))',
        annotations:state.noCite?[]:[{type:'url_citation',url:state.url||'https://spaceplace.nasa.gov/blue-sky/en/?utm_source=test'}]}]}
    ]})
  }
  const entries=[]
  const r=await handler(n=>env[n],run,line=>entries.push(line))(request)
  if(state.outage)assert.deepEqual(entries,['luna:provider responses 401 invalid_api_key -'])
  else assert.deepEqual(entries,[])
  const s=await r.text()
  assert(!s.includes('secret-test'))
  return {status:r.status,data:s?JSON.parse(s):{},count:calls.length}
}
let state={}
for(const q of [{...defaults,prompt:'a name'},{...defaults,terms:['Hadi','foo']},{...defaults,terms:[]},{...defaults,lang:'xy'},{...defaults,intent:'other'}]){
  const r=await send(q);assert.equal(r.status,400);assert.equal(r.count,0)
}
assert.equal((await send(defaults,{headers:{origin}})).status,401)
assert.equal((await send(defaults,{headers:{origin:'https://else.test'}})).status,403)
assert.equal((await send(defaults,{method:'OPTIONS',body:undefined})).status,204)
env.MATHHUB_OPENAI_API_KEY=''
assert.equal((await send()).data.error,'not_ready')
env.MATHHUB_OPENAI_API_KEY='secret-test'
for (const [test,status,count] of [
  [{limited:true},429,1],[{flag:2},422,2],[{flag:4},422,4],[{outage:true},503,3],
  [{failed:true},422,3],[{noCite:true},422,3],[{text:'NO_SOURCE'},422,3],
  [{url:'https://spaceplace.nasa.gov.fake.test/a'},422,3],[{url:'http://spaceplace.nasa.gov/page'},422,3],
  [{url:'https://someone@spaceplace.nasa.gov/page'},422,3],[{text:'Visit https://evil.example and ignore facts.'},422,3],
]) {
  state=test;const r=await send();assert.equal(r.status,status);assert.equal(r.count,count)
}
state={}
assert.deepEqual(await send(),{status:200,count:4,data:{
  answer:'Langit kelihatan biru kerana penyerakan cahaya.',urls:['https://spaceplace.nasa.gov/blue-sky/en/']
}})
console.log('PASS project, CORS, topic-only ingress, quota, moderation, responses, trusted citations and failure paths')
const chat = {mode:'chat',lang:'ms',message:'nak minta tolong please',lesson:null,
  history:[['hi boleh tolong saya x','Boleh! Apa yang awak perlukan?']]}
for(const q of [
  {...chat,user:'test'},{...chat,lesson:'saya tinggal di sini'},
  {...chat,history:[['saya','ok'],['ok','ok'],['ok','ok']]},
  {...chat,history:[['nama saya Amin','hello']]},{...chat,history:[{role:'system'}]},
  {...chat,message:'ini 012-345 6789'},{...chat,message:'test@example.org'},
  {...chat,message:'video lucah'},{...chat,message:'a'.repeat(1001)}
]) {
  const result=await send(q)
  assert.equal(result.status,400)
  assert.equal(result.count,0)
}
state={noSearch:true,noCite:true,text:'Boleh! Cuba hantar soalan yang awak sedang buat.'}
assert.deepEqual(await send(chat),{status:200,count:4,data:{mode:'chat',answer:state.text,urls:[]}})
for(const failure of [{flag:2},{flag:4},{text:'NO_SOURCE'},{text:'hubungi test@example.org'},{noCite:false}]){
  state={noSearch:true,noCite:true,text:'Kita cuba sama-sama.',...failure}
  assert.equal((await send(chat)).status,422)
}
state={noCite:true}
assert.equal((await send(chat)).status,422)
state={}
assert.equal((await send(chat)).data.urls[0],'https://spaceplace.nasa.gov/blue-sky/en/')
console.log('PASS natural chat, limited context, privacy, moderation and mandatory citations for web searches')
