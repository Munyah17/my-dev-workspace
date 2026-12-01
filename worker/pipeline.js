import { httpsObservation } from './network.js'

const stages=[
  ['heartbeatAt','Worker heartbeat'],
  ['receivedAt','Test input received'],
  ['processedAt','Test input processed'],
  ['deliveredAt','Test output delivered'],
]
const timestamp=/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d{1,3})?Z$/

export function evaluatePipeline(payload,{heartbeat,progress},now,recoveryAfter){
  const invalid=()=>({outcome:'monitor_error',step:'Pipeline health response',actual:'Expected a valid UTC timestamp or null for each pipeline stage.'})
  if(!payload || typeof payload!=='object' || Array.isArray(payload)) return invalid()
  const observed=[]
  for(const [field,label] of stages){
    const value=payload[field]
    if(value===null) observed.push({label,time:null})
    else if(typeof value==='string' && timestamp.test(value)){
      const time=Date.parse(value)
      if(!Number.isFinite(time) || new Date(time).toISOString().slice(0,19)!==value.slice(0,19) || time>now+30000) return invalid()
      observed.push({label,time})
    }else return invalid()
  }
  const actual=observed.map(({label,time})=>label+': '+(time===null?'not observed':new Date(time).toISOString())).join(' · ')
  const stale=observed.findIndex(({time},index)=>time===null||now-time>(index===0?heartbeat:progress)*1000)
  if(stale!==-1) return {outcome:'failure',step:observed[stale].label,
    expected:'Observation within '+(stale===0?heartbeat:progress)+' seconds',actual}
  if(recoveryAfter && observed[3].time<=Date.parse(recoveryAfter))
    return {outcome:'failure',step:'Test output delivered',expected:'A new delivery after the incident began',actual}
  return {outcome:'pass',expected:'Fresh worker heartbeat and end-to-end test delivery',actual}
}

export async function checkPipeline(monitor,recoveryAfter){
  const observed=await httpsObservation(monitor.url,{
    signal:AbortSignal.timeout(monitor.timeout_seconds*1000),includeBody:true,followRedirects:false,
    headers:{Accept:"application/json","Cache-Control":"no-cache"},
  })
  if(observed.status!==200) return {
    outcome:observed.status>=500?'failure':'monitor_error',step:'Pipeline health endpoint',expected:'HTTP 200 JSON',
    actual:'HTTP '+observed.status,
  }
  let payload
  try{payload=JSON.parse(observed.body)}catch{return {outcome:'monitor_error',step:'Pipeline health response',actual:'Endpoint did not return valid JSON.'}}
  return evaluatePipeline(payload,monitor.pipeline_config,Date.now(),recoveryAfter)
}
